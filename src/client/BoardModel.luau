--!strict
-- Míření na mřížce soupeře. Jeden stav pro 3D stůl i plochou mřížku.
-- Bez Roblox API a bez require, aby šel testovat v Lune.
-- Políčko je řádek a sloupec, obojí 1 až size. Řádek × sloupec je příklad.

export type Rng = (number, number) -> number
export type Mark = "hit" | "miss" | "sunk"
-- Výstřel tak, jak ho posílá server v pohledu hráče. shown: během efektu výstřelu jen políčka,
-- která už dopadla (ShotTimeline.revealed); potopení se ukáže až s posledním dopadem.
export type Shot = { number: number, hit: { string }, sunk: { { string } }, shown: { [string]: boolean }? }
export type State = {
	size: number,
	row: number?,
	col: number?,
	-- false: sčítá se po sloupci zamířeného políčka („6 řad po 5“), true: po jeho řádku.
	flip: boolean,
	rng: Rng,
	-- Obtížnost stolu: hodnoty všech políček a mezisoučty v pruhu.
	showNumbers: boolean,
	showSum: boolean,
	-- Lehký stůl: svítí políčka se stejným číslem, dosah čísla a kam střílet po zásahu.
	tapToFire: boolean,
	reach: { [string]: number }, -- kolik políček číslo ještě zasáhne (Targets.reach)
	follow: { [string]: boolean }, -- kde může pokračovat zasažená loď (Targets.follow)
	marks: { [string]: Mark }, -- výsledky vlastních výstřelů v moři soupeře, klíč "řádek,sloupec"
	fired: { [number]: boolean }, -- čísla, která hráč už vystřelil
	tutorial: { [string]: boolean }, -- tutoriál: políčka, která svítí obrysem (i odkrytá, na každém stole)
}
export type Kind = "plain" | "inside" | "dim" | "run" | "goal" | "twin"
export type CellView = {
	kind: Kind, -- plain: nic se nemíří, inside: v obdélníku, dim: mimo, run: mezisoučet, goal: cíl, twin: stejné číslo jako cíl
	text: string?, -- hodnota, mezisoučet nebo „?“; nil = políčko bez čísla
	band: boolean, -- leží na pruhu od čísla na okraji k políčku
	mark: Mark?, -- zásah, voda nebo potopená loď
	glow: number?, -- lehký stůl: zesvětlení 0 až 3 podle dosahu čísla, nil = bez zesvětlení
	follow: boolean, -- lehký stůl: tady může pokračovat zasažená loď
	spot: boolean?, -- tutoriál: políčko svítí obrysem (BoardModel.setTutorial)
}
export type OwnView = {
	ship: boolean,
	blocked: boolean, -- při rozmísťování sem další loď nesmí
	mark: Mark?, -- výstřel soupeře
	text: string?, -- hodnota na lodi nebo na zasaženém políčku
}
export type Equation = { a: number, b: number, on: boolean }

local BoardModel = {}

function BoardModel.new(size: number, rng: Rng?): State
	return {
		size = size,
		row = nil,
		col = nil,
		flip = false,
		rng = rng or math.random,
		showNumbers = false,
		showSum = true,
		tapToFire = false,
		reach = {},
		follow = {},
		marks = {},
		fired = {},
		tutorial = {},
	}
end

-- Tutoriál: políčka moře soupeře, která svítí obrysem („řádek,sloupec“). Prázdný seznam nic nesvítí.
function BoardModel.setTutorial(state: State, cells: { string })
	table.clear(state.tutorial)
	for _, cell in cells do
		state.tutorial[cell] = true
	end
end

-- Nápověda podle stolu (Config.TABLES[level]).
function BoardModel.setLevel(state: State, showNumbers: boolean, showSum: boolean, tapToFire: boolean?)
	state.showNumbers, state.showSum, state.tapToFire = showNumbers, showSum, tapToFire == true
end

-- Lehký stůl: dosah čísel a políčka, kde může pokračovat zasažená loď. Prázdné mimo souboj.
function BoardModel.setTargets(state: State, reach: { [string]: number }, follow: { string })
	state.reach = reach
	table.clear(state.follow)
	for _, cell in follow do
		state.follow[cell] = true
	end
end

-- Výsledky výstřelů na políčkách: voda na všech políčkách čísla, zásah a potopená loď podle serveru.
function BoardModel.marks(shots: { Shot }, size: number): { [string]: Mark }
	local out: { [string]: Mark } = {}
	local complete: { [Shot]: boolean } = {}
	for _, shot in shots do
		local n = shot.number
		local shown = shot.shown
		local all = true
		for row = 1, size do
			local col = n // row
			if n % row == 0 and col >= 1 and col <= size then
				local key = `{row},{col}`
				if not shown or shown[key] then
					out[key] = "miss"
				else
					all = false
				end
			end
		end
		complete[shot] = all
		for _, cell in shot.hit do
			if not shown or shown[cell] then
				out[cell] = "hit"
			end
		end
	end
	for _, shot in shots do
		for _, ship in (if complete[shot] then shot.sunk else {}) do
			for _, cell in ship do
				out[cell] = "sunk"
			end
		end
	end
	return out
end

-- Vlastní výstřely hráče: kvůli značkám a kvůli výsledku v cíli u už vystřeleného čísla.
function BoardModel.setShots(state: State, shots: { Shot })
	state.marks = BoardModel.marks(shots, state.size)
	table.clear(state.fired)
	for _, shot in shots do
		state.fired[shot.number] = true
	end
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

-- Lehký stůl: stejná čísla svítí, obdélník se jen obtáhne a nic se neztlumí.
local function tapCell(state: State, row: number, col: number, mark: Mark?, shown: string?): CellView
	local key = `{row},{col}`
	-- Po zásahu se ukáže, kam loď pokračuje, jinak dosah čísla. Odkrytá políčka ani jedno nemají.
	local follow = not mark and state.follow[key] == true
	local reach = state.reach[key]
	local glow = if mark or next(state.follow) ~= nil or not reach then nil else reach - 1
	local ar, ac = state.row, state.col
	if not ar or not ac then
		return { kind = "plain", text = shown, band = false, mark = mark, glow = glow, follow = follow }
	end
	local band = (row == ar and col <= ac) or (col == ac and row <= ar)
	local value = row * col
	if row == ar and col == ac then
		return { kind = "goal", text = tostring(value), band = true, mark = mark, glow = glow, follow = follow }
	end
	local inside = row <= ar and col <= ac
	if not mark and value == ar * ac then
		return { kind = "twin", text = tostring(value), band = band, mark = nil, glow = glow, follow = follow }
	end
	return { kind = if inside then "inside" else "plain", text = shown, band = band, mark = mark, glow = glow, follow = follow }
end

local function cellView(state: State, row: number, col: number): CellView
	local mark = state.marks[`{row},{col}`]
	local value = tostring(row * col)
	-- Hodnota je vidět na lehkém stole a na zásahu. Voda zůstane prázdná, ať je hned poznat,
	-- že tam už nic není (vystřelené číslo je ve výpisu posledních výstřelů).
	local shown = if mark == "miss" then nil elseif state.showNumbers or mark then value else nil
	if state.tapToFire then
		return tapCell(state, row, col, mark, shown)
	end
	local ar, ac = state.row, state.col
	if not ar or not ac then
		return { kind = "plain", text = shown, band = false, mark = mark, follow = false }
	end
	local band = (row == ar and col <= ac) or (col == ac and row <= ar)
	if row == ar and col == ac then
		local known = state.showNumbers or state.fired[row * col] == true
		return { kind = "goal", text = if known then value else "?", band = true, mark = mark, follow = false }
	end
	if row > ar or col > ac then
		return { kind = "dim", text = shown, band = false, mark = mark, follow = false }
	end
	if state.showSum and not mark and ((state.flip and row == ar) or (not state.flip and col == ac)) then
		return { kind = "run", text = value, band = band, mark = nil, follow = false }
	end
	return { kind = "inside", text = shown, band = band, mark = mark, follow = false }
end

function BoardModel.cell(state: State, row: number, col: number): CellView
	local view = cellView(state, row, col)
	if state.tutorial[`{row},{col}`] then
		view.spot = true
	end
	return view
end

-- Lodě jako množina políček pro ownCell.
function BoardModel.cellSet(ships: { { string } }): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, ship in ships do
		for _, cell in ship do
			out[cell] = true
		end
	end
	return out
end

-- Políčko vlastního moře: loď, křížek při rozmísťování a výstřely soupeře.
function BoardModel.ownCell(
	ships: { [string]: boolean },
	blocked: { [string]: boolean },
	foeMarks: { [string]: Mark },
	row: number,
	col: number
): OwnView
	local key = `{row},{col}`
	local ship = ships[key] == true
	local mark = foeMarks[key]
	return {
		ship = ship,
		blocked = blocked[key] == true and not ship,
		mark = mark,
		-- Voda bez čísla, stejně jako v moři soupeře.
		text = if ship or (mark and mark ~= "miss") then tostring(row * col) else nil,
	}
end

-- Číslo na okraji leží na pruhu, když patří zamířenému řádku nebo sloupci.
function BoardModel.rowLabelOn(state: State, row: number): boolean
	return state.row == row
end
function BoardModel.colLabelOn(state: State, col: number): boolean
	return state.col == col
end

-- Příklad v obou pořadích, u čtvercového čísla jen jednou. „on“ je ten, po kterém se sčítá.
-- Výsledek v příkladu u zamířeného políčka: známá hodnota (lehký stůl nebo už vystřelené číslo), jinak nil („?“).
-- Napsané číslo sem nepatří, je jen na tlačítku výstřelu (invariant U1, priklad-bez-rozepsaneho-cisla).
function BoardModel.equationResult(state: State): string?
	local row, col = state.row, state.col
	if not row or not col then
		return nil
	end
	local text = BoardModel.cell(state, row, col).text
	return if text and text ~= "?" then text else nil
end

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
