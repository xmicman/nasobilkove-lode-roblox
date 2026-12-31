--!strict
-- Rozmístění lodí po jednom klepnutí. Používá ho server, klient z něj jen kreslí křížky.
-- Lodě jsou seznamy políček "řádek,sloupec", délky podle Config.SHIP_LENGTHS.
local Config = require("./Config")
local GameLogic = require("./GameLogic")
local MathUtils = require("./MathUtils")

local Placement = {}

-- Délka další lodě, kterou hráč položí, nebo nil, když má všechny.
function Placement.nextLength(ships: { { string } }): number?
	local left = table.clone(Config.SHIP_LENGTHS)
	for _, ship in ships do
		local i = table.find(left, #ship)
		if i then
			table.remove(left, i)
		end
	end
	return left[1]
end

-- Klepnutí na políčko vlastního moře. Na loď ji zvedne, jinak položí další chybějící loď.
-- Vrací nové lodě a kód: "placed", "lifted", "full" (všechny položené), "blocked" (dotýkala by se), "bad" (mimo mřížku).
function Placement.tap(ships: { { string } }, row: any, col: any, vertical: any): ({ { string } }, string)
	if type(row) ~= "number" or type(col) ~= "number" or type(vertical) ~= "boolean" then
		return ships, "bad"
	end
	if row % 1 ~= 0 or col % 1 ~= 0 or not MathUtils.onGrid(row, col) then
		return ships, "bad"
	end
	local cell = MathUtils.key(row, col)
	for i, ship in ships do
		if table.find(ship, cell) then
			local result = table.clone(ships)
			table.remove(result, i)
			return result, "lifted"
		end
	end
	local length = Placement.nextLength(ships)
	if not length then
		return ships, "full"
	end
	local cells = GameLogic.shipCells(row, col, length, vertical)
	if not GameLogic.fits(ships, cells) then
		return ships, "blocked"
	end
	local result = table.clone(ships)
	table.insert(result, cells)
	return result, "placed"
end

-- Náhled lodě pod myší nebo prstem: políčka, kam by klepnutí položilo další loď, a jestli tam smí.
-- Stejný výpočet jako Placement.tap. nil: na políčku leží loď (klepnutí ji zvedne), všechny lodě
-- leží, nebo políčko není v mřížce.
export type Preview = { cells: { string }, ok: boolean }
function Placement.preview(ships: { { string } }, row: number, col: number, vertical: boolean): Preview?
	if row % 1 ~= 0 or col % 1 ~= 0 or not MathUtils.onGrid(row, col) then
		return nil
	end
	local cell = MathUtils.key(row, col)
	for _, ship in ships do
		if table.find(ship, cell) then
			return nil
		end
	end
	local length = Placement.nextLength(ships)
	if not length then
		return nil
	end
	local cells = GameLogic.shipCells(row, col, length, vertical)
	return { cells = cells, ok = GameLogic.fits(ships, cells) }
end

-- Přetažení položené lodě. from: políčko, za které hráč loď chytil, to: políčko při puštění,
-- vertical: směr přetahované lodě. Loď se drží za chycené políčko, u kraje se posune dovnitř
-- (GameLogic.shipCells) a nesmí se dotýkat ostatních lodí. Zůstane na stejném místě v seznamu.
local function moveTarget(ships: { { string } }, from: any, to: any, vertical: any): (number?, { string }?, string)
	if type(from) ~= "table" or type(to) ~= "table" or type(vertical) ~= "boolean" then
		return nil, nil, "bad"
	end
	local fr, fc = rawget(from, "row"), rawget(from, "col")
	local tr, tc = rawget(to, "row"), rawget(to, "col")
	for _, v in { fr, fc, tr, tc } do
		if type(v) ~= "number" or v % 1 ~= 0 then
			return nil, nil, "bad"
		end
	end
	if not MathUtils.onGrid(fr, fc) or not MathUtils.onGrid(tr, tc) then
		return nil, nil, "bad"
	end
	local grabbed = MathUtils.key(fr, fc)
	for index, ship in ships do
		local at = table.find(ship, grabbed)
		if at then
			local offset = at - 1
			local row = if vertical then math.max(1, tr - offset) else tr
			local col = if vertical then tc else math.max(1, tc - offset)
			local cells = GameLogic.shipCells(row, col, #ship, vertical)
			local others = table.clone(ships)
			table.remove(others, index)
			if not GameLogic.fits(others, cells) then
				return index, cells, "blocked"
			end
			if table.concat(cells, ";") == table.concat(ship, ";") then
				return index, cells, "same"
			end
			return index, cells, "moved"
		end
	end
	return nil, nil, "bad"
end

-- Vrací nové lodě a kód: "moved", "same" (stejné místo), "blocked" (dotýkala by se), "bad" (data, mřížka, from není na lodi).
function Placement.move(ships: { { string } }, from: any, to: any, vertical: any): ({ { string } }, string)
	local index, cells, code = moveTarget(ships, from, to, vertical)
	if code ~= "moved" or not index or not cells then
		return ships, code
	end
	local result = table.clone(ships)
	result[index] = cells
	return result, "moved"
end

-- Náhled přetahované lodě: políčka a jestli tam smí. nil: chybná data nebo from není na lodi.
function Placement.movePreview(ships: { { string } }, from: any, to: any, vertical: any): Preview?
	local _, cells, code = moveTarget(ships, from, to, vertical)
	if not cells then
		return nil
	end
	return { cells = cells, ok = code ~= "blocked" }
end

-- Směr položené lodě: nastojato, když se políčka liší řádkem.
function Placement.isVertical(ship: { string }): boolean
	if #ship < 2 then
		return false
	end
	local r1 = MathUtils.pair(ship[1])
	local r2 = MathUtils.pair(ship[2])
	return r1 ~= r2
end

-- Políčka, kam už další loď nesmí (sousedí s lodí i rohem). Když jsou položené všechny, nic.
function Placement.blocked(ships: { { string } }): { [string]: boolean }
	local out: { [string]: boolean } = {}
	if not Placement.nextLength(ships) then
		return out
	end
	local taken: { [string]: boolean } = {}
	for _, ship in ships do
		for _, cell in ship do
			taken[cell] = true
		end
	end
	for _, ship in ships do
		for _, cell in ship do
			local x, y = MathUtils.pair(cell)
			for dx = -1, 1 do
				for dy = -1, 1 do
					local u, v = x + dx, y + dy
					local key = MathUtils.key(u, v)
					if MathUtils.onGrid(u, v) and not taken[key] then
						out[key] = true
					end
				end
			end
		end
	end
	return out
end

return Placement
