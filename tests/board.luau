--!strict
-- Testy míření na mřížce. Spouští je tests/run.luau.
local BoardModel = require("../src/client/BoardModel")
local Targets = require("../src/shared/Targets")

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
	-- Výsledek v příkladu: neodkryté „?“ (nil), po výstřelu 30 známý výsledek (priklad-bez-rozepsaneho-cisla).
	do
		local r = BoardModel.new(10, never)
		BoardModel.tap(r, 6, 5)
		local before = BoardModel.equationResult(r)
		r.fired[30] = true
		expect("6 × 5 výsledek v příkladu", { before, BoardModel.equationResult(r) }, { nil, "30" })
		expect("bez míření žádný výsledek", BoardModel.equationResult(BoardModel.new(10, never)), nil)
	end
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
	-- Obtížnost stolu u míření na 6 × 5 (Config.TABLES: lehký, střední, těžký)
	local function level(showNumbers: boolean, showSum: boolean)
		local m = BoardModel.new(10, never)
		BoardModel.setLevel(m, showNumbers, showSum)
		BoardModel.tap(m, 6, 5)
		return m
	end
	local cellsToCheck = { { 6, 5 }, { 3, 5 }, { 3, 3 }, { 9, 9 } }
	expect(
		"lehký stůl",
		kinds(level(true, true), cellsToCheck),
		{ "goal:30:true", "run:15:true", "inside:9:false", "dim:81:false" }
	)
	expect(
		"střední stůl",
		kinds(level(false, true), cellsToCheck),
		{ "goal:?:true", "run:15:true", "inside::false", "dim::false" }
	)
	expect(
		"těžký stůl",
		kinds(level(false, false), cellsToCheck),
		{ "goal:?:true", "inside::true", "inside::false", "dim::false" }
	)
	local easy = BoardModel.new(10, never)
	BoardModel.setLevel(easy, true, true)
	expect("lehký stůl bez míření", kinds(easy, { { 4, 6 } }), { "plain:24:false" })

	-- Výstřely: 24 zasáhlo [4,6], 30 potopilo loď [6,5]+[5,5]
	local shot = BoardModel.new(10, never)
	BoardModel.setLevel(shot, false, false)
	BoardModel.setShots(shot, {
		{ number = 24, hit = { "4,6" }, sunk = {} },
		{ number = 25, hit = { "5,5" }, sunk = {} },
		{ number = 30, hit = { "6,5" }, sunk = { { "5,5", "6,5" } } },
	})
	local function marks(state, cells: { { number } })
		local out = {}
		for _, c in cells do
			local view = BoardModel.cell(state, c[1], c[2])
			table.insert(out, `{view.mark or "-"}:{view.text or ""}`)
		end
		return out
	end
	expect(
		"zásah, voda a potopená loď",
		marks(shot, { { 4, 6 }, { 6, 4 }, { 3, 8 }, { 5, 5 }, { 6, 5 }, { 5, 6 }, { 1, 1 } }),
		{ "hit:24", "miss:", "miss:", "sunk:25", "sunk:30", "miss:", "-:" }
	)
	-- Během efektu: 24 v čase 1,1 s ukáže jen [3,8], potopení až s posledním dopadem.
	local partial = BoardModel.marks({
		{ number = 25, hit = { "5,5" }, sunk = {} },
		{ number = 24, hit = { "4,6" }, sunk = {}, shown = { ["3,8"] = true } },
	}, 10)
	expect("24 v čase 1,1 s", { partial["3,8"], partial["4,6"], partial["6,4"], partial["5,5"] }, { "miss", nil, nil, "hit" })
	local sinking = BoardModel.marks({
		{ number = 25, hit = { "5,5" }, sunk = {} },
		{ number = 30, hit = { "6,5" }, sunk = { { "5,5", "6,5" } }, shown = { ["3,10"] = true, ["5,6"] = true, ["6,5"] = true } },
	}, 10)
	expect("potopení až po posledním dopadu", { sinking["6,5"], sinking["5,5"], sinking["10,3"] }, { "hit", "hit", nil })
	BoardModel.tap(shot, 4, 6)
	expect("cíl na vystřeleném čísle ukáže výsledek", BoardModel.cell(shot, 4, 6).text, "24")
	BoardModel.tap(shot, 6, 4)
	expect("cíl na vodě ukáže výsledek", BoardModel.cell(shot, 6, 4).text, "24")
	local easyShot = BoardModel.new(10, never)
	BoardModel.setLevel(easyShot, true, true)
	BoardModel.setShots(easyShot, { { number = 24, hit = {}, sunk = {} } })
	expect("voda na lehkém stole bez čísla", { BoardModel.cell(easyShot, 4, 6).text, BoardModel.cell(easyShot, 5, 5).text }, { nil, "25" })
	BoardModel.tap(shot, 7, 7)
	expect("cíl na novém čísle", BoardModel.cell(shot, 7, 7).text, "?")
	local mid = level(false, true)
	BoardModel.setShots(mid, { { number = 20, hit = {}, sunk = {} } })
	expect("na vystřeleném políčku není mezisoučet", { BoardModel.cell(mid, 4, 5).kind, BoardModel.cell(mid, 3, 5).kind }, { "inside", "run" })

	-- Lehký stůl s výstřelem klepnutím: stejná čísla svítí, nic se neztlumí, místo mezisoučtů dvojčata.
	local tap = BoardModel.new(10, never)
	BoardModel.setLevel(tap, true, true, true)
	BoardModel.setTargets(tap, Targets.reach({}), Targets.follow({}))
	BoardModel.tap(tap, 4, 6)
	expect(
		"lehký stůl 24 svítí",
		kinds(tap, { { 4, 6 }, { 3, 8 }, { 6, 4 }, { 8, 3 }, { 1, 6 }, { 3, 3 }, { 9, 9 } }),
		{ "goal:24:true", "twin:24:false", "twin:24:false", "twin:24:false", "inside:6:true", "inside:9:false", "plain:81:false" }
	)
	local function glows(state, cells: { { number } })
		local out = {}
		for _, c in cells do
			local view = BoardModel.cell(state, c[1], c[2])
			table.insert(out, `{view.glow or "-"}:{view.follow}`)
		end
		return out
	end
	expect("lehký stůl dosah", glows(tap, { { 4, 6 }, { 4, 9 }, { 6, 8 }, { 7, 7 } }), { "3:false", "2:false", "1:false", "0:false" })
	BoardModel.tap(tap, 7, 7)
	expect("lehký stůl 49 jen jednou", kinds(tap, { { 7, 7 }, { 4, 6 } }), { "goal:49:true", "inside:24:false" })
	-- Po zásahu [6,4] svítí sousedé, zesvětlení zmizí.
	local hitShots = { { number = 24, hit = { "6,4" }, sunk = {} } }
	BoardModel.setShots(tap, hitShots)
	BoardModel.setTargets(tap, Targets.reach(hitShots), Targets.follow(hitShots))
	expect(
		"lehký stůl po zásahu",
		glows(tap, { { 5, 4 }, { 7, 4 }, { 6, 3 }, { 6, 5 }, { 9, 9 }, { 6, 4 } }),
		{ "-:true", "-:true", "-:true", "-:true", "-:false", "-:false" }
	)
	BoardModel.tap(tap, 4, 6)
	expect("lehký stůl voda před dvojčetem", kinds(tap, { { 4, 6 }, { 3, 8 }, { 6, 4 } }), { "goal:24:true", "plain::false", "plain:24:false" })
	expect("střední stůl beze změny", BoardModel.cell(level(false, true), 3, 5).glow, nil)

	-- Vlastní moře
	local ships = BoardModel.cellSet({ { "5,5", "5,6" } })
	local foe = BoardModel.marks({ { number = 25, hit = { "5,5" }, sunk = {} } }, 10)
	local function own(row: number, col: number)
		local v = BoardModel.ownCell(ships, { ["4,4"] = true, ["5,5"] = true }, foe, row, col)
		return `{v.ship}:{v.blocked}:{v.mark or "-"}:{v.text or ""}`
	end
	expect(
		"vlastní moře",
		{ own(5, 5), own(5, 6), own(4, 4), own(1, 1) },
		{ "true:false:hit:25", "true:false:-:30", "false:true:-:", "false:false:-:" }
	)
end
