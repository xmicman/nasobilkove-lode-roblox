--!strict
-- Pravidla jedné partie. Bez Roblox API, bez hodin a bez vlastní náhody (rng se předává),
-- aby šla spustit v testech mimo Studio. Hráči jsou 1 a 2. Stav drží jen server.
local Config = require("./Config")
local MathUtils = require("./MathUtils")

export type Shot = { number: number, hit: { string }, sunk: { { string } }, superBomb: boolean }
export type Player = { ships: { { string } }, shots: { Shot }, ready: boolean }
export type State = {
	phase: "placing" | "battle" | "finished",
	tableLevel: number,
	turn: number,
	winner: number?,
	players: { Player },
}
export type Rng = (number, number) -> number

local GameLogic = {}

local TOTAL = 0
for _, length in Config.SHIP_LENGTHS do
	TOTAL += length
end

function GameLogic.new(tableLevel: number): State
	local function player(): Player
		return { ships = {}, shots = {}, ready = false }
	end
	return { phase = "placing", tableLevel = tableLevel, turn = 1, winner = nil, players = { player(), player() } }
end

-- ---------- Rozmístění ----------

-- Loď přes políčko [x, y]; u kraje se posune dovnitř mřížky.
function GameLogic.shipCells(x: number, y: number, length: number, vertical: boolean): { string }
	if vertical then
		x = math.min(x, Config.GRID_SIZE - length + 1)
	else
		y = math.min(y, Config.GRID_SIZE - length + 1)
	end
	local cells = {}
	for i = 0, length - 1 do
		table.insert(cells, if vertical then MathUtils.key(x + i, y) else MathUtils.key(x, y + i))
	end
	return cells
end

function GameLogic.near(a: string, b: string): boolean
	local x, y = MathUtils.pair(a)
	local u, v = MathUtils.pair(b)
	return math.abs(x - u) < 2 and math.abs(y - v) < 2
end

-- Lodě se nesmějí dotýkat, ani rohem.
function GameLogic.fits(ships: { { string } }, cells: { string }): boolean
	for _, ship in ships do
		for _, a in ship do
			for _, b in cells do
				if GameLogic.near(a, b) then
					return false
				end
			end
		end
	end
	return true
end

local function missingLengths(ships: { { string } }): { number }
	local left = table.clone(Config.SHIP_LENGTHS)
	for _, ship in ships do
		local i = table.find(left, #ship)
		if i then
			table.remove(left, i)
		end
	end
	return left
end

-- Doplní chybějící lodě náhodně a už položené nechá na místě.
function GameLogic.fillShips(ships: { { string } }, rng: Rng): { { string } }
	local result = table.clone(ships)
	for _, length in missingLengths(ships) do
		local cells
		repeat
			cells = GameLogic.shipCells(rng(1, Config.GRID_SIZE), rng(1, Config.GRID_SIZE), length, rng(1, 2) == 1)
		until GameLogic.fits(result, cells)
		table.insert(result, cells)
	end
	return result
end

-- Ověří celé rozmístění od klienta: správné délky, rovné souvislé lodě v mřížce a bez dotyku.
function GameLogic.validFleet(ships: any): boolean
	if type(ships) ~= "table" or #ships ~= #Config.SHIP_LENGTHS then
		return false
	end
	local left = table.clone(Config.SHIP_LENGTHS)
	local placed = {}
	for _, ship in ships do
		if type(ship) ~= "table" then
			return false
		end
		local i = table.find(left, #ship)
		local first = ship[1]
		if not i or type(first) ~= "string" or not string.match(first, "^%d%d?,%d%d?$") then
			return false
		end
		table.remove(left, i)
		local x, y = MathUtils.pair(first)
		local straight = false
		for _, vertical in { false, true } do
			if MathUtils.onGrid(x, y) and table.concat(GameLogic.shipCells(x, y, #ship, vertical), ";") == table.concat(ship, ";") then
				straight = true
			end
		end
		if not straight or not GameLogic.fits(placed, ship) then
			return false
		end
		table.insert(placed, ship)
	end
	return true
end

function GameLogic.start(state: State, firstPlayer: number)
	state.phase = "battle"
	state.turn = firstPlayer
end

-- ---------- Souboj ----------

function GameLogic.hits(state: State, player: number): number
	local count = 0
	for _, shot in state.players[player].shots do
		count += #shot.hit
	end
	return count
end

local function wasFired(player: Player, n: number): boolean
	for _, shot in player.shots do
		if shot.number == n then
			return true
		end
	end
	return false
end

-- Vrátí kód chyby, nebo nil. Chybný výstřel tah nestojí.
function GameLogic.check(state: State, player: number, raw: any): string?
	if state.phase ~= "battle" then
		return "wrong_phase"
	elseif state.turn ~= player then
		return "not_your_turn"
	end
	local n = MathUtils.parseNumber(raw)
	if not n then
		return "bad_number"
	elseif #MathUtils.cellsFor(n) == 0 then
		return "not_in_table"
	elseif wasFired(state.players[player], n) then
		return "repeated"
	end
	return nil
end

function GameLogic.fire(state: State, player: number, raw: any): (Shot?, string?)
	local err = GameLogic.check(state, player, raw)
	if err then
		return nil, err
	end
	local n = MathUtils.parseNumber(raw) :: number
	local me, foe = state.players[player], state.players[3 - player]
	local allHits: { [string]: boolean } = {}
	for _, shot in me.shots do
		for _, cell in shot.hit do
			allHits[cell] = true
		end
	end
	local hit, sunk = {}, {}
	local cells = MathUtils.cellsFor(n)
	for _, ship in foe.ships do
		local touched, whole = false, true
		for _, cell in ship do
			if table.find(cells, cell) then
				touched = true
				allHits[cell] = true
				table.insert(hit, cell)
			end
			whole = whole and allHits[cell] == true
		end
		if touched and whole then
			table.insert(sunk, ship)
		end
	end
	local shot: Shot = { number = n, hit = hit, sunk = sunk, superBomb = #cells > 2 }
	table.insert(me.shots, shot)
	if GameLogic.hits(state, player) == TOTAL then
		state.phase = "finished"
		state.winner = player
	else
		state.turn = 3 - player
	end
	return shot, nil
end

-- Propadnutí tahu: tah přejde na soupeře bez výstřelu. Počet propadnutí si drží volající.
function GameLogic.pass(state: State, player: number): string?
	if state.phase ~= "battle" then
		return "wrong_phase"
	elseif state.turn ~= player then
		return "not_your_turn"
	end
	state.turn = 3 - player
	return nil
end

-- Jediná podoba stavu, která smí opustit server. Soupeřovy lodě až po konci partie.
function GameLogic.view(state: State, player: number): { [string]: any }
	local me, foe = state.players[player], state.players[3 - player]
	return {
		phase = state.phase,
		tableLevel = state.tableLevel,
		yourTurn = state.phase == "battle" and state.turn == player,
		won = if state.winner then state.winner == player else nil,
		ships = me.ships,
		shots = me.shots,
		ready = me.ready,
		foeShots = foe.shots,
		foeReady = foe.ready,
		foeShips = if state.phase == "finished" then foe.ships else nil,
	}
end

-- ---------- Počítač ----------

-- Po zásahu zkouší sousední políčka, jinak střílí náhodně. Čte jen vlastní výstřely.
function GameLogic.botOptions(state: State, player: number): { number }
	local me = state.players[player]
	local opened, sunk, hit = {}, {}, {}
	for _, shot in me.shots do
		for _, cell in MathUtils.cellsFor(shot.number) do
			opened[cell] = true
		end
		for _, ship in shot.sunk do
			for _, cell in ship do
				sunk[cell] = true
			end
		end
	end
	for _, shot in me.shots do
		for _, cell in shot.hit do
			if not sunk[cell] then
				hit[cell] = true
			end
		end
	end
	local function useful(cell: string): boolean
		if opened[cell] then
			return false
		end
		for other in sunk do
			if GameLogic.near(cell, other) then
				return false
			end
		end
		return true
	end
	local lined, beside = {}, {}
	for cell in hit do
		local x, y = MathUtils.pair(cell)
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local u, v = x + d[1], y + d[2]
			if MathUtils.onGrid(u, v) and useful(MathUtils.key(u, v)) then
				table.insert(if hit[MathUtils.key(x - d[1], y - d[2])] then lined else beside, u * v)
			end
		end
	end
	if #lined > 0 then
		return lined
	elseif #beside > 0 then
		return beside
	end
	-- Každé číslo je v seznamu tolikrát, kolik užitečných políček odkryje.
	local bag, rest = {}, {}
	for _, n in MathUtils.tableNumbers() do
		if not wasFired(me, n) then
			table.insert(rest, n)
			for _, cell in MathUtils.cellsFor(n) do
				if useful(cell) then
					table.insert(bag, n)
				end
			end
		end
	end
	return if #bag > 0 then bag else rest
end

return GameLogic
