--!strict
-- Míření na mřížce soupeře. Jeden stav pro 3D stůl i plochou mřížku.
-- Bez Roblox API a bez require, aby šel testovat v Lune.
-- Políčko je řádek a sloupec, obojí 1 až size. Řádek × sloupec je příklad.

export type Rng = (number, number) -> number
export type State = {
	size: number,
	row: number?,
	col: number?,
	-- false: sčítá se po sloupci zamířeného políčka („6 řad po 5“), true: po jeho řádku.
	flip: boolean,
	rng: Rng,
}
export type Kind = "plain" | "inside" | "dim" | "run" | "goal"
export type CellView = {
	kind: Kind, -- plain: nic se nemíří, inside: v obdélníku, dim: mimo, run: mezisoučet, goal: cíl
	text: string?, -- mezisoučet nebo „?“
	band: boolean, -- leží na pruhu od čísla na okraji k políčku
}
export type Equation = { a: number, b: number, on: boolean }

local BoardModel = {}

function BoardModel.new(size: number, rng: Rng?): State
	return { size = size, row = nil, col = nil, flip = false, rng = rng or math.random }
end

function BoardModel.onGrid(state: State, row: number, col: number): boolean
	return row >= 1 and col >= 1 and row <= state.size and col <= state.size and row % 1 == 0 and col % 1 == 0
end

-- Klepnutí na políčko: zamíří, na totéž políčko podruhé míření zruší. Vrací, jestli se něco změnilo.
function BoardModel.tap(state: State, row: number, col: number): boolean
	if not BoardModel.onGrid(state, row, col) then
		return false
	end
	if state.row == row and state.col == col then
		BoardModel.clear(state)
		return true
	end
	state.row, state.col = row, col
	-- Na kraji je směr pevný, jinak by zbyl jediný sčítanec. Jinde se losuje.
	state.flip = row == 1 or (col > 1 and state.rng(0, 1) == 1)
	return true
end

function BoardModel.clear(state: State)
	state.row, state.col, state.flip = nil, nil, false
end

-- Přepne směr sčítání, jde jen tam, kde se ukazují dva různé příklady.
function BoardModel.setFlip(state: State, flip: boolean): boolean
	local row, col = state.row, state.col
	if not row or not col or row == 1 or col == 1 or row == col or state.flip == flip then
		return false
	end
	state.flip = flip
	return true
end

function BoardModel.cell(state: State, row: number, col: number): CellView
	local ar, ac = state.row, state.col
	if not ar or not ac then
		return { kind = "plain", text = nil, band = false }
	end
	local band = (row == ar and col <= ac) or (col == ac and row <= ar)
	if row == ar and col == ac then
		return { kind = "goal", text = "?", band = true }
	end
	if row > ar or col > ac then
		return { kind = "dim", text = nil, band = false }
	end
	if (state.flip and row == ar) or (not state.flip and col == ac) then
		return { kind = "run", text = tostring(row * col), band = band }
	end
	return { kind = "inside", text = nil, band = band }
end

-- Číslo na okraji leží na pruhu, když patří zamířenému řádku nebo sloupci.
function BoardModel.rowLabelOn(state: State, row: number): boolean
	return state.row == row
end
function BoardModel.colLabelOn(state: State, col: number): boolean
	return state.col == col
end

-- Příklad v obou pořadích, u čtvercového čísla jen jednou. „on“ je ten, po kterém se sčítá.
function BoardModel.equations(state: State): { Equation }
	local row, col = state.row, state.col
	if not row or not col then
		return {}
	end
	if row == col then
		return { { a = row, b = col, on = true } }
	end
	return { { a = row, b = col, on = not state.flip }, { a = col, b = row, on = state.flip } }
end

return BoardModel
