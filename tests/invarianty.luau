--!strict
-- Invarianty z docs/invarianty.md. Název kontroly začíná číslem invariantu (M2, F2, U1 …).
-- Očekávané hodnoty se počítají tady, z vlastní tabulky a × b, ne voláním ověřovaného kódu.
-- Test invariantu se neupravuje, aby prošel (CLAUDE.md).
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local BoardModel = require("../src/client/BoardModel")
local GameLogic = require("../src/shared/GameLogic")
local Hints = require("../src/shared/Hints")
local MathUtils = require("../src/shared/MathUtils")
local MatchView = require("../src/shared/MatchView")
local Texts = require("../src/client/Texts")
local World = require("./sim/World")

type Expect = (string, any, any) -> ()

local SIZE = 10

-- ---------- Vlastní tabulka ----------

local function key(a: number, b: number): string
	return `{a},{b}`
end

-- value[a][b] = a × b a políčka každého čísla, spočítané dvojitým cyklem.
local value: { { number } } = {}
local cellsOf: { [number]: { string } } = {}
for a = 1, SIZE do
	value[a] = {}
	for b = 1, SIZE do
		local n = a * b
		value[a][b] = n
		cellsOf[n] = cellsOf[n] or {}
		table.insert(cellsOf[n], key(a, b))
	end
end

local function sorted(list: { string }): { string }
	local out = table.clone(list)
	table.sort(out)
	return out
end

local function set(list: { string }): { [string]: boolean }
	local out = {}
	for _, v in list do
		out[v] = true
	end
	return out
end

-- Opakovatelná náhoda se semínkem (jako tests/sim/World).
local function lcg(seed: number): (number, number) -> number
	local state = seed
	return function(a: number, b: number): number
		state = (state * 1103515245 + 12345) % 2147483648
		return a + state % (b - a + 1)
	end
end

-- Všechna políčka lodi délky k na každém místě v obou směrech.
local function positions(k: number): { { string } }
	local out = {}
	for a = 1, SIZE do
		for b = 1, SIZE - k + 1 do
			local across, down = {}, {}
			for i = 0, k - 1 do
				table.insert(across, key(a, b + i))
				table.insert(down, key(b + i, a))
			end
			table.insert(out, across)
			table.insert(out, down)
		end
	end
	return out
end

-- Všechny řetězce v tabulce (rekurzivně), kromě vynechaných klíčů na nejvyšší úrovni.
local function strings(t: any, skip: { [string]: boolean }?, out: { string }?): { string }
	local list = out or {}
	if type(t) == "string" then
		table.insert(list, t)
	elseif type(t) == "table" then
		for k, v in t do
			if not (skip and type(k) == "string" and skip[k]) then
				strings(v, nil, list)
			end
		end
	end
	return list
end

return function(expect: Expect)
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).invarianty

	-- ---------- M1: hodnota políčka ----------
	do
		local wrong = {}
		for a = 1, SIZE do
			for b = 1, SIZE do
				-- Políčko [a,b] patří právě k číslu a × b.
				local n = a * b
				if not table.find(MathUtils.cellsFor(n), key(a, b)) then
					table.insert(wrong, key(a, b))
				end
				local marks = BoardModel.marks({ { number = n, hit = {}, sunk = {} } } :: any, SIZE)
				if marks[key(a, b)] == nil then
					table.insert(wrong, `mark {key(a, b)}`)
				end
			end
		end
		expect("M1: každé políčko [a,b] má hodnotu a × b", wrong, {})
		expect("M1: mimo tabulku nic", { MathUtils.onGrid(0, 5), MathUtils.onGrid(11, 1), MathUtils.onGrid(10, 10) }, { false, false, true })
	end

	-- ---------- M2 a M3: výstřel odkryje právě políčka s hodnotou n, se zrcadlem ----------
	do
		local wrongCells, wrongMarks, wrongHits, mirror = {}, {}, {}, {}
		-- Loď na každém políčku: soupeř má „lodě“ délky 1 všude, ať jde vidět každý zásah.
		local everywhere = {}
		for a = 1, SIZE do
			for b = 1, SIZE do
				table.insert(everywhere, { key(a, b) })
			end
		end
		for n = 1, SIZE * SIZE do
			local want = sorted(cellsOf[n] or {})
			if serde.encode("json", sorted(MathUtils.cellsFor(n))) ~= serde.encode("json", want) then
				table.insert(wrongCells, n)
			end
			local marks = BoardModel.marks({ { number = n, hit = {}, sunk = {} } } :: any, SIZE)
			local marked = {}
			for cell in marks do
				table.insert(marked, cell)
			end
			if serde.encode("json", sorted(marked)) ~= serde.encode("json", want) then
				table.insert(wrongMarks, n)
			end
			if #want > 0 then
				local state = GameLogic.new(1)
				state.players[2].ships = everywhere
				state.players[1].ready, state.players[2].ready = true, true
				GameLogic.start(state, 1)
				local shot = GameLogic.fire(state, 1, n)
				if not shot or serde.encode("json", sorted(shot.hit)) ~= serde.encode("json", want) then
					table.insert(wrongHits, n)
				end
				-- Zrcadlo: [a,b] odkryté právě tehdy, když [b,a].
				local open = set(marked)
				for cell in open do
					local a, b = MathUtils.pair(cell)
					if not open[key(b, a)] then
						table.insert(mirror, `{n}: {cell}`)
					end
				end
			end
		end
		expect("M2: MathUtils.cellsFor vrátí právě políčka s hodnotou n", wrongCells, {})
		expect("M2: deska odkryje právě políčka s hodnotou n", wrongMarks, {})
		expect("M2: GameLogic.fire zasáhne právě políčka s hodnotou n", wrongHits, {})
		expect("M2: 24", sorted(MathUtils.cellsFor(24)), { "3,8", "4,6", "6,4", "8,3" })
		expect("M3: zrcadlo [a,b] a [b,a]", mirror, {})
	end

	-- ---------- M4: počty ----------
	do
		local numbers, total, maxCount, odd, outOfRange = 0, 0, 0, {}, {}
		for n = 1, SIZE * SIZE do
			local count = #(cellsOf[n] or {})
			if count > 0 then
				numbers += 1
				total += count
				maxCount = math.max(maxCount, count)
				if count < 1 or count > 4 then
					table.insert(outOfRange, n)
				end
				if count % 2 == 1 then
					table.insert(odd, n)
				end
			end
		end
		local squares = {}
		for a = 1, SIZE do
			table.insert(squares, a * a)
		end
		expect("M4: počet čísel", { numbers, #MathUtils.tableNumbers() }, { data.cisel, data.cisel })
		expect("M4: políček dohromady", total, data.policek)
		expect("M4: 1 až 4 políčka", { outOfRange, maxCount }, { {}, data.nejvic })
		expect("M4: lichý počet právě druhé mocniny", { odd, squares }, { data.mocniny, data.mocniny })
	end

	-- ---------- M5: sousedé a nápověda souseda ----------
	do
		local wrong = {}
		for a = 1, SIZE do
			for b = 1, SIZE do
				local n = value[a][b]
				if b < SIZE and value[a][b + 1] - n ~= a then
					table.insert(wrong, `řádek {key(a, b)}`)
				end
				if a < SIZE and value[a + 1][b] - n ~= b then
					table.insert(wrong, `sloupec {key(a, b)}`)
				end
				-- Nápověda od každého souseda zvlášť: číslo souseda a krok musí dát a × b.
				for _, d in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } } do
					local r, c = a + d[1], b + d[2]
					if r >= 1 and r <= SIZE and c >= 1 and c <= SIZE then
						local near = Hints.neighbour(a, b, { key(r, c) })
						if not near or near.n ~= value[r][c] or near.n + near.d ~= n then
							table.insert(wrong, `nápověda {key(a, b)} od {key(r, c)}`)
						else
							for _, lang in { "cs", "en" } do
								local text = Texts.packs[lang].neighbour(near.n, near.d)
								local x, op, y = string.match(text, "(%d+) ([%+−]+) (%d+)")
								local result = if op == "+" then tonumber(x) + tonumber(y) else tonumber(x) - tonumber(y)
								if result ~= n then
									table.insert(wrong, `{lang} {text} u {key(a, b)}`)
								end
							end
						end
					end
				end
			end
		end
		expect("M5: sousedé a nápověda souseda", wrong, {})
	end

	-- ---------- M6: jeden výstřel zasáhne loď nejvýš jednou ----------
	do
		for _, k in { 2, 3 } do
			local list = positions(k)
			local twice = {}
			for _, ship in list do
				for n = 1, SIZE * SIZE do
					local hits = 0
					for _, cell in ship do
						local a, b = MathUtils.pair(cell)
						if a * b == n then
							hits += 1
						end
					end
					if hits > 1 then
						table.insert(twice, `{n}: {table.concat(ship, " ")}`)
					end
				end
			end
			expect(`M6: lodě délky {k}`, { #list, twice }, { data.polohy[tostring(k)], {} })
		end
		-- Totéž přes GameLogic: loď délky 3 potřebuje aspoň 3 výstřely.
		local state = GameLogic.new(1)
		state.players[2].ships = { { "2,3", "2,4", "2,5" } }
		GameLogic.start(state, 1)
		local shot = GameLogic.fire(state, 1, 8)
		expect("M6: výstřel 8 na loď [2,3] až [2,5]", shot and shot.hit, { "2,4" })
	end

	-- ---------- M8: vzácnost jen podle počtu výskytů ----------
	do
		local wrong = {}
		for n = 1, SIZE * SIZE do
			local count = #(cellsOf[n] or {})
			if count > 0 and MathUtils.rarity(n) ~= data.vzacnost[tostring(count)] then
				table.insert(wrong, n)
			end
		end
		expect("M8: vzácnost podle počtu políček", wrong, {})
	end

	-- ---------- M7 a F2: náhodné flotily a soukromí ----------
	do
		local fewNumbers, leaks, invalid = {}, {}, {}
		-- Pohled strany side nesmí obsahovat nezasažené políčko lodi soupeře.
		-- Vlastní lodě (ships) a výstřely soupeře na vlastní moře (foeShots) jsou na druhé desce, vynechají se.
		local function check(state: any, side: number, label: string)
			local view = MatchView.build(state, side, { remaining = 30, vsPlayer = true })
			local hit: { [string]: boolean } = {}
			for _, shot in state.players[side].shots do
				for _, cell in shot.hit do
					hit[cell] = true
				end
			end
			local hidden: { [string]: boolean } = {}
			for _, ship in state.players[3 - side].ships do
				for _, cell in ship do
					if not hit[cell] then
						hidden[cell] = true
					end
				end
			end
			for _, s in strings(view, { ships = true, foeShots = true }) do
				if hidden[s] then
					table.insert(leaks, `{label} strana {side}: {s}`)
				end
			end
		end
		for seed = 1, data.seminka do
			local rng = lcg(seed)
			local state = GameLogic.new(1 + seed % 3)
			for side = 1, 2 do
				state.players[side].ships = GameLogic.fillShips({}, rng)
				if not GameLogic.validFleet(state.players[side].ships) then
					table.insert(invalid, seed)
				end
				local distinct: { [number]: boolean } = {}
				local count = 0
				for _, ship in state.players[side].ships do
					for _, cell in ship do
						local a, b = MathUtils.pair(cell)
						if not distinct[a * b] then
							distinct[a * b] = true
							count += 1
						end
					end
				end
				if count < 3 or count > 7 then
					table.insert(fewNumbers, `{seed}/{side}: {count}`)
				end
			end
			check(state, 1, `semínko {seed} rozmísťování`)
			check(state, 2, `semínko {seed} rozmísťování`)
			state.players[1].ready, state.players[2].ready = true, true
			GameLogic.start(state, 1 + seed % 2)
			local numbers = MathUtils.tableNumbers()
			local order = {}
			for i, n in numbers do
				order[i] = n
			end
			for i = #order, 2, -1 do
				local j = rng(1, i)
				order[i], order[j] = order[j], order[i]
			end
			local index = { 1, 1 }
			while state.phase == "battle" do
				local side = state.turn
				GameLogic.fire(state, side, order[index[side]])
				index[side] += 1
				if state.phase == "battle" and index[side] % 5 == 0 then
					check(state, 1, `semínko {seed} souboj`)
					check(state, 2, `semínko {seed} souboj`)
				end
			end
			local final = MatchView.build(state, 1, {})
			if serde.encode("json", final.foeShips) ~= serde.encode("json", state.players[2].ships) then
				table.insert(leaks, `semínko {seed}: po konci chybí lodě soupeře`)
			end
		end
		expect("M7: platná flotila", invalid, {})
		expect("M7: 3 až 7 různých čísel", fewNumbers, {})
		expect("F2: pohled bez nezasažených lodí soupeře", leaks, {})

		-- Před startem a cedulka: lodě prvního nejsou v pohledu druhého ani ve stavu cedulky.
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		world:sit(a, 1)
		a:act("place", { row = 1, col = 1, vertical = false })
		a:act("place", { row = 5, col = 5, vertical = false })
		local secret = set(strings(a.payload.ships))
		local found = {}
		for _, s in strings(world.statuses[world.tableId]) do
			if string.match(s, "^%d+,%d+$") then
				table.insert(found, `cedulka: {s}`)
			end
		end
		world:sit(b, 2)
		for _, s in strings(b.payload, { ships = true, foeShots = true }) do
			if secret[s] then
				table.insert(found, `pohled Seat2: {s}`)
			end
		end
		expect("F2: lodě před startem a cedulka", found, {})
		expect("F2: počítač čte jen své výstřely", string.find(fs.readFile("src/shared/GameLogic.luau"), "botOptions%(state: State, player: number%)[^\n]*\n%s*local me = state.players%[player%]") ~= nil, true)
	end

	-- ---------- F1, F3, U2, U4: co jde ověřit ze zdrojů a pravidel ----------
	do
		local state = GameLogic.new(2)
		expect("F1: obě strany začínají stejně", serde.encode("json", state.players[1]) == serde.encode("json", state.players[2]), true)
		local rulesSource = fs.readFile("src/shared/GameLogic.luau") .. fs.readFile("src/shared/MatchView.luau")
		local cosmetic = {}
		for _, name in { "SeaTheme", "ColorShop", "ProfileCore", "Rewards", "Progress", "coins", "color" } do
			-- MatchView smí poslat odměny po konci (Progress.Gain), pravidla je nečtou.
			if string.find(fs.readFile("src/shared/GameLogic.luau"), name, 1, true) then
				table.insert(cosmetic, `GameLogic: {name}`)
			end
		end
		expect("F1: pravidla nečtou barvy, mince ani postup", { cosmetic, rulesSource ~= "" }, { {}, true })

		-- F3 a U4: od klienta se čtou jen tato pole úkonů, výstřel jen číslo.
		local source = fs.readFile("src/shared/TableMatch.luau")
		local fields = {}
		for field in string.gmatch(source, 'rawget%(data, "([%w_]+)"%)') do
			fields[field] = true
		end
		local list = {}
		for field in fields do
			table.insert(list, field)
		end
		table.sort(list)
		expect("F3: od klienta jen úkon a tato pole", list, { "col", "from", "number", "row", "to", "vertical" })
		local fireBody = string.match(source, "\n\t\tfire = function%(player: any, data: any%)(.-)\n\t\tend,")
		local fireFields = {}
		for field in string.gmatch(fireBody or "", 'rawget%(data, "([%w_]+)"%)') do
			table.insert(fireFields, field)
		end
		expect("U4: výstřel posílá jen číslo", fireFields, { "number" })

		-- U2: chybné číslo tah nestojí.
		local battle = GameLogic.new(2)
		battle.players[2].ships = { { "1,1", "1,2", "1,3" } }
		GameLogic.start(battle, 1)
		local before = serde.encode("json", battle)
		local codes = {}
		for _, bad in { 0, 101, 77, "x", 2.5 } do
			local shot, code = GameLogic.fire(battle, 1, bad)
			table.insert(codes, if shot then "výstřel" else code)
		end
		expect("U2: chybné číslo nestojí tah", { serde.encode("json", battle) == before, codes }, {
			true,
			{ "bad_number", "bad_number", "not_in_table", "bad_number", "bad_number" },
		})
		local main = fs.readFile("src/client/Main.client.luau")
		expect(
			"U2: chybný výsledek k zamířenému políčku se neposílá",
			string.find(main, "if row and col and n ~= row %* col then.-return\n%s*end\n%s*send%(\"fire\"") ~= nil,
			true
		)
	end

	-- ---------- U1 a U3: texty ----------
	do
		-- Všechny texty: řetězce balíčků a příklady, které balíčky skládají.
		local function composed(L: any): { string }
			local out = strings(L)
			for a = 1, SIZE do
				for b = 1, SIZE do
					-- Hotové příklady: bez výsledku a s výsledkem a × b. Co klient dosadí, ověřuje „U1: příklad u zamířeného políčka“.
					table.insert(out, L.equation(a, b, nil))
					table.insert(out, L.equation(a, b, tostring(a * b)))
					table.insert(out, L.cardExample(a, b))
					table.insert(out, L.sumResult(a, b))
					table.insert(out, L.sumLabel(a, b, true))
					table.insert(out, L.sumTerms(a, b))
				end
			end
			for n = 1, SIZE * SIZE do
				local count = #(cellsOf[n] or {})
				if count > 0 then
					table.insert(out, L.cardWhy(n, count, MathUtils.rarity(n)))
					table.insert(out, L.cardLocked(n))
					table.insert(out, L.why(n))
					table.insert(out, L.fireNumber(n))
					table.insert(out, L.reach(count))
					for _, byYou in { true, false } do
						for hits = 0, 2 do
							table.insert(out, L.shot(byYou, n, hits, math.min(hits, 1), "computer"))
							table.insert(out, L.shot(byYou, n, hits, 0, "player"))
						end
						table.insert(out, L.shotStart(byYou, n, "computer"))
					end
				else
					table.insert(out, L.whyMissing(MathUtils.missingReason(n)))
				end
				local e = L.error("not_in_table", n, "computer")
				if e then
					table.insert(out, e)
				end
			end
			for _, code in { "bad_number", "repeated", "not_your_turn", "wrong_phase", "overlap", "touch", "outside", "blocked", "not_ready" } do
				local e = L.error(code, 24, "computer")
				if e then
					table.insert(out, e)
				end
			end
			return out
		end

		-- Pravdivost zápisů v textu: nejvýš jedno „=“, „x × y = z“ a „x + … = z“ musí sedět.
		local function falseParts(text: string): { string }
			local bad = {}
			local _, equals = string.gsub(text, "=", "")
			if equals > 1 then
				table.insert(bad, "dvě rovnítka")
			end
			for x, y, z in string.gmatch(text, "(%d+) × (%d+) = (%d+)") do
				if tonumber(x) * tonumber(y) ~= tonumber(z) then
					table.insert(bad, `{x} × {y} = {z}`)
				end
			end
			for terms, z in string.gmatch(text, "([%d %+]+) = (%d+)") do
				if string.find(terms, "+", 1, true) then
					local sum = 0
					for t in string.gmatch(terms, "%d+") do
						sum += tonumber(t) :: number
					end
					if sum ~= tonumber(z) then
						table.insert(bad, `{terms}= {z}`)
					end
				end
			end
			return bad
		end

		-- Anglická slova jako celá slova, česká jako začátek slova (skloňování).
		local function found(lower: string, word: string): boolean
			local pattern = if string.match(word, "^%a+$") then "%f[%a]" .. word .. "%f[%A]" else word
			return string.find(lower, pattern) ~= nil
		end

		local untrue, judging, unclear = {}, {}, {}
		for _, lang in { "cs", "en" } do
			for _, text in composed(Texts.packs[lang]) do
				for _, part in falseParts(text) do
					table.insert(untrue, `{lang}: „{text}“ ({part})`)
				end
				local lower = string.lower(text)
				for _, word in data.zakazana do
					if found(lower, word) then
						table.insert(judging, `{lang}: „{text}“ ({word})`)
					end
				end
				-- Druhá třída: čísla, ne písmena (a × b), a žádná odborná slova (popisy-objevu).
				for _, word in data.odborna do
					if found(lower, word) then
						table.insert(unclear, `{lang}: „{text}“ ({word})`)
					end
				end
				if string.find(text, "%f[%a]%a × %a%f[%A]") then
					table.insert(unclear, `{lang}: „{text}“ (písmena místo čísel)`)
				end
			end
		end
		expect("Texty pro druhou třídu bez písmen místo čísel a odborných slov", unclear, {})
		expect("U1: žádný nepravdivý příklad ani dvě rovnítka", untrue, {})

		-- Příklad u zamířeného políčka: všech 100 políček na každé obtížnosti, neodkryté i odkryté.
		-- Klient do příkladu dosadí jen BoardModel.equationResult, napsané číslo nikdy (priklad-bez-rozepsaneho-cisla).
		local aimed = {}
		for _, level in { { false, false, false }, { false, true, false }, { true, true, true } } do
			for _, fired in { false, true } do
				for a = 1, SIZE do
					for b = 1, SIZE do
						local state = BoardModel.new(SIZE)
						BoardModel.setLevel(state, level[1], level[2], level[3])
						state.row, state.col = a, b
						if fired then
							state.fired[a * b] = true
						end
						local result = BoardModel.equationResult(state)
						if result ~= nil and result ~= tostring(a * b) then
							table.insert(aimed, `{key(a, b)}: {result}`)
						end
						for _, lang in { "cs", "en" } do
							for _, part in falseParts(Texts.packs[lang].equation(a, b, result)) do
								table.insert(aimed, `{lang} {key(a, b)}: {part}`)
							end
						end
					end
				end
			end
		end
		local main = fs.readFile("src/client/Main.client.luau")
		local feedsTyped = string.find(main, "local result = BoardModel.equationResult%(aim%)\n") ~= nil
			and string.find(main, "flat:render%(aim, result%)") ~= nil
		expect("U1: příklad u zamířeného políčka", { aimed, feedsTyped }, { {}, true })
		expect("U3: texty nehodnotí dítě", judging, {})
	end
end
