--!strict
-- Partie u stolu bez Roblox API: dva hráči, nebo hráč proti počítači. Ve hře ji napojí
-- MatchService na TableService, RemoteEventy a hodiny Robloxu, v testech simulace (tests/sim)
-- na náhražky s virtuálním časem. O všem rozhoduje server, klient posílá jen úkony (action)
-- a dostává svůj pohled (env.send).
-- Partie má dvě strany, každou hraje člověk, nebo počítač. Když člověk během souboje dvou hráčů
-- odejde nebo mu třikrát propadne tah, jeho stranu převezme počítač. Co se stane při odchodu,
-- limit na tah a kdy začne partie dvou hráčů, říká TableRules.
local ComputerCaptain = require("./ComputerCaptain")
local Config = require("./Config")
local GameLogic = require("./GameLogic")
local MathUtils = require("./MathUtils")
local Measure = require("./Measure")
local MatchView = require("./MatchView")
local Placement = require("./Placement")
local Progress = require("./Progress")
local TableRules = require("./TableRules")
local TableSign = require("./TableSign")

local TableMatch = {}

-- Prostředí: všechno, co partie potřebuje ze světa. Hráč je jen klíč (Player, v testech tabulka).
export type Env = {
	now: () -> number, -- os.clock
	delay: (seconds: number, fn: () -> ()) -> (), -- task.delay
	newRandom: () -> (number, number) -> number, -- Random.new():NextInteger
	seatOf: (player: any) -> (string?, number), -- stůl a strana, kde hráč opravdu sedí
	occupant: (tableId: string, side: number) -> any,
	level: (tableId: string) -> number,
	leave: (player: any) -> (), -- zvednout hráče od stolu
	connected: (player: any) -> boolean,
	send: (player: any, payload: { [string]: any }?) -> (),
	onStatus: ((tableId: string, status: TableSign.Status) -> ())?, -- cedulka a mola u stolu
	profile: {
		shot: (player: any, n: number, hit: { string }, hitsBefore: { string }, tableLevel: number) -> Progress.Gain,
		win: (player: any, tableLevel: number) -> Progress.Gain,
		saveSoon: (player: any) -> (),
	},
	measure: Measure.Measure?, -- měření hry (mereni-hry); nil = nic se neměří
}

type Side = {
	player: any, -- kdo stranu hraje; po odchodu nil
	bot: boolean, -- za stranu střílí počítač
	forfeits: number, -- propadlé tahy v této partii
	name: string?, -- jméno postavy počítače, od chvíle, kdy stranu hraje počítač
}

type Match = {
	tableId: string,
	sides: { Side },
	vsPlayer: boolean, -- partie začala jako partie dvou hráčů
	state: GameLogic.State,
	generation: number,
	deadline: number, -- env.now(), kdy skončí rozmístění
	first: number?,
	random: (number, number) -> number,
	turnId: number, -- roste s každou změnou tahu, staré kontroly limitu podle něj poznají, že už neplatí
	turnStarted: number,
	warned: boolean,
	gains: { Progress.Gain }, -- co která strana v partii získala (jen výstřely člověka)
	measured: boolean, -- konec partie už změřen
	reported: { [number]: boolean }, -- strana už poslala počet chybných výsledků
}

type Timing = { fire: number, action: number, report: number }

-- Lodě před startem (lode-hned-po-usednuti): patří hráči i straně, drží je jen server.
type Draft = {
	player: any,
	ships: { { string } },
	random: (number, number) -> number,
}

export type Core = {
	action: (player: any, action: any, data: any) -> (), -- úkon od klienta (neověřený)
	seatChanged: (tableId: string, side: number, player: any) -> (), -- TableService.onChange
	playerRemoving: (player: any) -> (),
	match: (tableId: string) -> Match?, -- jen pro testy
}

function TableMatch.new(env: Env): Core
	local matches: { [string]: Match } = {}
	-- Kdo u stolu klepl na Hrát znovu nebo Hrát spolu, podle strany sedadla.
	local wants: { [string]: { [number]: boolean } } = {}
	local timing: { [any]: Timing } = {}
	local lastGeneration = 0
	local published: { [string]: string } = {} -- poslední stav cedulky podle stolu
	-- Postavy počítače po konci partie ještě CAPTAIN_STAY sedí, než doběhne efekt posledního výstřelu.
	-- Drží se u stolu, ne u partie: platí, i když hráč mezitím odejde a partie zanikne.
	local stays: { [string]: { untilTime: number, bots: { boolean }, names: { string } } } = {}
	local drafts: { [string]: { [number]: Draft } } = {} -- lodě před startem podle stolu a strany

	local function rngOf(match: Match): GameLogic.Rng
		return function(a: number, b: number): number
			return match.random(a, b)
		end
	end

	-- Partie pořád běží a nebyla mezitím zrušena ani nahrazena.
	local function alive(match: Match, generation: number): boolean
		return matches[match.tableId] == match and match.generation == generation
	end

	-- Stůl a strana, kde hráč opravdu sedí, jinak nil.
	local function seatOf(player: any): (string?, number)
		return env.seatOf(player)
	end

	local function wantsOf(tableId: string): { [number]: boolean }
		local list = wants[tableId]
		if not list then
			list = {}
			wants[tableId] = list
		end
		return list
	end

	local function sendTo(player: any, payload: { [string]: any }?)
		if env.connected(player) then
			env.send(player, payload)
		end
	end

	-- Pohled jedné strany. Obsahuje jen GameLogic.view té strany a pár příznaků bez lodí a jmen.
	local function viewFor(match: Match, side: number, event: MatchView.RawEvent?): MatchView.Payload
		local me, foe = match.sides[side], match.sides[3 - side]
		local other = env.occupant(match.tableId, 3 - side)
		return MatchView.build(match.state, side, {
			remaining = match.deadline - env.now(),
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
			if player and env.occupant(match.tableId, side) == player then
				sendTo(player, viewFor(match, side, event))
			end
		end
	end

	-- Partie a strana hráče u stolu, kde právě sedí.
	local function matchOf(player: any): (Match?, number)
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

	-- Smí hráč u stolu pokládat lodě před startem? Sedí a u stolu není rozehraná partie,
	-- ani jeho vlastní skončená (ta se opakuje přes again s prázdným mořem).
	local function canDraft(tableId: string, side: number, player: any): boolean
		local current = matches[tableId]
		return not (current and (current.state.phase ~= "finished" or current.sides[side].player == player))
	end

	-- Lodě hráče před startem. create: založí prázdné, když ještě nejsou.
	local function draftOf(player: any, create: boolean): Draft?
		local tableId, side = seatOf(player)
		if not tableId or not canDraft(tableId, side, player) then
			return nil
		end
		local list = drafts[tableId]
		if not list then
			if not create then
				return nil
			end
			list = {}
			drafts[tableId] = list
		end
		local draft = list[side]
		if draft and draft.player ~= player then
			draft = nil
		end
		if not draft and create then
			draft = { player = player, ships = {}, random = env.newRandom() }
			list[side] = draft
		end
		return draft
	end

	local function dropDraft(tableId: string, side: number)
		local list = drafts[tableId]
		if list then
			list[side] = nil
		end
	end

	-- Nabídka bez partie. Kdo smí pokládat lodě před startem, dostane jen své lodě.
	local function idleFor(player: any, tableId: string, side: number, event: MatchView.RawEvent?): MatchView.Payload
		local level = env.level(tableId)
		local current = matches[tableId]
		if current and current.state.phase ~= "finished" then
			-- U stolu se hraje partie, ve které hráč není: počká na konec.
			return MatchView.idle(level, false, "busy")
		end
		local draft = draftOf(player, false)
		local own: MatchView.Draft = { ships = if draft then draft.ships else {}, event = event }
		if env.occupant(tableId, 3 - side) then
			-- Druhý hráč právě dohrál: mohou hrát spolu, až klepnou oba.
			return MatchView.idle(level, true, "together", wantsOf(tableId)[side] == true, own)
		end
		return MatchView.idle(level, true, "alone", nil, own)
	end

	-- Pošle hráči aktuální stav: partii, nabídku bez partie, nebo nil, když nesedí.
	local function refresh(player: any)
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
		sendTo(player, idleFor(player, tableId, side, nil))
	end

	local function refreshTable(tableId: string)
		for side = 1, 2 do
			local player = env.occupant(tableId, side)
			if player then
				refresh(player)
			end
		end
	end

	-- Obnoví stav hráčům u stolu, kteří v partii nejsou (čekají na její konec).
	local function refreshOthers(match: Match)
		for side = 1, 2 do
			local player = env.occupant(match.tableId, side)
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

	-- Stranu odteď hraje počítač. Jméno postavy dostane jen jednou za partii.
	local function takeOver(match: Match, side: number)
		local s = match.sides[side]
		s.bot = true
		if not s.name then
			s.name = ComputerCaptain.pick(match.random)
		end
	end

	-- Stav stolu pro cedulku a mola: kdo sedí, fáze partie a délky položených lodí, nic víc.
	local function publish(tableId: string?)
		local onStatus = env.onStatus
		if not tableId or not onStatus then
			return
		end
		local match = matches[tableId]
		local phase: TableSign.Phase = if match then match.state.phase :: any else "none"
		local stay = stays[tableId]
		if stay and (env.now() >= stay.untilTime or phase == "placing" or phase == "battle") then
			stays[tableId] = nil
			stay = nil
		end
		local placed: { { number } } = { {}, {} }
		if match and phase == "placing" then
			for side = 1, 2 do
				for _, ship in match.state.players[side].ships do
					table.insert(placed[side], #ship)
				end
			end
		elseif phase == "none" or phase == "finished" then
			-- Před startem ubývají lodě na molu podle lodí, které hráč na místě položil.
			local list = drafts[tableId] or {}
			for side = 1, 2 do
				local draft = list[side]
				if draft and env.occupant(tableId, side) == draft.player then
					for _, ship in draft.ships do
						table.insert(placed[side], #ship)
					end
				end
			end
		end
		local status: TableSign.Status = {
			seated = { env.occupant(tableId, 1) ~= nil, env.occupant(tableId, 2) ~= nil },
			phase = phase,
			vsComputer = match ~= nil and (match.sides[1].bot or match.sides[2].bot),
			placed = placed,
			bots = if stay then stay.bots else { match ~= nil and match.sides[1].bot, match ~= nil and match.sides[2].bot },
			names = if stay then stay.names else {
				if match then match.sides[1].name or "" else "",
				if match then match.sides[2].name or "" else "",
			},
			stays = stay ~= nil,
		}
		local signature = TableSign.signature(status)
		if published[tableId] ~= signature then
			published[tableId] = signature
			onStatus(tableId, status)
		end
	end

	-- ---------- Tahy ----------

	local afterTurnChange: (match: Match) -> ()

	-- Počítač vystřelí za stranu na tahu, pokud ji hraje počítač.
	local function scheduleBot(match: Match)
		local generation = match.generation
		local turnId = match.turnId
		env.delay(Config.BOT_DELAY, function()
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
			local start = match.random(1, #options)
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
			local step = TableRules.turnStep(env.now() - match.turnStarted)
			if step == "warn" and not match.warned then
				match.warned = true
				send(match, nil)
			elseif step == "forfeit" then
				if GameLogic.pass(match.state, side) then
					return
				end
				-- Upozornění patřilo propadlému tahu, soupeř na tahu ho vidět nemá.
				match.warned = false
				s.forfeits += 1
				send(match, { kind = "forfeit", by = side })
				if TableRules.afterForfeit(s.forfeits) == "bot" then
					takeOver(match, side)
					local player = s.player
					if player and env.occupant(match.tableId, side) == player then
						sendTo(player, viewFor(match, side, { kind = "replaced" }))
					end
					-- Soupeř hned uvidí, že za druhou stranu hraje počítač.
					local other = match.sides[3 - side].player
					if other and env.occupant(match.tableId, 3 - side) == other then
						sendTo(other, viewFor(match, 3 - side, nil))
					end
				end
				afterTurnChange(match)
			end
		end
		env.delay(Config.TURN_WARN + 0.05, check)
		env.delay(Config.TURN_WARN + Config.TURN_FORFEIT + 0.05, check)
	end

	afterTurnChange = function(match: Match)
		match.turnId += 1
		match.turnStarted = env.now()
		match.warned = false
		if match.state.phase == "finished" then
			local tableId = match.tableId
			stays[tableId] = {
				untilTime = env.now() + Config.CAPTAIN_STAY,
				bots = { match.sides[1].bot, match.sides[2].bot },
				names = { match.sides[1].name or "", match.sides[2].name or "" },
			}
			env.delay(Config.CAPTAIN_STAY + 0.05, function()
				publish(tableId)
			end)
		end
		publish(match.tableId)
		if match.state.phase == "finished" then
			-- Konec partie: postup lidí se uloží hned.
			for _, s in match.sides do
				if s.player then
					env.profile.saveSoon(s.player)
				end
			end
			if env.measure and not match.measured then
				match.measured = true
				for _, s in match.sides do
					if s.player then
						env.measure.finished(s.player, match.state.tableLevel, not match.vsPlayer)
					end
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
		local first = match.random(1, 2)
		match.first = first
		GameLogic.start(match.state, first)
		send(match, { kind = "start", first = first })
		afterTurnChange(match)
	end

	-- Nová partie. humans: kdo hraje kterou stranu; strana bez hráče je počítač.
	local function newMatch(tableId: string, humans: { [number]: any })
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
			state = GameLogic.new(env.level(tableId)),
			generation = lastGeneration,
			deadline = env.now() + Config.PLACING_SECONDS,
			first = nil,
			random = env.newRandom(),
			turnId = 0,
			turnStarted = env.now(),
			warned = false,
			gains = { Progress.emptyGain(), Progress.emptyGain() },
			measured = false,
			reported = {},
		}
		local list = drafts[tableId] or {}
		for side, s in sides do
			if s.bot then
				local computer = match.state.players[side]
				computer.ships = GameLogic.fillShips({}, rngOf(match))
				computer.ready = true
				takeOver(match, side)
			else
				-- Lodě položené před startem zůstanou. S celou flotilou je strana hned hotová.
				local draft = list[side]
				if draft and draft.player == s.player then
					local me = match.state.players[side]
					me.ships = draft.ships
					me.ready = GameLogic.validFleet(draft.ships)
				end
			end
		end
		drafts[tableId] = nil
		matches[tableId] = match
		if env.measure then
			for _, s in sides do
				if s.player then
					env.measure.started(s.player, match.state.tableLevel, not match.vsPlayer)
				end
			end
		end

		-- Po vypršení času se chybějící lodě doplní každému, kdo ještě není hotový.
		local generation = match.generation
		env.delay(Config.PLACING_SECONDS, function()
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
		if match.state.players[1].ready and match.state.players[2].ready then
			-- Oba hotoví už při startu: rovnou souboj, bez rozmísťování.
			beginBattle(match)
		else
			send(match, nil)
		end
		refreshOthers(match)
	end

	-- Začne partie dvou hráčů? Po usednutí druhého ke stolu bez partie, nebo když oba chtějí hrát.
	local function tryTogether(tableId: string): boolean
		local one, two = env.occupant(tableId, 1), env.occupant(tableId, 2)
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
	local function wantAgain(tableId: string, side: number, player: any)
		if env.occupant(tableId, 3 - side) == nil then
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

	type Handler = (player: any, data: any) -> ()

	-- Partie hráče ve fázi rozmístění, kde ještě není hotový.
	local function placingMatch(player: any): (Match?, number)
		local match, side = matchOf(player)
		if match and match.state.phase == "placing" and not match.state.players[side].ready then
			return match, side
		end
		return nil, 0
	end

	-- Kam patří úkon s loděmi: rozmísťování v partii, nebo lodě před startem. Stejný kód pro obojí.
	type Target = {
		ships: { { string } },
		set: (ships: { { string } }) -> (),
		reply: (event: MatchView.RawEvent?) -> (),
		rng: GameLogic.Rng,
	}
	local function targetOf(player: any): Target?
		local match, side = placingMatch(player)
		if match then
			local me = match.state.players[side]
			return {
				ships = me.ships,
				set = function(ships: { { string } })
					me.ships = ships
				end,
				reply = function(event: MatchView.RawEvent?)
					sendTo(player, viewFor(match, side, event))
				end,
				rng = rngOf(match),
			}
		end
		local draft = draftOf(player, true)
		if not draft then
			return nil
		end
		local d = draft :: Draft
		local tableId, mySide = seatOf(player)
		return {
			ships = d.ships,
			set = function(ships: { { string } })
				d.ships = ships
			end,
			reply = function(event: MatchView.RawEvent?)
				if tableId then
					sendTo(player, idleFor(player, tableId, mySide, event))
				end
			end,
			rng = function(a: number, b: number): number
				return d.random(a, b)
			end,
		}
	end

	-- Měření: hráč položil lodě (první loď, celá flotila).
	local function measureShips(player: any, ships: { { string } })
		if env.measure then
			env.measure.ships(player, #ships, GameLogic.validFleet(ships))
		end
	end

	local handlers: { [string]: Handler } = {
		sync = function(player: any, _data: any)
			refresh(player)
		end,

		-- Hrát s počítačem (sedí sám), nebo Hrát spolu (čekal na konec partie, ve které nebyl).
		start = function(player: any, _data: any)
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

		place = function(player: any, data: any)
			local target = targetOf(player)
			if not target or type(data) ~= "table" then
				return
			end
			local ships, code =
				Placement.tap(target.ships, rawget(data, "row"), rawget(data, "col"), rawget(data, "vertical"))
			if code == "placed" or code == "lifted" then
				target.set(ships)
				target.reply({ kind = "placed" })
				measureShips(player, ships)
			else
				target.reply({ kind = "error", code = code })
			end
		end,

		random = function(player: any, _data: any)
			local target = targetOf(player)
			if not target then
				return
			end
			local ships = GameLogic.fillShips({}, target.rng)
			target.set(ships)
			target.reply({ kind = "placed" })
			measureShips(player, ships)
		end,

		-- Začít znovu: všechny lodě zpátky z moře, odpočet běží dál.
		clear = function(player: any, _data: any)
			local target = targetOf(player)
			if not target then
				return
			end
			target.set({})
			target.reply({ kind = "placed" })
		end,

		-- Přetažení položené lodě (Placement.move): z chyceného políčka na nové místo, pořadí lodí zůstane.
		move = function(player: any, data: any)
			local target = targetOf(player)
			if not target or type(data) ~= "table" then
				return
			end
			local ships, code = Placement.move(target.ships, rawget(data, "from"), rawget(data, "to"), rawget(data, "vertical"))
			if code == "moved" then
				target.set(ships)
				target.reply({ kind = "placed" })
			elseif code ~= "same" then
				target.reply({ kind = "error", code = "blocked" })
			end
		end,

		-- Vzít loď zpátky: zvedne naposledy položenou loď (lodě jsou v pořadí položení).
		undo = function(player: any, _data: any)
			local target = targetOf(player)
			if not target or #target.ships == 0 then
				return
			end
			local ships = table.clone(target.ships)
			table.remove(ships)
			target.set(ships)
			target.reply({ kind = "placed" })
		end,

		ready = function(player: any, _data: any)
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

		fire = function(player: any, data: any)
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
			Progress.addGain(gains, env.profile.shot(player, shot.number, shot.hit, hitsBefore, level))
			if match.state.phase == "finished" and match.state.winner == side then
				Progress.addGain(gains, env.profile.win(player, level))
			end
			if env.measure then
				env.measure.fired(player, #shot.hit > 0)
			end
			send(match, { kind = "shot", by = side, number = shot.number })
			afterTurnChange(match)
		end,

		-- Měření (mereni-hry): počet chybných výsledků za partii, jednou po konci partie.
		-- Nic ve hře nemění (U2). Pole number (F3: žádné nové pole), celé číslo 0 až Config.MEASURE.maxMistakes, jinak se zahodí.
		mistakes = function(player: any, data: any)
			local match, side = matchOf(player)
			if not match or match.state.phase ~= "finished" or match.reported[side] or type(data) ~= "table" then
				return
			end
			local count = rawget(data, "number")
			if type(count) ~= "number" or count ~= math.floor(count) or count < 0 or count > Config.MEASURE.maxMistakes then
				return
			end
			match.reported[side] = true
			if env.measure then
				env.measure.mistakes(player, count, match.state.tableLevel)
			end
		end,

		-- Tlačítko Odejít: server hráče zvedne. Co se stane s partií, řeší onSeatChange.
		leave = function(player: any, _data: any)
			if seatOf(player) then
				env.leave(player)
			end
		end,

		again = function(player: any, _data: any)
			local match, side = matchOf(player)
			if not match or match.state.phase ~= "finished" then
				return
			end
			wantAgain(match.tableId, side, player)
		end,
	}

	local function onAction(player: any, action: any, data: any)
		if type(action) ~= "string" then
			return
		end
		local handler = handlers[action]
		if not handler then
			return
		end
		-- Četnost: výstřel po FIRE_COOLDOWN od předchozího výstřelu, ostatní po ACTION_COOLDOWN od čehokoli.
		local now = env.now()
		local t = timing[player]
		if not t then
			t = { fire = -math.huge, action = -math.huge, report = -math.huge }
			timing[player] = t
		end
		if action == "fire" then
			if now - t.fire < Config.FIRE_COOLDOWN then
				return
			end
			t.fire = now
		elseif action == "mistakes" then
			-- Hlášení pro měření má vlastní časovač, ať nezdrží úkon hned po něm.
			if now - t.report < Config.MEASURE.reportCooldown then
				return
			end
			t.report = now
		elseif now - t.action < Config.ACTION_COOLDOWN then
			return
		end
		t.action = now
		local tableId = seatOf(player)
		handler(player, data)
		publish(tableId)
	end

	-- ---------- Sedadla ----------

	-- Hráč opustil partii (odchod, obnovení postavy, odpojení): podle fáze zrušit, nebo dohraje počítač.
	local function leaveMatch(match: Match, side: number)
		local s = match.sides[side]
		if s.player == nil then
			return
		end
		if env.measure and (match.state.phase == "placing" or match.state.phase == "battle") then
			env.measure.left(s.player, match.state.tableLevel, not match.vsPlayer, match.state.phase)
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
			takeOver(match, side)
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

	local seated: { [string]: { [number]: any } } = {}

	local function onSeatChange(tableId: string, side: number, player: any)
		local sides = seated[tableId]
		if not sides then
			sides = {}
			seated[tableId] = sides
		end
		local previous = sides[side]
		sides[side] = player
		if player ~= nil and player ~= previous and env.measure then
			env.measure.seated(player)
		end

		if previous and previous ~= player then
			-- Uvolněné nebo vyměněné sedadlo: kdo odešel, už hrát znovu nechce.
			local list = wants[tableId]
			if list then
				list[side] = nil
			end
			-- Lodě před startem odcházejí s hráčem.
			dropDraft(tableId, side)
			local match = matches[tableId]
			if match and match.sides[side].player == previous then
				leaveMatch(match, side)
			end
			refresh(previous)
		end
		-- U stolu bez partie sedí dva: partie dvou hráčů začne sama.
		if not tryTogether(tableId) then
			refreshTable(tableId)
		end
		publish(tableId)
	end

	local core = {} :: Core
	core.action = onAction
	core.seatChanged = onSeatChange
	function core.playerRemoving(player: any)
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
		for tableId, list in drafts do
			for side, draft in list do
				if draft.player == player then
					dropDraft(tableId, side)
				end
			end
		end
		for tableId in seated do
			refreshTable(tableId)
			publish(tableId)
		end
	end
	function core.match(tableId: string): Match?
		return matches[tableId]
	end
	return core
end

return TableMatch
