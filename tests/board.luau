--!strict
-- Testy míření na mřížce. Spouští je tests/run.luau.
local BoardModel = require("../src/client/BoardModel")

return function(expect: (string, any, any) -> ())
	local function never(_a: number, _b: number): number
		return 0
	end
	local function always(_a: number, b: number): number
		return b
	end
	local function kinds(state, cells: { { number } })
		local out = {}
		for _, c in cells do
			local view = BoardModel.cell(state, c[1], c[2])
			table.insert(out, `{view.kind}:{view.text or ""}:{view.band}`)
		end
		return out
	end

	-- 6 × 5: pruhy, mezisoučty ve sloupci 5 a příklad v obou pořadích
	local b = BoardModel.new(10, never)
	expect("6 × 5 zamíří", BoardModel.tap(b, 6, 5), true)
	expect("6 × 5 příklady", BoardModel.equations(b), { { a = 6, b = 5, on = true }, { a = 5, b = 6, on = false } })
	local band, stray = 0, {}
	for row = 1, 10 do
		for col = 1, 10 do
			if BoardModel.cell(b, row, col).band then
				band += 1
				if not ((row == 6 and col <= 5) or (col == 5 and row <= 6)) then
					table.insert(stray, `{row},{col}`)
				end
			end
		end
	end
	expect("6 × 5 pruhy mají 10 políček", band, 10)
	expect("6 × 5 pruhy jen k políčku", stray, {})
	expect(
		"6 × 5 políčka",
		kinds(b, { { 6, 5 }, { 1, 5 }, { 5, 5 }, { 6, 1 }, { 3, 3 }, { 7, 5 }, { 6, 6 } }),
		{ "goal:?:true", "run:5:true", "run:25:true", "inside::true", "inside::false", "dim::false", "dim::false" }
	)
	expect("6 × 5 čísla na okraji", { BoardModel.rowLabelOn(b, 6), BoardModel.colLabelOn(b, 5), BoardModel.rowLabelOn(b, 5) }, { true, true, false })
	expect("6 × 5 přepnutí směru", BoardModel.setFlip(b, true), true)
	expect("6 × 5 po přepnutí", kinds(b, { { 6, 1 }, { 6, 4 }, { 1, 5 } }), { "run:6:true", "run:24:true", "inside::true" })
	expect("6 × 5 příklady po přepnutí", BoardModel.equations(b), { { a = 6, b = 5, on = false }, { a = 5, b = 6, on = true } })
	expect("6 × 5 jiné políčko", BoardModel.tap(b, 2, 2), true)
	expect("6 × 5 znovu", BoardModel.tap(b, 6, 5), true)
	expect("6 × 5 druhé klepnutí zruší", BoardModel.tap(b, 6, 5), true)
	expect("6 × 5 zrušeno", { b.row, b.col, #BoardModel.equations(b) }, { nil, nil, 0 })
	expect("6 × 5 po zrušení", kinds(b, { { 6, 5 }, { 9, 9 } }), { "plain::false", "plain::false" })
	expect("mimo mřížku", { BoardModel.tap(b, 0, 5), BoardModel.tap(b, 11, 1), BoardModel.tap(b, 2.5, 1) }, { false, false, false })

	-- 6 × 6: čtvercové číslo jen jednou
	local s = BoardModel.new(10, always)
	BoardModel.tap(s, 6, 6)
	expect("6 × 6 jeden příklad", BoardModel.equations(s), { { a = 6, b = 6, on = true } })
	expect("6 × 6 nejde přepnout", BoardModel.setFlip(s, not s.flip), false)

	-- 1 × 7: na kraji se sčítá po řádku, ať padne cokoli
	local e = BoardModel.new(10, never)
	BoardModel.tap(e, 1, 7)
	expect("1 × 7 směr", e.flip, true)
	expect("1 × 7 příklady", BoardModel.equations(e), { { a = 1, b = 7, on = false }, { a = 7, b = 1, on = true } })
	expect("1 × 7 mezisoučty", kinds(e, { { 1, 1 }, { 1, 6 }, { 1, 7 }, { 2, 7 } }), { "run:1:true", "run:6:true", "goal:?:true", "dim::false" })
	expect("1 × 7 nejde přepnout", BoardModel.setFlip(e, false), false)
	local edge = BoardModel.new(10, always)
	BoardModel.tap(edge, 7, 1)
	expect("7 × 1 směr", edge.flip, false)
end
