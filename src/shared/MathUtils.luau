--!strict
-- Čistá matematika násobilkové mřížky. Políčko je řetězec "řádek,sloupec".
local Config = require("./Config")
local SIZE = Config.GRID_SIZE

local MathUtils = {}

function MathUtils.key(x: number, y: number): string
	return `{x},{y}`
end

function MathUtils.pair(key: string): (number, number)
	local parts = string.split(key, ",")
	return tonumber(parts[1]) :: number, tonumber(parts[2]) :: number
end

function MathUtils.onGrid(x: number, y: number): boolean
	return x >= 1 and y >= 1 and x <= SIZE and y <= SIZE
end

-- Všechna políčka, jejichž součin je n.
function MathUtils.cellsFor(n: number): { string }
	local cells = {}
	for x = 1, SIZE do
		if n % x == 0 and n / x >= 1 and n / x <= SIZE then
			table.insert(cells, MathUtils.key(x, n // x))
		end
	end
	return cells
end

function MathUtils.isSuperBomb(n: number): boolean
	return #MathUtils.cellsFor(n) > 2
end

local RARITY = { "legendarni", "epicka", "neobvykla", "bezna" }
function MathUtils.rarity(n: number): string
	return RARITY[#MathUtils.cellsFor(n)]
end

function MathUtils.tableNumbers(): { number }
	local numbers = {}
	for n = 1, SIZE * SIZE do
		if #MathUtils.cellsFor(n) > 0 then
			table.insert(numbers, n)
		end
	end
	return numbers
end

-- Převede vstup hráče na celé číslo 1-100, jinak vrátí nil.
function MathUtils.parseNumber(raw: any): number?
	local text = if type(raw) == "number" then string.format("%.14g", raw) else raw
	if type(text) ~= "string" or not string.match(text, "^%d%d?%d?$") then
		return nil
	end
	local n = tonumber(text) :: number
	return if n >= 1 and n <= SIZE * SIZE then n else nil
end

-- Dětské vysvětlení, proč číslo v tabulce není.
function MathUtils.whyMissing(n: number): string
	local small = SIZE
	while n % small ~= 0 do
		small -= 1
	end
	local big = n // small
	local reason = if small == 1
		then `Je to prvočíslo, jde složit jen jako 1 × {n}.`
		else `Třeba {small} × {big} by šlo, ale {big} už je mimo tabulku.`
	return `Číslo {n} v násobilce 10 × 10 neexistuje! {reason}`
end

return MathUtils
