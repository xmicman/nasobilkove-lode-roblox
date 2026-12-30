--!strict
-- Nápověda lehkého stolu: kam se vyplatí střílet. Čte jen vlastní výstřely hráče,
-- tedy to, co mu server už poslal, polohu lodí soupeře nezná. Bez Roblox API, testuje se v Lune.
local GameLogic = require("./GameLogic")
local MathUtils = require("./MathUtils")

export type Shot = { number: number, hit: { string }, sunk: { { string } } }

local Targets = {}

-- Odkrytá políčka (všechna políčka vystřelených čísel), potopené lodě a zásahy do nepotopených lodí.
local function scan(shots: { Shot }): ({ [string]: boolean }, { [string]: boolean }, { [string]: boolean })
	local opened, sunk, hit = {}, {}, {}
	for _, shot in shots do
		for _, cell in MathUtils.cellsFor(shot.number) do
			opened[cell] = true
		end
		for _, ship in shot.sunk do
			for _, cell in ship do
				sunk[cell] = true
			end
		end
	end
	for _, shot in shots do
		for _, cell in shot.hit do
			if not sunk[cell] then
				hit[cell] = true
			end
		end
	end
	return opened, sunk, hit
end

-- Políčko, kde ještě může být loď: není odkryté a nesousedí s potopenou lodí.
local function usefulCheck(opened: { [string]: boolean }, sunk: { [string]: boolean }): (string) -> boolean
	return function(cell: string): boolean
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
end

-- Pro každé políčko, kde ještě může být loď, kolik takových políček má stejné číslo (1 až 4).
function Targets.reach(shots: { Shot }): { [string]: number }
	local opened, sunk = scan(shots)
	local useful = usefulCheck(opened, sunk)
	local out: { [string]: number } = {}
	for _, n in MathUtils.tableNumbers() do
		local cells = {}
		for _, cell in MathUtils.cellsFor(n) do
			if useful(cell) then
				table.insert(cells, cell)
			end
		end
		for _, cell in cells do
			out[cell] = #cells
		end
	end
	return out
end

-- Políčka, kde může pokračovat zasažená a nepotopená loď. Každá loď zvlášť: sousedé zásahu,
-- při dvou a více zásazích v řadě jen konce. Lodě se nedotýkají, takže sousední zásahy patří jedné lodi.
-- Prázdný seznam: žádná taková loď není a má se ukázat dosah.
function Targets.follow(shots: { Shot }): { string }
	local opened, sunk, hit = scan(shots)
	local useful = usefulCheck(opened, sunk)
	local out, added = {}, {}
	local function add(x: number, y: number)
		local cell = MathUtils.key(x, y)
		if MathUtils.onGrid(x, y) and not added[cell] and useful(cell) then
			added[cell] = true
			table.insert(out, cell)
		end
	end
	local starts = {}
	for cell in hit do
		table.insert(starts, cell)
	end
	table.sort(starts)
	local seen = {}
	for _, start in starts do
		if not seen[start] then
			-- Souvislá skupina zásahů jedné lodi.
			seen[start] = true
			local group, i = { start }, 1
			while i <= #group do
				local x, y = MathUtils.pair(group[i])
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local next = MathUtils.key(x + d[1], y + d[2])
					if hit[next] and not seen[next] then
						seen[next] = true
						table.insert(group, next)
					end
				end
				i += 1
			end
			local x0, y0 = MathUtils.pair(group[1])
			local x1, y1, x2, y2 = x0, y0, x0, y0
			for _, cell in group do
				local x, y = MathUtils.pair(cell)
				x1, y1, x2, y2 = math.min(x1, x), math.min(y1, y), math.max(x2, x), math.max(y2, y)
			end
			if #group == 1 then
				add(x0 - 1, y0)
				add(x0 + 1, y0)
				add(x0, y0 - 1)
				add(x0, y0 + 1)
			elseif x1 == x2 then
				add(x1, y1 - 1)
				add(x1, y2 + 1)
			else
				add(x1 - 1, y1)
				add(x2 + 1, y1)
			end
		end
	end
	return out
end

-- Políčka se stejným číslem.
function Targets.twins(n: number): { string }
	return MathUtils.cellsFor(n)
end

return Targets
