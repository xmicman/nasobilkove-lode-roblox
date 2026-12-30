--!strict
-- Nápověda k zamířenému políčku: opakovaný součet a soused. Vrací jen čísla, věty skládá klient v Texts.
local MathUtils = require("./MathUtils")

local Hints = {}

export type Sum = { count: number, size: number, byRows: boolean }
export type Neighbour = { n: number, d: number }

-- byRows: „6 řad po 5“ (sčítá se po sloupci), jinak „5 sloupců po 6“.
function Hints.sum(row: number, col: number, flip: boolean): Sum
	if flip then
		return { count = col, size = row, byRows = false }
	end
	return { count = row, size = col, byRows = true }
end

-- Zasažené políčko hned vedle: stačí přičíst nebo ubrat jednu řadu či sloupec. Jinak nil.
function Hints.neighbour(row: number, col: number, hits: { string }): Neighbour?
	local set: { [string]: boolean } = {}
	for _, cell in hits do
		set[cell] = true
	end
	for _, d in { { row, col - 1, row }, { row - 1, col, col }, { row, col + 1, -row }, { row + 1, col, -col } } do
		if MathUtils.onGrid(d[1], d[2]) and set[MathUtils.key(d[1], d[2])] then
			return { n = d[1] * d[2], d = d[3] }
		end
	end
	return nil
end

return Hints
