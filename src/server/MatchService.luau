--!strict
-- Partie proti počítači u stolu. O všem rozhoduje server, klient posílá jen úkony
-- přes Remotes.MatchAction a dostává svůj pohled přes Remotes.MatchState.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local GameLogic = require(Shared:WaitForChild("GameLogic"))
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local MatchView = require(Shared:WaitForChild("MatchView"))
local Placement = require(Shared:WaitForChild("Placement"))
local TableService = require(script.Parent.TableService)

local MatchService = {}

type Match = {
	tableId: string,
	side: number, -- strana hráče, počítač má 3 - side
	player: Player,
	state: GameLogic.State,
	generation: number,
	deadline: number, -- os.clock(), kdy skončí rozmístění
	first: number?,
	random: Random,
}

type Timing = { fire: number, action: number }

local matches: { [string]: Match } = {}
local timing: { [Player]: Timing } = {}
local lastGeneration = 0
local started = false
local stateEvent: RemoteEvent

local function bot(match: Match): number
	return 3 - match.side
end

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

local function sendTo(player: Player, payload: { [string]: any }?)
	if player.Parent == Players then
		stateEvent:FireClient(player, payload)
	end
end

local function send(match: Match, event: MatchView.RawEvent?)
	sendTo(
		match.player,
		MatchView.build(match.state, match.side, {
			remaining = match.deadline - os.clock(),
			first = match.first,
			event = event,
		})
	)
end

-- Partie hráče u stolu, kde právě sedí.
local function matchOf(player: Player): Match?
	local tableId, side = seatOf(player)
	if not tableId then
		return nil
	end
	local match = matches[tableId]
	if match and match.player == player and match.side == side then
		return match
	end
	return nil
end

-- Pošle hráči aktuální stav: partii, nabídku bez partie, nebo nil, když nesedí.
local function refresh(player: Player)
	local tableId, side = seatOf(player)
	if not tableId then
		sendTo(player, nil)
		return
	end
	local match = matchOf(player)
	if match then
		send(match, nil)
		return
	end
	local canStart = TableService.occupant(tableId, 3 - side) == nil and matches[tableId] == nil
	sendTo(player, MatchView.idle(TableService.level(tableId), canStart))
end

local function cancel(match: Match)
	if matches[match.tableId] == match then
		matches[match.tableId] = nil
	end
	match.generation = -1
end

-- ---------- Tahy ----------

local scheduleBot: (match: Match) -> ()

local function afterShot(match: Match)
	if match.state.phase == "battle" and match.state.turn == bot(match) then
		scheduleBot(match)
	end
end

scheduleBot = function(match: Match)
	local generation = match.generation
	task.delay(Config.BOT_DELAY, function()
		if not alive(match, generation) then
			return
		end
		local state = match.state
		local me = bot(match)
		if state.phase ~= "battle" or state.turn ~= me then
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
				afterShot(match)
				return
			end
		end
	end)
end

local function beginBattle(match: Match)
	local first = match.random:NextInteger(1, 2)
	match.first = first
	GameLogic.start(match.state, first)
	send(match, { kind = "start", first = first })
	afterShot(match)
end

local function newMatch(player: Player, tableId: string, side: number)
	local old = matches[tableId]
	if old then
		cancel(old)
	end
	lastGeneration += 1
	local match: Match = {
		tableId = tableId,
		side = side,
		player = player,
		state = GameLogic.new(TableService.level(tableId)),
		generation = lastGeneration,
		deadline = os.clock() + Config.PLACING_SECONDS,
		first = nil,
		random = Random.new(),
	}
	local computer = match.state.players[bot(match)]
	computer.ships = GameLogic.fillShips({}, rngOf(match))
	computer.ready = true
	matches[tableId] = match

	local generation = match.generation
	task.delay(Config.PLACING_SECONDS, function()
		if not alive(match, generation) or match.state.phase ~= "placing" then
			return
		end
		local me = match.state.players[match.side]
		me.ships = GameLogic.fillShips(me.ships, rngOf(match))
		me.ready = true
		beginBattle(match)
	end)
	send(match, nil)
end

-- ---------- Úkony hráče ----------

type Handler = (player: Player, data: any) -> ()

-- Partie hráče ve fázi rozmístění, kde ještě není hotový.
local function placingMatch(player: Player): Match?
	local match = matchOf(player)
	if match and match.state.phase == "placing" and not match.state.players[match.side].ready then
		return match
	end
	return nil
end

local handlers: { [string]: Handler } = {
	sync = function(player: Player, _data: any)
		refresh(player)
	end,

	start = function(player: Player, _data: any)
		local tableId, side = seatOf(player)
		if not tableId or TableService.occupant(tableId, 3 - side) ~= nil then
			return
		end
		local current = matches[tableId]
		if current and current.state.phase ~= "finished" then
			return
		end
		newMatch(player, tableId, side)
	end,

	place = function(player: Player, data: any)
		local match = placingMatch(player)
		if not match or type(data) ~= "table" then
			return
		end
		local me = match.state.players[match.side]
		local ships, code = Placement.tap(me.ships, rawget(data, "row"), rawget(data, "col"), rawget(data, "vertical"))
		if code == "placed" or code == "lifted" then
			me.ships = ships
			send(match, { kind = "placed" })
		else
			send(match, { kind = "error", code = code })
		end
	end,

	random = function(player: Player, _data: any)
		local match = placingMatch(player)
		if not match then
			return
		end
		match.state.players[match.side].ships = GameLogic.fillShips({}, rngOf(match))
		send(match, { kind = "placed" })
	end,

	ready = function(player: Player, _data: any)
		local match = placingMatch(player)
		if not match then
			return
		end
		local me = match.state.players[match.side]
		if not GameLogic.validFleet(me.ships) then
			send(match, { kind = "error", code = "not_ready" })
			return
		end
		me.ready = true
		beginBattle(match)
	end,

	fire = function(player: Player, data: any)
		local match = matchOf(player)
		if not match or match.state.phase ~= "battle" or type(data) ~= "table" then
			return
		end
		local raw = rawget(data, "number")
		local shot, err = GameLogic.fire(match.state, match.side, raw)
		if not shot then
			send(match, { kind = "error", code = err or "bad_number", number = MathUtils.parseNumber(raw) })
			return
		end
		send(match, { kind = "shot", by = match.side, number = shot.number })
		afterShot(match)
	end,

	-- Tlačítko Odejít: server hráče zvedne. Partii zruší onSeatChange po uvolnění sedadla.
	leave = function(player: Player, _data: any)
		if seatOf(player) then
			TableService.leave(player)
		end
	end,

	again = function(player: Player, _data: any)
		local match = matchOf(player)
		if not match or match.state.phase ~= "finished" then
			return
		end
		newMatch(player, match.tableId, match.side)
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

local seated: { [string]: { [number]: Player } } = {}

local function onSeatChange(tableId: string, side: number, player: Player?)
	local sides = seated[tableId]
	if not sides then
		sides = {}
		seated[tableId] = sides
	end
	local previous = sides[side]
	sides[side] = player

	-- Uvolněné sedadlo s partií: partie zanikne bez vítěze.
	if player == nil then
		local match = matches[tableId]
		if match and match.side == side then
			cancel(match)
		end
	end
	if previous and previous ~= player then
		refresh(previous)
	end
	if player then
		refresh(player)
	end
	local other = sides[3 - side]
	if other then
		refresh(other)
	end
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
			if match.player == player then
				cancel(match)
			end
		end
		for _, sides in seated do
			for side, who in sides do
				if who == player then
					sides[side] = nil
				end
			end
		end
	end)
end

return MatchService
