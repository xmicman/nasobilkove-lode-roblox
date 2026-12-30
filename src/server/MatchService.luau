--!strict
-- Partie u stolu: dva hráči, nebo hráč proti počítači. O všem rozhoduje server, klient posílá jen
-- úkony přes Remotes.MatchAction a dostává svůj pohled přes Remotes.MatchState.
-- Partie má dvě strany, každou hraje člověk, nebo počítač. Když člověk během souboje dvou hráčů
-- odejde nebo mu třikrát propadne tah, jeho stranu převezme počítač. Co se stane při odchodu,
-- limit na tah a kdy začne partie dvou hráčů, říká TableRules.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local GameLogic = require(Shared:WaitForChild("GameLogic"))
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local MatchView = require(Shared:WaitForChild("MatchView"))
local Placement = require(Shared:WaitForChild("Placement"))
local Progress = require(Shared:WaitForChild("Progress"))
local TableRules = require(Shared:WaitForChild("TableRules"))
local ProfileService = require(script.Parent.ProfileService)
local TableService = require(script.Parent.TableService)

local MatchService = {}

type Side = {
	player: Player?, -- kdo stranu hraje; po odchodu nil
	bot: boolean, -- za stranu střílí počítač
	forfeits: number, -- propadlé tahy v této partii
}

type Match = {
	tableId: string,
	sides: { Side },
	vsPlayer: boolean, -- partie začala jako partie dvou hráčů
	state: GameLogic.State,
	generation: number,
	deadline: number, -- os.clock(), kdy skončí rozmístění
	first: number?,
	random: Random,
	turnId: number, -- roste s každou změnou tahu, staré kontroly limitu podle něj poznají, že už neplatí
	turnStarted: number,
	warned: boolean,
	gains: { Progress.Gain }, -- co která strana v partii získala (jen výstřely člověka)
}

type Timing = { fire: number, action: number }

local matches: { [string]: Match } = {}
-- Kdo u stolu klepl na Hrát znovu nebo Hrát spolu, podle strany sedadla.
local wants: { [string]: { [number]: boolean } } = {}
local timing: { [Player]: Timing } = {}
local lastGeneration = 0
local started = false
local stateEvent: RemoteEvent

local function rngOf(match: Match): GameLogic.Rng
	return function(a: number, b: number): number
		return match.random:NextInteger(a, b)
	end
end

-- Partie pořád běží a nebyla mezitím zrušena ani nahrazena.
local function alive(match: Match, generation: number): boolean
	return matches[match.tableId] == match and match.generation == generation
end

-- Stůl a strana, kde hráč opravdu sedí, jinak nil.
local function seatOf(player: Player): (string?, number)
	local tableId = player:GetAttribute("TableId")
	local side = player:GetAttribute("Side")
	if type(tableId) ~= "string" or (side ~= 1 and side ~= 2) then
		return nil, 0
	end
	local s = side :: number
	if TableService.occupant(tableId, s) ~= player then
		return nil, 0
	end
	return tableId, s
end

local function wantsOf(tableId: string): { [number]: boolean }
	local list = wants[tableId]
	if not list then
		list = {}
		wants[tableId] = list
	end
	return list
end

local function sendTo(player: Player, payload: { [string]: any }?)
	if player.Parent == Players then
		stateEvent:FireClient(player, payload)
	end
end

-- Pohled jedné strany. Obsahuje jen GameLogic.view té strany a pár příznaků bez lodí a jmen.
local function viewFor(match: Match, side: number, event: MatchView.RawEvent?): MatchView.Payload
	local me, foe = match.sides[side], match.sides[3 - side]
	local other = TableService.occupant(match.tableId, 3 - side)
	return MatchView.build(match.state, side, {
		remaining = match.deadline - os.clock(),
		first = match.first,
		event = event,
		vsPlayer = match.vsPlayer,
		foeReplaced = match.vsPlayer and foe.bot,
		youReplaced = me.bot,
		waitingAgain = wantsOf(match.tableId)[side] == true,
		turnWarning = match.warned and match.state.turn == side,
		alone = other == nil,
		together = other ~= nil and other ~= foe.player,
		rewards = match.gains[side],
	})
end

-- Pošle pohled každé straně, kde sedí člověk. Každý dostane jen pohled své strany.
local function send(match: Match, event: MatchView.RawEvent?)
	for side, s in match.sides do
		local player = s.player
		if player and TableService.occupant(match.tableId, side) == player then
			sendTo(player, viewFor(match, side, event))
		end
	end
end

-- Partie a strana hráče u stolu, kde právě sedí.
local function matchOf(player: Player): (Match?, number)
	local tableId, side = seatOf(player)
	if not tableId then
		return nil, 0
	end
	local match = matches[tableId]
	if match and match.sides[side].player == player then
		return match, side
	end
	return nil, 0
end

-- Pošle hráči aktuální stav: partii, nabídku bez partie, nebo nil, když nesedí.
local function refresh(player: Player)
	local tableId, side = seatOf(player)
	if not tableId then
		sendTo(player, nil)
		return
	end
	local match, mySide = matchOf(player)
	if match then
		sendTo(player, viewFor(match, mySide, nil))
		return
	end
	local level = TableService.level(tableId)
	local current = matches[tableId]
	if current and current.state.phase ~= "finished" then
		-- U stolu se hraje partie, ve které hráč není: počká na konec.
		sendTo(player, MatchView.idle(level, false, "busy"))
	elseif TableService.occupant(tableId, 3 - side) then
		-- Druhý hráč právě dohrál: mohou hrát spolu, až klepnou oba.
		sendTo(player, MatchView.idle(level, true, "together", wantsOf(tableId)[side] == true))
	else
		sendTo(player, MatchView.idle(level, true, "alone"))
	end
end

local function refreshTable(tableId: string)
	for side = 1, 2 do
		local player = TableService.occupant(tableId, side)
		if player then
			refresh(player)
		end
	end
end

-- Obnoví stav hráčům u stolu, kteří v partii nejsou (čekají na její konec).
local function refreshOthers(match: Match)
	for side = 1, 2 do
		local player = TableService.occupant(match.tableId, side)
		if player and match.sides[side].player ~= player then
			refresh(player)
		end
	end
end

local function cancel(match: Match)
	if matches[match.tableId] == match then
		matches[match.tableId] = nil
	end
	match.generation = -1
end

-- ---------- Tahy ----------

local afterTurnChange: (match: Match) -> ()

-- Počítač vystřelí za stranu na tahu, pokud ji hraje počítač.
local function scheduleBot(match: Match)
	local generation = match.generation
	local turnId = match.turnId
	task.delay(Config.BOT_DELAY, function()
		if not alive(match, generation) or match.turnId ~= turnId then
			return
		end
		local state = match.state
		local me = state.turn
		if state.phase ~= "battle" or not match.sides[me].bot then
			return
		end
		local options = GameLogic.botOptions(state, me)
		if #options == 0 then
			return
		end
		-- Náhodná volba; kdyby ji pravidla odmítla, zkusí další v pořadí.
		local start = match.random:NextInteger(1, #options)
		for i = 0, #options - 1 do
			local n = options[(start + i - 1) % #options + 1]
			local shot = GameLogic.fire(state, me, n)
			if shot then
				send(match, { kind = "shot", by = me, number = n })
				afterTurnChange(match)
				return
			end
		end
	end)
end

-- Limit na tah platí jen mezi dvěma lidmi. Kontroly přijdou v TURN_WARN a TURN_WARN + TURN_FORFEIT.
local function scheduleLimit(match: Match)
	local generation = match.generation
	local turnId = match.turnId
	local function check()
		if not alive(match, generation) or match.turnId ~= turnId or match.state.phase ~= "battle" then
			return
		end
		local side = match.state.turn
		local s = match.sides[side]
		if s.bot or match.sides[3 - side].bot then
			return
		end
		local step = TableRules.turnStep(os.clock() - match.turnStarted)
		if step == "warn" and not match.warned then
			match.warned = true
			send(match, nil)
		elseif step == "forfeit" then
			if GameLogic.pass(match.state, side) then
				return
			end
			s.forfeits += 1
			send(match, { kind = "forfeit", by = side })
			if TableRules.afterForfeit(s.forfeits) == "bot" then
				s.bot = true
				local player = s.player
				if player and TableService.occupant(match.tableId, side) == player then
					sendTo(player, viewFor(match, side, { kind = "replaced" }))
				end
			end
			afterTurnChange(match)
		end
	end
	task.delay(Config.TURN_WARN + 0.05, check)
	task.delay(Config.TURN_WARN + Config.TURN_FORFEIT + 0.05, check)
end

afterTurnChange = function(match: Match)
	match.turnId += 1
	match.turnStarted = os.clock()
	match.warned = false
	if match.state.phase == "finished" then
		-- Konec partie: postup lidí se uloží hned.
		for _, s in match.sides do
			if s.player then
				ProfileService.saveSoon(s.player)
			end
		end
		refreshOthers(match)
		return
	elseif match.state.phase ~= "battle" then
		return
	end
	if match.sides[match.state.turn].bot then
		scheduleBot(match)
	elseif match.vsPlayer then
		scheduleLimit(match)
	end
end

local function beginBattle(match: Match)
	local first = match.random:NextInteger(1, 2)
	match.first = first
	GameLogic.start(match.state, first)
	send(match, { kind = "start", first = first })
	afterTurnChange(match)
end

-- Nová partie. humans: kdo hraje kterou stranu; strana bez hráče je počítač.
local function newMatch(tableId: string, humans: { [number]: Player })
	local old = matches[tableId]
	if old then
		cancel(old)
	end
	wants[tableId] = nil
	lastGeneration += 1
	local sides: { Side } = {}
	for side = 1, 2 do
		local player = humans[side]
		sides[side] = { player = player, bot = player == nil, forfeits = 0 }
	end
	local match: Match = {
		tableId = tableId,
		sides = sides,
		vsPlayer = humans[1] ~= nil and humans[2] ~= nil,
		state = GameLogic.new(TableService.level(tableId)),
		generation = lastGeneration,
		deadline = os.clock() + Config.PLACING_SECONDS,
		first = nil,
		random = Random.new(),
		turnId = 0,
		turnStarted = os.clock(),
		warned = false,
		gains = { Progress.emptyGain(), Progress.emptyGain() },
	}
	for side, s in sides do
		if s.bot then
			local computer = match.state.players[side]
			computer.ships = GameLogic.fillShips({}, rngOf(match))
			computer.ready = true
		end
	end
	matches[tableId] = match

	-- Po vypršení času se chybějící lodě doplní každému, kdo ještě není hotový.
	local generation = match.generation
	task.delay(Config.PLACING_SECONDS, function()
		if not alive(match, generation) or match.state.phase ~= "placing" then
			return
		end
		for _, p in match.state.players do
			if not p.ready then
				p.ships = GameLogic.fillShips(p.ships, rngOf(match))
				p.ready = true
			end
		end
		beginBattle(match)
	end)
	send(match, nil)
	refreshOthers(match)
end

-- Začne partie dvou hráčů? Po usednutí druhého ke stolu bez partie, nebo když oba chtějí hrát.
local function tryTogether(tableId: string): boolean
	local one, two = TableService.occupant(tableId, 1), TableService.occupant(tableId, 2)
	local seated = (if one then 1 else 0) + (if two then 1 else 0)
	local list = wantsOf(tableId)
	local count = (if list[1] then 1 else 0) + (if list[2] then 1 else 0)
	if one and two and TableRules.startTogether(seated, matches[tableId] ~= nil, count) then
		newMatch(tableId, { [1] = one, [2] = two })
		return true
	end
	return false
end

-- Hráč chce hrát znovu (po partii) nebo spolu (čekal na konec cizí partie).
local function wantAgain(tableId: string, side: number, player: Player)
	if TableService.occupant(tableId, 3 - side) == nil then
		-- Sedí sám: hned partie s počítačem.
		newMatch(tableId, { [side] = player })
		return
	end
	wantsOf(tableId)[side] = true
	if not tryTogether(tableId) then
		refreshTable(tableId)
	end
end

-- ---------- Úkony hráče ----------

type Handler = (player: Player, data: any) -> ()

-- Partie hráče ve fázi rozmístění, kde ještě není hotový.
local function placingMatch(player: Player): (Match?, number)
	local match, side = matchOf(player)
	if match and match.state.phase == "placing" and not match.state.players[side].ready then
		return match, side
	end
	return nil, 0
end

local handlers: { [string]: Handler } = {
	sync = function(player: Player, _data: any)
		refresh(player)
	end,

	-- Hrát s počítačem (sedí sám), nebo Hrát spolu (čekal na konec partie, ve které nebyl).
	start = function(player: Player, _data: any)
		local tableId, side = seatOf(player)
		if not tableId then
			return
		end
		local current = matches[tableId]
		if current and (current.state.phase ~= "finished" or current.sides[side].player == player) then
			return -- rozehraná partie, nebo vlastní skončená: ta se opakuje přes again
		end
		wantAgain(tableId, side, player)
	end,

	place = function(player: Player, data: any)
		local match, side = placingMatch(player)
		if not match or type(data) ~= "table" then
			return
		end
		local me = match.state.players[side]
		local ships, code = Placement.tap(me.ships, rawget(data, "row"), rawget(data, "col"), rawget(data, "vertical"))
		if code == "placed" or code == "lifted" then
			me.ships = ships
			sendTo(player, viewFor(match, side, { kind = "placed" }))
		else
			sendTo(player, viewFor(match, side, { kind = "error", code = code }))
		end
	end,

	random = function(player: Player, _data: any)
		local match, side = placingMatch(player)
		if not match then
			return
		end
		match.state.players[side].ships = GameLogic.fillShips({}, rngOf(match))
		sendTo(player, viewFor(match, side, { kind = "placed" }))
	end,

	ready = function(player: Player, _data: any)
		local match, side = placingMatch(player)
		if not match then
			return
		end
		local me = match.state.players[side]
		if not GameLogic.validFleet(me.ships) then
			sendTo(player, viewFor(match, side, { kind = "error", code = "not_ready" }))
			return
		end
		me.ready = true
		if match.state.players[3 - side].ready then
			beginBattle(match)
		else
			send(match, nil)
		end
	end,

	fire = function(player: Player, data: any)
		local match, side = matchOf(player)
		if not match or match.state.phase ~= "battle" or type(data) ~= "table" or match.sides[side].bot then
			return
		end
		local raw = rawget(data, "number")
		local hitsBefore: { string } = {}
		for _, old in match.state.players[side].shots do
			for _, cell in old.hit do
				table.insert(hitsBefore, cell)
			end
		end
		local shot, err = GameLogic.fire(match.state, side, raw)
		if not shot then
			sendTo(
				player,
				viewFor(match, side, { kind = "error", code = err or "bad_number", number = MathUtils.parseNumber(raw) })
			)
			return
		end
		-- Odměny jen za výstřely člověka; výhru dostane, jen když ji vystřelil sám.
		local level = match.state.tableLevel
		local gains = match.gains[side]
		Progress.addGain(gains, ProfileService.shot(player, shot.number, shot.hit, hitsBefore, level))
		if match.state.phase == "finished" and match.state.winner == side then
			Progress.addGain(gains, ProfileService.win(player, level))
		end
		send(match, { kind = "shot", by = side, number = shot.number })
		afterTurnChange(match)
	end,

	-- Tlačítko Odejít: server hráče zvedne. Co se stane s partií, řeší onSeatChange.
	leave = function(player: Player, _data: any)
		if seatOf(player) then
			TableService.leave(player)
		end
	end,

	again = function(player: Player, _data: any)
		local match, side = matchOf(player)
		if not match or match.state.phase ~= "finished" then
			return
		end
		wantAgain(match.tableId, side, player)
	end,
}

local function onAction(player: Player, action: any, data: any)
	if type(action) ~= "string" then
		return
	end
	local handler = handlers[action]
	if not handler then
		return
	end
	-- Četnost: výstřel po FIRE_COOLDOWN od předchozího výstřelu, ostatní po ACTION_COOLDOWN od čehokoli.
	local now = os.clock()
	local t = timing[player]
	if not t then
		t = { fire = -math.huge, action = -math.huge }
		timing[player] = t
	end
	if action == "fire" then
		if now - t.fire < Config.FIRE_COOLDOWN then
			return
		end
		t.fire = now
	elseif now - t.action < Config.ACTION_COOLDOWN then
		return
	end
	t.action = now
	handler(player, data)
end

-- ---------- Sedadla ----------

-- Hráč opustil partii (odchod, obnovení postavy, odpojení): podle fáze zrušit, nebo dohraje počítač.
local function leaveMatch(match: Match, side: number)
	local s = match.sides[side]
	if s.player == nil then
		return
	end
	s.player = nil
	local outcome = TableRules.onLeave(match.state.phase, not match.vsPlayer)
	if match.sides[3 - side].player == nil then
		-- V partii už nezůstal žádný člověk.
		outcome = "cancel"
	end
	if outcome == "cancel" then
		cancel(match)
	elseif outcome == "bot" then
		local wasBot = s.bot
		s.bot = true
		send(match, { kind = "foe_left" })
		-- Byl na tahu: hned přijde na řadu počítač, limit pro jeho tah už neplatí.
		if not wasBot and match.state.turn == side then
			afterTurnChange(match)
		end
	else
		-- Po konci: nikdo už na odvetu nečeká, zbylému se nabídne hra s počítačem.
		wants[match.tableId] = nil
	end
end

local seated: { [string]: { [number]: Player } } = {}

local function onSeatChange(tableId: string, side: number, player: Player?)
	local sides = seated[tableId]
	if not sides then
		sides = {}
		seated[tableId] = sides
	end
	local previous = sides[side]
	sides[side] = player

	if previous and previous ~= player then
		-- Uvolněné nebo vyměněné sedadlo: kdo odešel, už hrát znovu nechce.
		local list = wants[tableId]
		if list then
			list[side] = nil
		end
		local match = matches[tableId]
		if match and match.sides[side].player == previous then
			leaveMatch(match, side)
		end
		refresh(previous)
	end
	-- U stolu bez partie sedí dva: partie dvou hráčů začne sama.
	if tryTogether(tableId) then
		return
	end
	refreshTable(tableId)
end

function MatchService.start()
	if started then
		return
	end
	started = true

	local remotes: Instance
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing then
		remotes = existing
	else
		local folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		remotes = folder
	end
	local function remote(name: string): RemoteEvent
		local found = remotes:FindFirstChild(name)
		if found and found:IsA("RemoteEvent") then
			return found
		end
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = remotes
		return event
	end
	local actionEvent = remote("MatchAction")
	stateEvent = remote("MatchState")

	actionEvent.OnServerEvent:Connect(onAction)
	TableService.onChange(onSeatChange)

	Players.PlayerRemoving:Connect(function(player: Player)
		timing[player] = nil
		for _, match in matches do
			for side, s in match.sides do
				if s.player == player then
					leaveMatch(match, side)
				end
			end
		end
		for tableId, sides in seated do
			for side, who in sides do
				if who == player then
					sides[side] = nil
					local list = wants[tableId]
					if list then
						list[side] = nil
					end
				end
			end
		end
		for tableId in seated do
			refreshTable(tableId)
		end
	end)
end

return MatchService
