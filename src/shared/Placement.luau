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
