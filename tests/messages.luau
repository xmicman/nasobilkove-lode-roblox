--!strict
-- Co hráč čte v infu a na tlačítkách (MatchMessages). Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local MatchMessages = require("../src/client/MatchMessages")
local Texts = require("../src/client/Texts")

return function(expect: (string, any, any) -> ())
	local function ctx(over: { [string]: any }?): MatchMessages.Ctx
		local c: any = { tapToFire = false, touch = false, effectBy = nil, message = nil, hints = {}, aimed = nil, fired = {} }
		for k, v in over or {} do
			c[k] = v
		end
		return c
	end
	local function buttons(payload: any, c: MatchMessages.Ctx?): { string }
		local cc = c or ctx()
		local out = {}
		for _, b in MatchMessages.buttons(payload, cc, MatchMessages.panel(payload, cc)) do
			table.insert(out, MatchMessages.buttonLabel(b))
		end
		return out
	end
	local fleet = { { "1,1", "1,2", "1,3" }, { "3,1", "3,2" }, { "5,1", "5,2" } }

	-- Bez partie
	local alone = { phase = "idle", canStart = true, reason = "alone" }
	expect("sám: info", MatchMessages.panel(alone, ctx()).info, Texts.START_HINT)
	expect("sám: tlačítko", buttons(alone), { "Hrát s počítačem", "Odejít" })
	-- Před startem (lode-hned-po-usednuti): tlačítka pro lodě bez Hotovo, výzva podle lodí.
	local draft = { phase = "idle", canStart = true, reason = "alone", placing = true, ships = {} }
	expect("před startem: info myš a dotyk", {
		MatchMessages.panel(draft, ctx()).info,
		MatchMessages.panel(draft, ctx({ touch = true })).info,
	}, { Texts.PLACE_PROMPT_MOUSE, Texts.PLACE_PROMPT })
	expect("před startem: tlačítka", buttons(draft), {
		"Otočit (3 naležato)",
		"Náhodně",
		"Hrát s počítačem",
		"Odejít",
	})
	local full = { phase = "idle", canStart = true, reason = "alone", placing = true, ships = fleet }
	expect("před startem: všechny lodě", { MatchMessages.panel(full, ctx({ touch = true })).info, buttons(full)[1], buttons(full)[3] }, {
		Texts.SHIPS_READY_START,
		"Otočit (neaktivní)",
		"Začít znovu",
	})
	expect("před startem: zpráva po položení", {
		MatchMessages.describe(full, { kind = "placed" }, true, false),
		MatchMessages.describe(draft, { kind = "placed" }, true, true),
	}, { Texts.SHIPS_READY_START_MOUSE, Texts.PLACE_PROMPT })
	local busy = { phase = "idle", canStart = false, reason = "busy" }
	expect("cizí partie: info", MatchMessages.panel(busy, ctx()).info, Texts.BUSY)
	expect("cizí partie: žádné tlačítko", buttons(busy), { "Odejít" })
	local together = { phase = "idle", canStart = true, reason = "together", waitingAgain = false }
	expect("hrát spolu: info", MatchMessages.panel(together, ctx()).info, Texts.TOGETHER_HINT)
	expect("hrát spolu: tlačítko", buttons(together), { "Hrát spolu", "Odejít" })
	together.waitingAgain = true
	expect("hrát spolu, už klepl", { MatchMessages.panel(together, ctx()).info, buttons(together) }, {
		Texts.WAIT_AGAIN,
		{ "Hrát spolu (neaktivní)", "Odejít" },
	})

	-- Rozmístění
	local placing = { phase = "placing", ships = fleet, ready = false, foe = "player" }
	expect("vše rozmístěno: Hotovo aktivní, Otočit neaktivní", buttons(placing), {
		"Otočit (neaktivní)",
		"Náhodně",
		"Začít znovu",
		"Vzít loď zpátky",
		"Hotovo",
	})
	placing.ready = true
	expect("po Hotovo: čekání", MatchMessages.panel(placing, ctx({ message = Texts.ALL_PLACED })).info, Texts.WAITING)
	expect("po Hotovo: tlačítka neaktivní", buttons(placing), {
		"Otočit (neaktivní)",
		"Náhodně (neaktivní)",
		"Hotovo (neaktivní)",
	})

	-- Otočit: obrázek ukazuje loď, kterou položí příští klepnutí (zadání otoceni-lode)
	local function rotate(ships: any, vertical: boolean, ready: boolean?): string
		local pl = { phase = "placing", ships = ships, ready = ready == true, foe = "player" }
		local c = ctx()
		return MatchMessages.buttonLabel(MatchMessages.buttons(pl, c, MatchMessages.panel(pl, c), vertical)[1])
	end
	expect("otočit: začátek", rotate({}, false), "Otočit (3 naležato)")
	expect("otočit: po klepnutí", rotate({}, true), "Otočit (3 nastojato)")
	expect("otočit: další loď stejným směrem", rotate({ fleet[1] }, true), "Otočit (2 nastojato)")
	expect("otočit: zvednutá dvojka", rotate({ fleet[1], fleet[2] }, false), "Otočit (2 naležato)")
	expect("otočit: zvednutá trojka", rotate({ fleet[2], fleet[3] }, false), "Otočit (3 naležato)")
	expect("otočit: zvednutá trojka i dvojka, na řadě trojka", rotate({ fleet[3] }, false), "Otočit (3 naležato)")
	expect("otočit: vše položeno", rotate(fleet, true), "Otočit (neaktivní)")
	-- Začít znovu a Vzít loď zpátky: jen když leží aspoň jedna loď (zadání znovu-rozmistit)
	local function extra(ships: any): { string }
		local pl = { phase = "placing", ships = ships, ready = false, foe = "player" }
		local all = buttons(pl)
		return { all[3], all[4] }
	end
	-- Bez lodí nejsou vidět, na třetím místě je rovnou Hotovo (skryta-neaktivni-tlacitka).
	expect("bez lodí schované", extra({}), { "Hotovo (neaktivní)" })
	expect("s jednou lodí vidět", extra({ fleet[1] }), { "Začít znovu", "Vzít loď zpátky" })
	expect(
		"po Hotovo schované",
		buttons({ phase = "placing", ships = fleet, ready = true, foe = "player" }),
		{ "Otočit (neaktivní)", "Náhodně (neaktivní)", "Hotovo (neaktivní)" }
	)

	-- Souboj ve dvou
	local battle = { phase = "battle", foe = "player", yourTurn = false, shots = {}, foeShots = {} }
	expect("soupeř míří", MatchMessages.panel(battle, ctx()).info, "Soupeř míří…")
	expect("střední stůl: Vystřelit neaktivní", buttons(battle), { "Vystřelit (neaktivní)" })
	battle.yourTurn = true
	battle.turnWarning = true
	expect("upozornění na tah", MatchMessages.panel(battle, ctx()).info, Texts.TURN_WARNING)
	expect("upozornění jen bez letící střely", MatchMessages.panel(battle, ctx({ effectBy = "you" })).info, Texts.SHOT_FLYING)
	-- Zpráva hned po výstřelu, výsledek po dopadu (scénáře zprava.behemLetu)
	do
		local data = serde.decode("json", fs.readFile("tests/scenare.json"))
		for _, c in data.zprava.behemLetu do
			local payload = { phase = "battle", foe = c.soupere, yourTurn = c.leti == "foe", shots = {}, foeShots = {} }
			local cc = ctx({ tapToFire = c.lehky, effectBy = c.leti, effectNumber = c.cislo, message = c.zprava })
			expect(`během letu: {c.nazev}`, MatchMessages.panel(payload, cc).info, c.info)
		end
	end
	-- Řádek limitu v okně Nastavení
	expect("nastavení: upozornění na tah", MatchMessages.limitLine(battle, ctx(), nil), Texts.TURN_WARNING)
	expect("nastavení: bez odpočtu tahu", MatchMessages.limitLine(battle, ctx(), 42), Texts.TURN_WARNING)
	battle.turnWarning = false
	expect("nastavení: na tahu bez upozornění", MatchMessages.limitLine(battle, ctx(), 42), nil)
	battle.turnWarning = true
	expect(
		"nastavení: odpočet rozmísťování",
		MatchMessages.limitLine({ phase = "placing", ships = {}, ready = false }, ctx(), 40),
		"Zbývá 40 s"
	)
	expect("nastavení: mimo partii nic", MatchMessages.limitLine({ phase = "idle" }, ctx(), nil), nil)
	battle.turnWarning = false
	battle.foeReplaced = true
	battle.yourTurn = false
	expect("odchod soupeře: zpráva", MatchMessages.panel(battle, ctx({ message = Texts.FOE_LEFT })).info, Texts.FOE_LEFT)
	expect(
		"pak připomínka a počítač",
		MatchMessages.panel(battle, ctx({ message = "Počítač vystřelil 49 = 7 × 7. Jen voda." })).info,
		`Počítač vystřelil 49 = 7 × 7. Jen voda.\n{Texts.FOE_REPLACED}`
	)
	expect("tlačítko lehkého stolu za počítač", buttons(battle, ctx({ tapToFire = true })), { "Počítač míří… (neaktivní)" })
	battle.foeReplaced = false
	battle.yourTurn = true
	battle.youReplaced = true
	expect("za tebe počítač: info", MatchMessages.panel(battle, ctx()).info, Texts.REPLACED)
	expect("za tebe počítač: střelba vypnutá", MatchMessages.panel(battle, ctx()).yourTurn, false)

	-- Události
	local shotPayload = {
		phase = "battle",
		foe = "player",
		yourTurn = true,
		shots = {},
		foeShots = { { number = 12, hit = {}, sunk = {} } },
	}
	expect(
		"výstřel soupeře",
		MatchMessages.describe(shotPayload, { kind = "shot", by = "foe" }, false),
		"Soupeř vystřelil číslo 12. Jen voda. Jsi na tahu!"
	)
	expect("začíná soupeř", MatchMessages.describe(shotPayload, { kind = "start", first = "foe" }, false), "Začíná soupeř.")
	expect(
		"propadnutí",
		{
			MatchMessages.describe(shotPayload, { kind = "forfeit", by = "you" }, false),
			MatchMessages.describe(shotPayload, { kind = "forfeit", by = "foe" }, false),
		},
		{ Texts.FORFEIT_YOU, Texts.FORFEIT_FOE }
	)

	-- Konec
	local finished = {
		phase = "finished",
		foe = "player",
		won = false,
		shots = { 1, 2, 3, 4, 5, 6, 7, 8, 9 },
		foeShots = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 },
		rewards = { coins = 60, cards = {}, finds = {} },
		waitingAgain = true,
	}
	expect("nápis na konci", { MatchMessages.banner(finished) }, { "Tentokrát vyhrál soupeř.", "Výstřelů: ty 9, soupeř 10.", "+60 mincí", {} })
	local withFinds = table.clone(finished)
	withFinds.rewards = { coins = 60, cards = {}, finds = { "soused", "zrcadlo" } }
	expect("nápis na konci: odznaky v pořadí alba", select(4, MatchMessages.banner(withFinds)), { "zrcadlo", "soused" })
	expect("čekání na odvetu", { MatchMessages.panel(finished, ctx()).info, buttons(finished) }, {
		Texts.WAIT_AGAIN,
		{ "Hrát znovu (neaktivní)", "Odejít" },
	})
	finished.waitingAgain = false
	finished.alone = true
	expect("soupeř po konci odešel", buttons(finished), { "Hrát s počítačem", "Odejít" })

	-- Prohlížení vlastního moře (scénáře mojeMore)
	local data = serde.decode("json", fs.readFile("tests/scenare.json"))
	for _, c in data.mojeMore.stavy do
		local payload = {
			phase = c.faze,
			yourTurn = c.naTahu,
			youReplaced = c.nahrazen,
			turnWarning = c.varovani,
			ships = fleet,
		}
		local cc = ctx({ tapToFire = c.lehky, effectBy = c.leti, viewingOwn = c.prohlizi, viewSeconds = c.sekund })
		local view = MatchMessages.panel(payload, cc)
		expect(`moje moře: {c.nazev}: tlačítka`, buttons(payload, cc), c.tlacitka)
		expect(`moje moře: {c.nazev}: prohlíží`, view.viewingOwn, c.vysledek)
		if c.info then
			expect(`moje moře: {c.nazev}: info`, view.info, c.info)
		end
	end
	-- Prohlížení vypne výstřel i u lehkého stolu se zamířeným políčkem.
	local lightTurn = { phase = "battle", yourTurn = true }
	expect("moje moře: lehký stůl nestřílí", MatchMessages.panel(lightTurn, ctx({ tapToFire = true, aimed = 24, viewingOwn = true })).canFire, false)
	expect("moje moře: po návratu střílí", MatchMessages.panel(lightTurn, ctx({ tapToFire = true, aimed = 24 })).canFire, true)
end
