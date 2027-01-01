--!strict
-- Testy textů pro děti. Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local MathUtils = require("../src/shared/MathUtils")
local Texts = require("../src/client/Texts")

return function(expect: (string, any, any) -> ())
	expect("6 řad po 5", Texts.sumLabel(6, 5, true), "6 řad po 5")
	expect("2 sloupce po 7", Texts.sumLabel(2, 7, false), "2 sloupce po 7")
	expect("1 řada po 7", Texts.sumLabel(1, 7, true), "1 řada po 7")
	expect("součet", Texts.sumTerms(6, 5), "5 + 5 + 5 + 5 + 5 + 5")
	expect("soused", Texts.neighbour(24, 4), "od souseda 24: 24 + 4")
	expect("soused odečíst", Texts.neighbour(32, -4), "od souseda 32: 32 − 4")
	expect("příklad", Texts.equation(6, 5), "6 × 5 = ?")
	expect("příklad s číslem", Texts.equation(6, 5, "3"), "6 × 5 = 3")
	expect(
		"zásah dvou políček",
		Texts.shot(true, 24, 2, 0),
		"Vystřelil jsi číslo 24. 2 zásahy!"
	)
	expect("potopení", Texts.shot(true, 30, 1, 1), "Vystřelil jsi číslo 30. 1 zásah! Loď je potopená!")
	expect("voda od počítače", Texts.shot(false, 49, 0, 0), "Počítač vystřelil číslo 49. Jen voda.")
	expect("opakované číslo", Texts.error("repeated", 24), "24 už jsi zkusil, vyber jiné číslo.")
	expect("mimo tabulku řeší MathUtils", Texts.error("not_in_table", 13), nil)
	expect("neznámý kód", Texts.error("wrong_phase"), nil)
	expect("otázka při odchodu", Texts.LEAVE_CONFIRM, "Opravdu odejít? Partie skončí.")
	expect("odejít", Texts.LEAVE_YES, "Odejít")
	expect("zůstat", Texts.LEAVE_NO, "Zůstat")
	expect("počítač 40 bez super-bomby", Texts.shot(false, 40, 0, 0), "Počítač vystřelil číslo 40. Jen voda.")
	expect("součet s výsledkem", Texts.sumResult(4, 6), "6 + 6 + 6 + 6 = 24")
	expect("proč 24", Texts.why(24), "Proč je tu 24?")
	expect("dosah 24", Texts.reach(4), "zasáhne 4 pole")
	expect("dosah 49", Texts.reach(1), "zasáhne 1 pole")
	expect("použité číslo na tlačítku", Texts.USED, "už jsi zkusil")
	expect("vystřelit 24", Texts.fireNumber(24), "Vystřelit 24")
	expect("začátek na lehkém stole", Texts.YOU_START_TAP, "Začínáš!")
	expect("první část zprávy", Texts.shotStart(true, 24), "Vystřelil jsi číslo 24.")
	expect("první část zprávy soupeře", Texts.shotStart(false, 12, "player"), "Soupeř vystřelil číslo 12.")
	expect("let střely", Texts.SHOT_FLYING, "Střela letí…")
	expect("let střely počítače", Texts.FOE_FLYING, "Letí střela počítače…")

	-- Soupeř je druhý hráč
	expect("začíná soupeř", Texts.foeStarts("player"), "Začíná soupeř.")
	expect("začíná počítač", Texts.foeStarts("computer"), "Začíná počítač.")
	expect("soupeř míří", Texts.foeTurn("player"), "Soupeř míří…")
	expect("let střely soupeře", Texts.foeFlying("player"), "Letí střela soupeře…")
	expect(
		"výstřel soupeře",
		Texts.shot(false, 12, 0, 0, "player") .. " " .. Texts.NOW_YOU,
		"Soupeř vystřelil číslo 12. Jen voda. Jsi na tahu!"
	)
	expect("prohra se soupeřem", Texts.lost("player"), "Tentokrát vyhrál soupeř.")
	expect("prohra s počítačem", Texts.lost("computer"), "Tentokrát vyhrál počítač.")
	expect("výstřelů se soupeřem", Texts.shotCount(9, 10, "player"), "Výstřelů: ty 9, soupeř 10.")
	expect("výstřelů s počítačem", Texts.shotCount(9, 10), "Výstřelů: ty 9, počítač 10.")
	expect("soupeř hraje", Texts.error("not_your_turn", nil, "player"), "Chvilku počkej, teď hraje soupeř.")
	expect("odešel", Texts.FOE_LEFT, "Soupeř odešel. Dohraje za něj počítač.")
	expect("za soupeře počítač", Texts.FOE_REPLACED, "Za soupeře teď hraje počítač.")
	expect("propadnutí", Texts.FORFEIT_YOU, "Tah přešel na soupeře.")
	expect("za tebe počítač", Texts.REPLACED, "Za tebe teď dohraje počítač.")
	expect("čekání na odvetu", Texts.WAIT_AGAIN, "Čekáme na soupeře.")
	expect("cizí partie", Texts.BUSY, "Tady se zrovna hraje. Počkej na konec partie.")
	expect("upozornění", Texts.TURN_WARNING, "Jsi na tahu. Vyber políčko a vystřel.")
	expect("hrát spolu", Texts.TOGETHER, "Hrát spolu")

	-- Odměny a album
	expect("mince", { Texts.coins(1), Texts.coins(3), Texts.coins(0), Texts.coins(5), Texts.coins(350) }, {
		"1 mince",
		"3 mince",
		"0 mincí",
		"5 mincí",
		"350 mincí",
	})
	expect(
		"souhrn výhry",
		Texts.rewards({ coins = 120, cards = { { number = 49, rarity = "legendarni" } }, finds = { "ctverec" } }),
		"+120 mincí · Nová karta: 49, legendární (jen 1 místo) · Objev: Čtverec"
	)
	expect("souhrn jen mince", Texts.rewards({ coins = 60, cards = {}, finds = {} }), "+60 mincí")
	expect("souhrn nic", Texts.rewards({ coins = 0, cards = {}, finds = {} }), "")
	expect("souhrn denní úkol", Texts.rewards({ coins = 0, cards = {}, finds = {}, daily = 100 }), "+100 mincí · Denní úkol splněn")
	local seven = {}
	for _, n in { 18, 27, 36, 12, 16, 4, 5 } do
		table.insert(seven, { number = n, rarity = "bezna" })
	end
	expect(
		"souhrn s mnoha kartami",
		Texts.rewards({ coins = 120, cards = seven, finds = { "zrcadlo", "soused", "ctverec", "trojice", "prouzek" }, daily = 100 }),
		"+220 mincí · 7 nových karet · Objevy: Zrcadlo, Soused, Čtverec, Trojice, Proužek · Denní úkol splněn"
	)
	expect(
		"dvě karty",
		Texts.rewards({ coins = 20, cards = { { number = 4, rarity = "neobvykla" }, { number = 5, rarity = "epicka" } }, finds = {} }),
		"+20 mincí · 2 nové karty"
	)
	expect("denní úkol v albu", Texts.daily(5, 2, 3, false), "Dnes: vystřel 3 různá čísla z násobilky 5. Máš 2 ze 3.")
	expect("denní úkol splněn", Texts.daily(5, 3, 3, true), "Dnešní úkol je splněný.")
	expect("popis zrcadla", Texts.FIND_DESCRIPTIONS.zrcadlo, "3 × 8 je stejně jako 8 × 3.")
	-- Štítky dnů a výher v albu (scénáře stitky_alba)
	do
		local sc = serde.decode("json", fs.readFile("tests/scenare.json")).stitky_alba
		for lang, want in sc.popisky do
			local pack = Texts.packs[lang]
			expect(`štítky {lang}: popisky`, { pack.STAT_DAYS, pack.STAT_WINS }, { want.dny, want.vyhry })
			for _, c in sc.cisla[lang] do
				expect(`štítky {lang}: číslo {c[1]}`, pack.formatNumber(c[1]), c[2])
			end
		end
		expect("štítky: staré věty pryč", { (Texts :: any).days, (Texts :: any).wins }, { nil, nil })
		expect("album bez vysvětlivky vzácností", {
			(Texts :: any).rarityReason,
			string.find(fs.readFile("src/client/AlbumView.luau"), "legend", 1, true),
		}, { nil, nil })
		local album = fs.readFile("src/client/AlbumView.luau")
		expect("štítky: album je používá", {
			string.find(album, 'StatBadge.new(stats, "days"', 1, true) ~= nil,
			string.find(album, 'StatBadge.new(stats, "wins"', 1, true) ~= nil,
			string.find(album, "Texts.formatNumber(s.wins)", 1, true) ~= nil,
		}, { true, true, true })
		local badge = fs.readFile("src/client/StatBadge.luau")
		expect("štítky: modrý dny, zlatý výhry", string.find(badge, 'days = "helper", wins = "coin"', 1, true) ~= nil, true)
	end
	expect("přepnout na 3D stůl", Texts.VIEW_3D, "3D stůl")
	expect("přepnout na mřížku", Texts.VIEW_GRID, "Mřížka")
	expect("nastavení", Texts.SETTINGS, "Nastavení")
	expect("volba efekty", { Texts.SETTINGS_EFFECTS, Texts.EFFECTS_ALL, Texts.EFFECTS_FEWER }, { "Efekty", "vše", "méně" })
	expect("volba zobrazení", Texts.SETTINGS_VIEW, "Zobrazení")
	expect("bez přepínače zvuku", { (Texts :: any).SOUND_ON, (Texts :: any).SOUND_OFF }, { nil, nil })

	-- Zpráva po výstřelu (scénáře zprava)
	local data = serde.decode("json", fs.readFile("tests/scenare.json"))

	-- Album: úvod, detail karty, souhrn (scénáře album)
	for _, c in data.album.uvod do
		expect(`album: {c.text}`, Texts.albumIntro(c.mam, c.celkem), c.text)
	end
	local function examples(n: number): ({ string }, { string })
		local cells = MathUtils.cellsFor(n)
		local list, keys = {}, {}
		for _, key in cells do
			local a, b = MathUtils.pair(key)
			table.insert(list, Texts.cardExample(a, b))
			table.insert(keys, key)
		end
		return list, keys
	end
	for _, c in data.album.detail do
		local cells = MathUtils.cellsFor(c.cislo)
		expect(`detail {c.cislo}: věta`, Texts.cardWhy(c.cislo, #cells, MathUtils.rarity(c.cislo)), c.text)
		local list, keys = examples(c.cislo)
		expect(`detail {c.cislo}: příklady a políčka`, { list, keys }, { c.priklady, c.policka })
	end
	for _, c in data.album.zamcena do
		expect(`nezískaná {c.cislo}`, Texts.cardLocked(c.cislo), c.text)
	end
	for _, c in data.album.souhrn do
		local r = { coins = c.mince, cards = { { number = c.cislo, rarity = c.vzacnost } }, finds = c.objevy }
		expect(`souhrn: {c.text}`, Texts.rewards(r), c.text)
	end
	-- Pro všech 42 čísel sedí věta s pravidlem vzácnosti a nemá „=“.
	local mismatch = {}
	for _, n in MathUtils.tableNumbers() do
		local count = #MathUtils.cellsFor(n)
		local rarity = MathUtils.rarity(n)
		local why = Texts.cardWhy(n, count, rarity)
		if Texts.RARITY_PLACES[rarity] ~= count or string.find(why, "=", 1, true) or not string.find(why, Texts.RARITY[rarity], 1, true) then
			table.insert(mismatch, n)
		end
		local list = examples(n)
		for _, e in list do
			if string.find(e, "=", 1, true) then
				table.insert(mismatch, n)
			end
		end
	end
	expect("detail sedí pro všechna čísla", mismatch, {})
	for _, c in data.zprava.vystrely do
		local foe = if c.kdo == "souper" then "player" else "computer"
		local text = Texts.shot(c.kdo == "ty", c.cislo, c.zasahy, c.potopeno, foe)
		if c.naTahu then
			text ..= " " .. Texts.NOW_YOU
		end
		expect(`zpráva: {c.text}`, text, c.text)
	end

	-- Nikde dvě rovnítka: všechny texty v Texts a zprávy pro všech 42 čísel.
	local function twoEquals(text: string): boolean
		local _, count = string.gsub(text, "=", "")
		return count >= 2
	end
	local found: { string } = {}
	local function scan(value: any, path: string)
		if type(value) == "string" then
			if twoEquals(value) then
				table.insert(found, path)
			end
		elseif type(value) == "table" then
			for key, inner in value do
				scan(inner, `{path}.{key}`)
			end
		end
	end
	scan(Texts, "Texts")
	for _, n in MathUtils.tableNumbers() do
		for _, byYou in { true, false } do
			for _, foe in { "computer", "player" } do
				for _, hs in { { 0, 0 }, { 1, 0 }, { 2, 1 } } do
					local text = Texts.shot(byYou, n, hs[1], hs[2], foe)
					if twoEquals(text) then
						table.insert(found, text)
					end
				end
			end
		end
	end
	expect("žádný text se dvěma rovnítky", found, {})

	-- Slova o směru lodě hráč nevidí, tlačítko Otočit ukazuje obrázek (zadání otoceni-lode).
	local direction: { string } = {}
	local function scanDirection(value: any, path: string)
		if type(value) == "string" then
			local lower = string.lower(value)
			if string.find(lower, "vodorovn") or string.find(lower, "svisl") then
				table.insert(direction, path)
			end
		elseif type(value) == "table" then
			for key, inner in value do
				scanDirection(inner, `{path}.{key}`)
			end
		end
	end
	scanDirection(Texts, "Texts")
	expect("žádný text o vodorovném nebo svislém směru", direction, {})
	expect("název tlačítka Otočit", Texts.ROTATE, "Otočit")
end
