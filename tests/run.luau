-- Spuštění z kořene projektu: lune run tests/run
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local GameLogic = require("../src/shared/GameLogic")
local MathUtils = require("../src/shared/MathUtils")
local Placement = require("../src/shared/Placement")
local Rewards = require("../src/shared/Rewards")
local Texts = require("../src/client/Texts")

local data = serde.decode("json", fs.readFile("tests/scenare.json"))
local passed, failed = 0, 0

local function expect(name: string, got: any, want: any)
	local a, b = serde.encode("json", { v = got }), serde.encode("json", { v = want })
	if a == b then
		passed += 1
	else
		failed += 1
		print(`CHYBA {name}\n  čekám  {b}\n  dostal {a}`)
	end
end

local function keys(cells)
	local out = {}
	for _, c in cells do
		table.insert(out, MathUtils.key(c[1], c[2]))
	end
	return out
end
local function sorted(list)
	local out = table.clone(list)
	table.sort(out)
	return out
end
local function fleet(ships)
	local out = {}
	for _, ship in ships do
		table.insert(out, keys(ship))
	end
	return out
end

-- Čísla
for _, c in data.cisla do
	expect(`číslo {c.cislo}`, sorted(MathUtils.cellsFor(c.cislo)), sorted(keys(c.policka)))
	if c.vzacnost then
		expect(`vzácnost {c.cislo}`, MathUtils.rarity(c.cislo), c.vzacnost)
		expect(`super-bomba {c.cislo}`, MathUtils.isSuperBomb(c.cislo), c.superBomba)
	end
end
local sum = { cisel = 0, superBomb = 0, bezna = 0, neobvykla = 0, epicka = 0, legendarni = 0 }
for _, n in MathUtils.tableNumbers() do
	sum.cisel += 1
	sum[MathUtils.rarity(n)] += 1
	if MathUtils.isSuperBomb(n) then
		sum.superBomb += 1
	end
end
for name, count in data.souhrn do
	expect(`souhrn {name}`, sum[name], count)
end
for _, v in data.vysvetleni do
	expect(`vysvětlení {v.cislo}`, Texts.whyMissing(MathUtils.missingReason(v.cislo)), v.text)
end

-- Rozmístění
for _, u in data.umisteni do
	expect(u.nazev, GameLogic.shipCells(u.policko[1], u.policko[2], u.delka, u.svisle), keys(u.lod))
end
for _, n in data.nahled do
	local preview = Placement.preview(fleet(n.lode), n.policko[1], n.policko[2], n.svisle)
	local got = if preview then { lod = preview.cells, smi = preview.ok } else nil
	local want = if n.lod then { lod = keys(n.lod), smi = n.smi } else nil
	expect(n.nazev, got, want)
end
for _, d in data.dotyk do
	expect(d.nazev, GameLogic.fits(fleet(d.lode), keys(d.nova)), d.smi)
end
for _, f in data.flotila do
	expect(f.nazev, GameLogic.validFleet(fleet(f.lode)), f.platna)
end
for seed = 1, 300 do -- doplnění po vypršení času
	local random = Random and Random.new(seed)
	math.randomseed(seed)
	local rng = if random then function(a, b) return random:NextInteger(a, b) end else math.random
	local have = if seed % 2 == 0 then { { "5,5", "5,6" } } else {}
	local ships = GameLogic.fillShips(have, rng)
	if not GameLogic.validFleet(ships) or (have[1] and ships[1] ~= have[1]) then
		expect(`náhodné doplnění, semínko {seed}`, ships, "platná flotila")
	end
end
expect("náhodné doplnění", true, true)

-- Celé partie, po každém tahu i kontrola utajení
for _, p in data.partie do
	local state = GameLogic.new(1)
	state.players[1].ships = fleet(p.lode["1"])
	state.players[2].ships = fleet(p.lode["2"])
	GameLogic.start(state, p.zacina)
	for i, t in p.tahy do
		local name = `{p.nazev}, tah {i} ({t.cislo})`
		local turnBefore = state.turn
		local shot, err = GameLogic.fire(state, t.hrac, t.cislo)
		expect(`{name}: chyba`, err or "", t.chyba or "")
		if t.chyba then
			expect(`{name}: tah zůstal`, state.turn, turnBefore)
		elseif shot then
			expect(`{name}: zásahy`, sorted(shot.hit), sorted(keys(t.zasahy)))
			expect(`{name}: potopeno`, #shot.sunk, t.potopeno)
			expect(`{name}: fáze`, state.phase, t.faze)
			if t.naTahu then
				expect(`{name}: na tahu`, state.turn, t.naTahu)
			end
			expect(`{name}: vítěz`, state.winner or 0, t.vitez or 0)
		end
		for player = 1, 2 do
			expect(`{name}: utajení`, GameLogic.view(state, player).foeShips ~= nil, state.phase == "finished")
		end
	end
end

-- Propadnutí tahu
for _, c in data.propadnuti do
	local state = GameLogic.new(1)
	state.phase = c.faze
	state.turn = c.naTahu
	local err = GameLogic.pass(state, c.hrac)
	expect(`{c.nazev}: chyba`, err or "", c.chyba)
	expect(`{c.nazev}: na tahu`, state.turn, c.potom)
	expect(`{c.nazev}: bez výstřelu`, #state.players[1].shots + #state.players[2].shots, 0)
end

-- Pravidla u stolu
local TableRules = require("../src/shared/TableRules")
for _, c in data.stul.odchod do
	expect(`odchod {c.faze}, počítač {c.protiPocitaci}`, TableRules.onLeave(c.faze, c.protiPocitaci), c.vysledek)
end
for _, c in data.stul.tah do
	expect(`tah po {c.sekundy} s`, TableRules.turnStep(c.sekundy), c.stav)
end
for _, c in data.stul.propadnuti do
	expect(`po {c.pocet}. propadnutí`, TableRules.afterForfeit(c.pocet), c.dal)
end
for _, c in data.stul.start do
	expect(`start: {c.nazev}`, TableRules.startTogether(c.sedi, c.partie, c.chteji), c.zacne)
end

-- Počítač
for _, b in data.pocitac do
	local state = GameLogic.new(1)
	state.players[2].ships = fleet(b.lode)
	for _, n in b.vystrely do
		GameLogic.start(state, 1)
		GameLogic.fire(state, 1, n)
	end
	local options = GameLogic.botOptions(state, 1)
	if b.smiVolit then
		expect(b.nazev, sorted(options), sorted(b.smiVolit))
	end
	for _, n in b.nesmiVolit or {} do
		expect(`{b.nazev}: {n}`, table.find(options, n) ~= nil, false)
	end
end

-- Odměny
for _, m in data.mince do
	expect(`mince {m.zasahu}/{m.stul}`, Rewards.coins(m.zasahu, m.vyhra, m.stul), m.mince)
end
for _, o in data.objevy do
	expect(`objevy {o.cislo}`, sorted(Rewards.finds(o.cislo, keys(o.zasahy), keys(o.predtim))), sorted(o.objevy))
end
local function dayNumber(iso: string): number
	local y, m, d = string.match(iso, "(%d+)-(%d+)-(%d+)")
	return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 } :: any) // 86400
end
for _, d in data.denniUkol.dny do
	expect(`denní úkol {d[1]}`, Rewards.dailyRow(dayNumber(d[1])), d[2])
end
for _, c in data.denniUkol.pocitaSe do
	expect(`denní úkol {c.cislo} v řadě {c.rada}`, Rewards.countsForDaily(c.cislo, c.rada), c.ano)
end
for _, o in data.denniUkol.odmena do
	expect(`odměna za den {o.splnenychDnu}`, Rewards.dailyCoins(o.splnenychDnu), o.mince)
end
expect("tři stoly", #Config.TABLES, 3)

-- Postup hráče
local Progress = require("../src/shared/Progress")
local function stateFrom(raw: any): Progress.State
	local p = Progress.new()
	for k, v in raw or {} do
		(p :: any)[k] = if k == "day" then dayNumber(v) else v
	end
	return p
end
for _, c in data.postup.vystrely do
	local p = stateFrom(c.stav)
	local before = p.coins
	local total = Progress.emptyGain()
	local hits: { string } = {}
	for _, v in c.vystrely do
		local hit = keys(v.zasahy)
		Progress.addGain(total, Progress.shot(p, v.cislo, hit, table.clone(hits), c.stul, dayNumber(c.den), not c.nenacteno))
		for _, cell in hit do
			table.insert(hits, cell)
		end
	end
	expect(`{c.nazev}: mince`, p.coins - before, c.mince)
	expect(`{c.nazev}: zisk v souhrnu`, total.coins + (total.daily or 0), c.mince)
	if c.noveKarty then
		expect(`{c.nazev}: nové karty`, sorted(total.cards), c.noveKarty)
	end
	if c.karty then
		expect(`{c.nazev}: karty`, p.cards, c.karty)
	end
	if c.noveObjevy then
		expect(`{c.nazev}: nové objevy`, sorted(total.finds), c.noveObjevy)
	end
	local summary = Progress.summary(p, dayNumber(c.den))
	if c.denniPocet then
		expect(`{c.nazev}: denní úkol`, summary.dailyCount, c.denniPocet)
	end
	if c.denniHotovo ~= nil then
		expect(`{c.nazev}: denní úkol splněn`, summary.dailyDone, c.denniHotovo)
	end
	if c.splnenychDnu then
		expect(`{c.nazev}: splněné dny`, p.completedDays, c.splnenychDnu)
	end
end
for _, c in data.postup.vyhra do
	local p = Progress.new()
	local gain = Progress.win(p, c.stul)
	expect(`výhra na stole {c.stul}`, { gain.coins, p.coins, p.wins }, { c.mince, c.mince, 1 })
end
for _, c in data.postup.slouceni do
	local merged = Progress.merge(stateFrom(c.ulozeno), stateFrom(c.zmeny))
	expect(`{c.nazev}: mince`, merged.coins, c.mince)
	if c.karty then
		expect(`{c.nazev}: karty`, merged.cards, c.karty)
	end
	if c.denniHotovo ~= nil then
		expect(`{c.nazev}: denní úkol`, merged.dailyDone, c.denniHotovo)
	end
	if c.splnenychDnu then
		expect(`{c.nazev}: splněné dny`, merged.completedDays, c.splnenychDnu)
	end
	if c.denniPocet then
		expect(`{c.nazev}: čísla dne`, #merged.dailyShots, c.denniPocet)
	end
	if c.utraceno then
		expect(`{c.nazev}: barvy`, { merged.spent, merged.colors, merged.color or "modre" }, { c.utraceno, c.barvy, c.zvolena })
	end
end
-- Zápis zachová pole, kterým server nerozumí (ukladani-postupu).
for _, c in data.postup.nezname do
	local raw = table.clone(c.ulozeno)
	local out = Progress.keepUnknown(Progress.merge(Progress.sanitize(raw), stateFrom(c.zmeny)), raw)
	expect(`{c.nazev}: mince`, out.coins, c.mince)
	expect(`{c.nazev}: verze`, out.version, c.verze)
	if c.pole then
		expect(`{c.nazev}: pole {c.pole}`, out[c.pole], c.hodnota)
	end
end
for _, c in data.postup.barvy do
	local p = stateFrom(c.stav)
	for i, a in c.akce do
		local code = if a[1] == "buy" then Progress.buy(p, a[2]) else Progress.choose(p, a[2])
		expect(`{c.nazev}: krok {i}`, code, a[3])
	end
	local summary = Progress.summary(p, 0)
	expect(`{c.nazev}: souhrn`, { summary.coins, summary.earned, summary.colors, summary.color }, {
		c.kUtraceni,
		c.ziskano,
		c.barvy,
		c.zvolena,
	})
end
for _, c in data.postup.poskozene do
	local p = Progress.sanitize(c.data)
	expect(`{c.nazev}`, { p.coins, p.cards, p.finds }, { c.mince, c.karty, c.objevy })
	if c.utraceno then
		expect(`{c.nazev}: barvy`, { p.spent, p.colors, p.color or "modre" }, { c.utraceno, c.barvy, c.zvolena })
	end
end
-- Zisk se zapíše do změn od posledního uložení a uložený stav se jen doplní.
do
	local state, delta = Progress.new(), Progress.new()
	local day = dayNumber("2026-12-30")
	for _, n in { 15, 40, 50 } do
		Progress.track(delta, Progress.shot(state, n, { "3,5" }, {}, 1, day), state)
	end
	Progress.track(delta, Progress.win(state, 2), state)
	local saved = Progress.sanitize({ coins = 500, wins = 3, completedDays = 6, cards = { 49 } })
	local merged = Progress.merge(saved, delta)
	expect("změny: mince", delta.coins, 30 + 100 + 100)
	expect("změny po uložení", { merged.coins, merged.wins, merged.completedDays }, { 730, 4, 7 })
	expect("změny: karty", merged.cards, { 15, 40, 49, 50 })
	expect("souhrn: řada dne", Progress.summary(merged, day).dailyRow, 5)
end

-- Efekty: zvuky výstřelu a nejvýš dva stejné zvuky najednou
local ShotTimeline = require("../src/shared/ShotTimeline")
local SoundPlan = require("../src/shared/SoundPlan")
local function fmt(t: number): string
	return string.format("%.1f", t)
end
for _, z in data.efekty.zvuky do
	local hit = {}
	for _, cell in z.zasah do
		table.insert(hit, `{cell[1]},{cell[2]}`)
	end
	local sunk = {}
	for _ = 1, z.potopeno do
		table.insert(sunk, hit)
	end
	local got = {}
	for _, cue in ShotTimeline.sounds({ number = z.cislo, hit = hit, sunk = sunk, superBomb = z.superBomba }, z.mene) do
		table.insert(got, `{cue.sound}@{fmt(cue.at)}`)
	end
	local want = {}
	for _, e in z.ocekavano do
		table.insert(want, `{e[1]}@{fmt(e[2])}`)
	end
	expect(`zvuky {z.cislo}{if z.mene then " (méně efektů)" else ""}`, got, want)
end
for _, c in data.efekty.najednouStejnych do
	expect(`zvuk smí hrát, když hrají {c.hraje}`, SoundPlan.allow(c.hraje), c.smi)
end
for key in Config.SOUNDS do
	expect(`zvuk {key} má speed`, type((Config.SOUNDS :: any)[key].speed), "number")
end
-- Zvuky se doplňují postupně: has odpovídá tomu, jestli je id vyplněné.
for key, entry in Config.SOUNDS :: any do
	expect(`zvuk {key} se přehraje jen s id`, SoundPlan.has(key), entry.id ~= "")
end
expect("neznámý zvuk", SoundPlan.has("nic"), false)

-- Míření na mřížce
require("./board")(expect)
require("./placement")(expect)
require("./messages")(expect)
require("./simulace")(expect)
require("./texts")(expect)
require("./matchview")(expect)
require("./seatheme")(expect)
require("./leaderboard")(expect)
require("./colorshop")(expect)
require("./zdroje")(expect)
require("./lobby")(expect)
require("./svet")(expect)
require("./badges")(expect)
require("./settings")(expect)
require("./targets")(expect)
require("./shottimeline")(expect)
require("./theme")(expect)
require("./lang")(expect)
require("./hud")(expect)
require("./invarianty")(expect)
require("./mereni")(expect)
require("./hudba")(expect)
require("./tutorial")(expect)

print(`{passed} v pořádku, {failed} chyb`)
process.exit(if failed > 0 then 1 else 0)
