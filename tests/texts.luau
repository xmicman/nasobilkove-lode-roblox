--!strict
-- Testy textů pro děti. Spouští je tests/run.luau.
local Texts = require("../src/client/Texts")

return function(expect: (string, any, any) -> ())
	expect("6 řad po 5", Texts.sumLabel(6, 5, true), "6 řad po 5")
	expect("2 sloupce po 7", Texts.sumLabel(2, 7, false), "2 sloupce po 7")
	expect("1 řada po 7", Texts.sumLabel(1, 7, true), "1 řada po 7")
	expect("součet", Texts.sumTerms(6, 5), "5 + 5 + 5 + 5 + 5 + 5")
	expect("soused", Texts.neighbour(24, 4), "od souseda 24: 24 + 4")
	expect("soused odečíst", Texts.neighbour(32, -4), "od souseda 32: 32 − 4")
	expect("rozklady 24", Texts.factors(24, 10), "3 × 8 = 4 × 6")
	expect("rozklady 49", Texts.factors(49, 10), "7 × 7")
	expect("příklad", Texts.equation(6, 5), "6 × 5 = ?")
	expect("příklad s číslem", Texts.equation(6, 5, "3"), "6 × 5 = 3")
	expect(
		"zásah dvou políček",
		Texts.shot(true, 24, 10, 2, 0, true),
		"Vystřelil jsi 24 = 3 × 8 = 4 × 6. 2 zásahy!"
	)
	expect("potopení", Texts.shot(true, 30, 10, 1, 1, false), "Vystřelil jsi 30 = 3 × 10 = 5 × 6. 1 zásah! Loď je potopená!")
	expect("voda od počítače", Texts.shot(false, 49, 10, 0, 0, false), "Počítač vystřelil 49 = 7 × 7. Jen voda.")
	expect("opakované číslo", Texts.error("repeated", 24), "24 už jsi zkusil, vyber jiné číslo.")
	expect("mimo tabulku řeší MathUtils", Texts.error("not_in_table", 13), nil)
	expect("neznámý kód", Texts.error("wrong_phase"), nil)
	expect("otázka při odchodu", Texts.LEAVE_CONFIRM, "Opravdu odejít? Partie skončí.")
	expect("odejít", Texts.LEAVE_YES, "Odejít")
	expect("zůstat", Texts.LEAVE_NO, "Zůstat")
	expect("počítač 40 bez super-bomby", Texts.shot(false, 40, 10, 0, 0, true), "Počítač vystřelil 40 = 4 × 10 = 5 × 8. Jen voda.")
	expect("součet s výsledkem", Texts.sumResult(4, 6), "6 + 6 + 6 + 6 = 24")
	expect("proč 24", Texts.why(24), "Proč je tu 24?")
	expect("dosah 24", Texts.reach(4), "zasáhne 4 pole")
	expect("dosah 49", Texts.reach(1), "zasáhne 1 pole")
	expect("použité číslo na tlačítku", Texts.USED, "už jsi zkusil")
	expect("vystřelit 24", Texts.fireNumber(24), "Vystřelit 24")
	expect("začátek na lehkém stole", Texts.YOU_START_TAP, "Začínáš!")
	expect("let střely", Texts.SHOT_FLYING, "Střela letí…")
	expect("let střely počítače", Texts.FOE_FLYING, "Letí střela počítače…")

	-- Soupeř je druhý hráč
	expect("začíná soupeř", Texts.foeStarts("player"), "Začíná soupeř.")
	expect("začíná počítač", Texts.foeStarts("computer"), "Začíná počítač.")
	expect("soupeř míří", Texts.foeTurn("player"), "Soupeř míří…")
	expect("let střely soupeře", Texts.foeFlying("player"), "Letí střela soupeře…")
	expect(
		"výstřel soupeře",
		Texts.shot(false, 12, 10, 0, 0, false, "player") .. " " .. Texts.NOW_YOU,
		"Soupeř vystřelil 12 = 2 × 6 = 3 × 4. Jen voda. Jsi na tahu!"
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
		"+120 mincí · Nová karta: 49 (legendární) · Objev: Čtverec"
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
	expect("popis zrcadla", Texts.FIND_DESCRIPTIONS.zrcadlo, "Na pořadí nezáleží: a × b = b × a.")
	expect("dny a výhry", { Texts.days(4), Texts.wins(12) }, { "Splněné dny: 4", "Výhry: 12" })
	expect("přepnout na 3D stůl", Texts.VIEW_3D, "3D stůl")
	expect("přepnout na mřížku", Texts.VIEW_GRID, "Mřížka")
	expect("zvuk zapnutý", Texts.SOUND_ON, "Zvuk: ano")
	expect("zvuk vypnutý", Texts.SOUND_OFF, "Zvuk: ne")
	expect("všechny efekty", Texts.EFFECTS_ALL, "Efekty: vše")
	expect("méně efektů", Texts.EFFECTS_FEWER, "Efekty: méně")
end
