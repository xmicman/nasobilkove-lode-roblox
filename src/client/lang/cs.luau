--!strict
-- Český jazykový balíček: texty pro děti, krátké, nikdy nehodnotí dítě. Bez Roblox API a bez require,
-- testuje se v Lune. Anglický balíček en.luau má stejné klíče a typy (tests/lang.luau). Vstup je L.

local L = {
	LEAVE = "Odejít",
	-- Odejít během rozmísťování a souboje se nejdřív zeptá.
	LEAVE_CONFIRM = "Opravdu odejít? Partie skončí.",
	LEAVE_YES = "Odejít",
	LEAVE_NO = "Zůstat",
	-- Přepínač pohledu na telefonu: popisek říká, kam se přepne.
	VIEW_3D = "3D stůl",
	VIEW_GRID = "Mřížka",
	-- Přepínače: popisek říká, co platí teď.
	-- Okno Nastavení. Zvuk tu není, hlasitost řídí nabídka Robloxu.
	SETTINGS = "Nastavení",
	SETTINGS_EFFECTS = "Efekty",
	EFFECTS_ALL = "vše",
	EFFECTS_FEWER = "méně",
	SETTINGS_MUSIC = "Hudba",
	MUSIC_ON = "zapnutá",
	MUSIC_OFF = "vypnutá",
	SETTINGS_VIEW = "Zobrazení",
	-- Výzva, když ještě není zamířeno.
	AIM_PROMPT = "Klepni na políčko v moři soupeře.",
	AIM_PROMPT_MOUSE = "Klikni na políčko v moři soupeře.",

	-- Začátek
	START = "Hrát s počítačem",
	START_HINT = "Zahraj si proti počítači.",
	-- Ve dvou
	TOGETHER = "Hrát spolu",
	TOGETHER_HINT = "Můžete hrát spolu. Klepněte oba na Hrát spolu.",
	BUSY = "Tady se zrovna hraje. Počkej na konec partie.",
	WAIT_AGAIN = "Čekáme na soupeře.",
	TURN_WARNING = "Jsi na tahu. Vyber políčko a vystřel.",
	FORFEIT_YOU = "Tah přešel na soupeře.",
	FORFEIT_FOE = "Soupeř nevystřelil. Jsi na tahu!",
	FOE_LEFT = "Soupeř odešel. Dohraje za něj počítač.",
	FOE_REPLACED = "Za soupeře teď hraje počítač.",
	REPLACED = "Za tebe teď dohraje počítač.",

	-- Rozmístění
	PLACE_PROMPT = "Klepni na své moře a polož loď.",
	PLACE_PROMPT_MOUSE = "Klikni na své moře a polož loď.",
	-- Před startem (lode-hned-po-usednuti): všechny lodě leží, a klepnutí na moře soupeře.
	SHIPS_READY_START = "Lodě jsou připravené. Klepni na Hrát.",
	SHIPS_READY_START_MOUSE = "Lodě jsou připravené. Klikni na Hrát.",
	FOE_SEA_LATER = "Sem budeš střílet, až začne hra.",
	PLACED = "Loď je na místě. Polož další.",
	ALL_PLACED = "Všechny lodě jsou schované. Klepni na Hotovo.",
	LIFTED = "Loď je zvednutá. Polož ji jinam.",
	ROTATE = "Otočit", -- tlačítko směru příští lodě, na tlačítku je hlavně obrázek lodě
	RANDOM = "Náhodně",
	RESTART_PLACING = "Začít znovu", -- všechny lodě zpátky z moře
	UNDO_SHIP = "Vzít loď zpátky", -- zvedne naposledy položenou loď
	READY = "Hotovo",
	WAITING = "Lodě jsou schované. Za chvilku začneme.",

	-- Souboj
	YOU_START = "Začínáš! Zamiř a vystřel.",
	YOU_START_TAP = "Začínáš!", -- lehký stůl: co dělat, říká tlačítko výstřelu
	FOE_STARTS = "Začíná počítač.",
	FOE_STARTS_PLAYER = "Začíná soupeř.",
	YOUR_TURN = "Jsi na tahu. Zamiř, nebo rovnou zadej číslo.",
	-- Lehký stůl: střílí se klepnutím, bez klávesnice.
	PICK_CELL = "Vyber políčko.",
	FOE_TURN = "Počítač míří…",
	FOE_TURN_PLAYER = "Soupeř míří…",
	-- Během letu střel, než dopadnou.
	SHOT_FLYING = "Střela letí…",
	FOE_FLYING = "Letí střela počítače…",
	FOE_FLYING_PLAYER = "Letí střela soupeře…",
	NOW_YOU = "Jsi na tahu!",
	DELETE = "Smazat",
	FIRE = "Vystřelit",
	-- Prohlížení vlastního moře na vlastním tahu.
	OWN_SEA = "Moje moře",
	BACK_TO_FIRE = "Zpět na střelbu",
	OWN_SEA_INFO = "Tvoje lodě. Střílet můžeš po návratu.",
	WRONG_ANSWER = "To není ono, zkus to znovu.",
	SUNK = "Loď je potopená!",
	FOE_SUNK = "Potopil ti loď!",
	WATER = "Jen voda.",
	-- Zatím se nikde neukazuje, vrátí se jako nápis při dopadu bomby (strely-a-dopady).
	SUPER_BOMB = "Super-bomba!",

	-- Konec
	WON = "Vyhrál jsi!",
	LOST = "Tentokrát vyhrál počítač.",
	LOST_PLAYER = "Tentokrát vyhrál soupeř.",
	AGAIN = "Hrát znovu",

	-- Album a odměny
	ALBUM = "Album",
	CLOSE = "Zavřít",
	ALBUM_CARDS = "Karty",
	-- Barvy moře
	TAB_COLORS = "Barvy moře",
	COLOR_NAMES = {
		modre = "Modré moře",
		bonbony = "Bonbony",
		koral = "Korálový útes",
		perlet = "Perleť",
	} :: { [string]: string },
	FREE = "Zdarma",
	OWNED = "Koupeno",
	BUY = "Koupit",
	USE = "Použít",
	USING = "Používáš",
	BACK = "Zpět",
	ALBUM_FINDS = "Objevy",
	UNKNOWN_FIND = "?",
	DAILY_DONE = "Dnešní úkol je splněný.",
	FIND_NAMES = {
		zrcadlo = "Zrcadlo",
		ctverec = "Čtverec",
		trojice = "Trojice",
		prouzek = "Proužek",
		soused = "Soused",
		dvojity_zasah = "Dvojitý zásah",
	} :: { [string]: string },
	FIND_DESCRIPTIONS = {
		zrcadlo = "3 × 8 je stejně jako 8 × 3.",
		ctverec = "Vystřel číslo, kde násobíš stejná čísla, třeba 5 × 5.",
		trojice = "Odkryj jedním číslem přesně tři políčka.",
		prouzek = "Vystřel 2, 3, 5 nebo 7.",
		soused = "Po zásahu tref loď hned vedle.",
		dvojity_zasah = "Tref jedním číslem lodě na dvou místech.",
	} :: { [string]: string },
	RARITY = {
		bezna = "běžná",
		neobvykla = "neobvyklá",
		epicka = "epická",
		legendarni = "legendární",
	} :: { [string]: string },
}

-- „6 × 5 = ?“, místo otazníku může být rozepsané číslo.
function L.equation(a: number, b: number, result: string?): string
	return string.format("%d × %d = %s", a, b, result or "?")
end

local function plural(n: number, one: string, few: string, many: string): string
	return if n == 1 then `1 {one}` elseif n < 5 then `{n} {few}` else `{n} {many}`
end

-- Opakovaný součet: „6 řad po 5“ a „5 + 5 + 5 + 5 + 5 + 5“.
function L.sumLabel(count: number, size: number, byRows: boolean): string
	local groups = if byRows then plural(count, "řada", "řady", "řad") else plural(count, "sloupec", "sloupce", "sloupců")
	return `{groups} po {size}`
end
function L.sumTerms(count: number, size: number): string
	local terms = table.create(count, tostring(size))
	return table.concat(terms, " + ")
end

-- Součet s výsledkem: „6 + 6 + 6 + 6 = 24“.
function L.sumResult(count: number, size: number): string
	return `{L.sumTerms(count, size)} = {count * size}`
end

-- Lehký stůl: „Proč je tu 24?“
function L.why(n: number): string
	return `Proč je tu {n}?`
end

-- Lehký stůl: kolik políček číslo zasáhne, druhý řádek tlačítka „Vystřelit 24“ (1 až 4 pole).
function L.reach(count: number): string
	return `zasáhne {count} pole`
end
-- Druhý řádek tlačítka u čísla, které už hráč vystřelil.
L.USED = "už jsi zkusil"

-- Tlačítko výstřelu s číslem: „Vystřelit 24“.
function L.fireNumber(n: number | string): string
	return `{L.FIRE} {n}`
end

-- „od souseda 24: 24 + 4“, při odečítání „od souseda 32: 32 − 4“.
function L.neighbour(n: number, d: number): string
	return `od souseda {n}: {n} {if d > 0 then "+" else "−"} {math.abs(d)}`
end

function L.secondsLeft(seconds: number): string
	return `Zbývá {seconds} s`
end

-- Soupeř je počítač ("computer"), nebo druhý hráč ("player"). Bez údaje počítač.
local function isPlayer(foe: string?): boolean
	return foe == "player"
end

function L.foeStarts(foe: string?): string
	return if isPlayer(foe) then L.FOE_STARTS_PLAYER else L.FOE_STARTS
end

function L.foeTurn(foe: string?): string
	return if isPlayer(foe) then L.FOE_TURN_PLAYER else L.FOE_TURN
end

function L.foeFlying(foe: string?): string
	return if isPlayer(foe) then L.FOE_FLYING_PLAYER else L.FOE_FLYING
end

function L.lost(foe: string?): string
	return if isPlayer(foe) then L.LOST_PLAYER else L.LOST
end

-- Zpráva po výstřelu: kdo, číslo a výsledek, bez rozkladu na příklady (ty jsou ve výpisu výstřelů).
-- byYou: vystřelil hráč, jinak soupeř (počítač, nebo druhý hráč). Dvě rovnítka děti ještě neznají.
-- První část zprávy, ukáže se hned po výstřelu: „Vystřelil jsi číslo 24.“ Výsledek se doplní po dopadu.
function L.shotStart(byYou: boolean, n: number, foe: string?): string
	local who = if byYou then "Vystřelil jsi" elseif isPlayer(foe) then "Soupeř vystřelil" else "Počítač vystřelil"
	return `{who} číslo {n}.`
end

function L.shot(byYou: boolean, n: number, hits: number, sunk: number, foe: string?): string
	local result = if hits > 0 then plural(hits, "zásah", "zásahy", "zásahů") .. "!" else L.WATER
	local parts = { L.shotStart(byYou, n, foe), result }
	if sunk > 0 then
		table.insert(parts, if byYou then L.SUNK else L.FOE_SUNK)
	end
	return table.concat(parts, " ")
end

function L.shotCount(you: number, foeCount: number, foe: string?): string
	local name = if isPlayer(foe) then "soupeř" else "počítač"
	return `Výstřelů: ty {you}, {name} {foeCount}.`
end

-- „1 mince“, „3 mince“, „0 mincí“, „350 mincí“.
function L.coins(n: number): string
	if n == 1 then
		return "1 mince"
	elseif n >= 2 and n <= 4 then
		return `{n} mince`
	end
	return `{n} mincí`
end

-- „Ještě 50 mincí.“ (kolik chybí na barvu, bez hodnocení)
function L.missing(n: number): string
	return `Ještě {L.coins(n)}.`
end

-- „Koupit Bonbony za 200 mincí?“
function L.confirmBuy(name: string, price: number): string
	return `Koupit {name} za {L.coins(price)}?`
end

function L.daily(row: number, count: number, needed: number, done: boolean): string
	if done then
		return L.DAILY_DONE
	end
	return `Dnes: vystřel {needed} různá čísla z násobilky {row}. Máš {count} ze {needed}.`
end

-- Štítky v albu pod velkým číslem (ikony-dny-vyhry).
L.STAT_DAYS = "splněné dny"
L.STAT_WINS = "výhry"

-- Album: proč je karta vzácná (zadání srozumitelne-album).
-- Počet míst podle vzácnosti, jen kde číslo neznáme (legenda). Jinak #MathUtils.cellsFor(n).
L.RARITY_PLACES = { legendarni = 1, epicka = 2, neobvykla = 3, bezna = 4 } :: { [string]: number }
L.CARD_EXAMPLES = "Kde v tabulce je:"

function L.albumIntro(have: number, total: number): string
	return `Tref loď číslem a získáš jeho kartu. Máš {have} ze {total}.`
end

function L.places(count: number): string
	if count == 1 then
		return "1 místo"
	elseif count >= 2 and count <= 4 then
		return `{count} místa`
	end
	return `{count} míst`
end

-- Souhrn: „legendární (jen 1 místo)“, „běžná (4 místa)“.
function L.rarityWithPlaces(rarity: string): string
	local count = L.RARITY_PLACES[rarity]
	local name = L.RARITY[rarity] or ""
	if not count then
		return name
	end
	return if count == 1 then `{name} (jen 1 místo)` else `{name} ({L.places(count)})`
end

-- Detail karty: „49 je v tabulce jen na 1 místě. Proto je legendární.“
function L.cardWhy(n: number, count: number, rarity: string): string
	local where = if count == 1 then "jen na 1 místě" else `na {count} místech`
	return `{n} je v tabulce {where}. Proto je {L.RARITY[rarity] or rarity}.`
end

function L.cardLocked(n: number): string
	return `Tref loď číslem {n} a získáš tuhle kartu.`
end

-- Příklad v detailu karty, vždy bez „=“.
function L.cardExample(a: number, b: number): string
	return `{a} × {b}`
end

-- Odměny z partie pro nápis na konci. "" znamená nic neukazovat.
function L.rewards(r: any): string
	if type(r) ~= "table" then
		return ""
	end
	local parts = {}
	local daily = if type(r.daily) == "number" then r.daily else 0
	-- Mince za denní úkol jsou v součtu, úkol se jen zmíní.
	local coins = (if type(r.coins) == "number" then r.coins else 0) + daily
	local cards = if type(r.cards) == "table" then r.cards else {}
	local finds = if type(r.finds) == "table" then r.finds else {}
	if coins > 0 then
		table.insert(parts, "+" .. L.coins(coins))
	end
	-- Jedna karta s vzácností, víc karet jen počtem (čísla a vzácnosti jsou v albu).
	if #cards == 1 then
		local c = cards[1]
		table.insert(parts, `Nová karta: {c.number}, {L.rarityWithPlaces(c.rarity)}`)
	elseif #cards > 1 then
		table.insert(parts, if #cards <= 4 then `{#cards} nové karty` else `{#cards} nových karet`)
	end
	if #finds > 0 then
		local list = {}
		for _, f in finds do
			table.insert(list, L.FIND_NAMES[f] or f)
		end
		table.insert(parts, (if #finds == 1 then "Objev: " else "Objevy: ") .. table.concat(list, ", "))
	end
	if daily > 0 then
		table.insert(parts, "Denní úkol splněn")
	end
	return table.concat(parts, " · ")
end

-- Odmítnutý úkon. Číslo mimo tabulku vysvětlí L.whyMissing, tady se vrátí nil.
-- nil znamená „nic neříkat“.
function L.error(code: string, n: number?, foe: string?): string?
	if code == "repeated" and n then
		return `{n} už jsi zkusil, vyber jiné číslo.`
	elseif code == "bad_number" then
		return "Zadej číslo od 1 do 100."
	elseif code == "not_your_turn" then
		return if isPlayer(foe) then "Chvilku počkej, teď hraje soupeř." else "Chvilku počkej, teď hraje počítač."
	elseif code == "blocked" then
		return "Sem se loď nevejde, dotýkala by se jiné. Zkus jiné místo nebo směr."
	elseif code == "full" then
		return "Máš už všechny lodě. Klepni na loď a přesuň ji."
	elseif code == "not_ready" then
		return "Nejdřív polož všechny lodě."
	end
	return nil
end

-- ---------- Volba jazyka (volba-jazyka) ----------
L.SETTINGS_LANGUAGE = "Jazyk"
-- Názvy jazyků jsou v každém balíčku stejné, každý ve svém jazyce.
L.LANGUAGE_NAMES = { cs = "Čeština", en = "English" } :: { [string]: string }

-- ---------- Texty ve světě ----------
-- Stoly podle Config.TABLES[].id: název na stanu a druhý řádek stanu.
L.TABLE_NAMES = { lehky = "Lehký stůl", stredni = "Střední stůl", tezky = "Těžký stůl" } :: { [string]: string }
-- Tabule obtížnosti na ostrůvku: nápis a násobek mincí vedle ikony mince.
L.LEVEL_NAMES = { lehky = "Lehký", stredni = "Střední", tezky = "Těžký" } :: { [string]: string }
function L.levelCoins(coins: number): string
	return `× {coins}`
end
-- Cedulka u stolu podle kódu z TableSign.code.
L.SIGN = {
	free = "Volno",
	waiting = "Čeká hráč. Přisedni si!",
	computer = "Hraje s počítačem",
	busy = "Hraje se",
} :: { [string]: string }
-- Jména postavy počítače podle klíče z ComputerCaptain.KEYS.
L.CAPTAINS = {
	kosatka = "Kapitán Kosatka",
	rackova = "Admirálka Racková",
	delfin = "Kormidelník Delfín",
	meduza = "Námořnice Medúza",
	krab = "Lodivod Krab",
	velryba = "Kapitánka Velryba",
	tulen = "Plavčík Tuleň",
	chobotnice = "Navigátorka Chobotnice",
} :: { [string]: string }

-- Jméno nad postavou počítače: „Kapitán Kosatka (AI)“.
function L.captain(key: string): string
	return `{L.CAPTAINS[key] or L.CAPTAINS.kosatka} (AI)`
end

-- Tabule se žebříčkem.
L.BOARD_TITLE = "Žebříček"
L.BOARD_WINS = "Výhry"
L.BOARD_COINS = "Mince"
L.BOARD_LOADING = "Žebříček se načítá."
L.BOARD_NOBODY = "Zatím nikdo."
L.BOARD_UNKNOWN = "Hráč"
-- Zelený řádek dole na žebříčku: výsledek hráče, který se dívá (jeho leaderstats).
function L.boardMine(wins: number, coins: number): string
	return `🏆 {L.formatNumber(wins)}    💰 {L.formatNumber(coins)}`
end

-- 1240 → „1 240“.
function L.formatNumber(n: number): string
	local s = tostring(math.floor(n))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	return (string.gsub(out, "^ ", ""))
end

-- Řádek tabule vlevo: „1. Jméno“ (číslo je ve zvláštním sloupci zarovnaném doprava).
-- Prázdné jméno (neznámý účet) → „Hráč“.
function L.boardName(rank: number, name: string): string
	return `{rank}. {if name ~= "" then name else L.BOARD_UNKNOWN}`
end

-- Proč číslo v tabulce není. reason z MathUtils.missingReason: small == 1: číslo jde jen jako 1 × n.
function L.whyMissing(reason: { number: number, small: number, big: number }): string
	local n, small, big = reason.number, reason.small, reason.big
	local why = if small == 1
		then `Jde jen 1 × {n}, a {n} už je mimo tabulku.`
		else `Třeba {small} × {big} by šlo, ale {big} už je mimo tabulku.`
	return `Číslo {n} v násobilce 10 × 10 neexistuje! {why}`
end

-- Tutoriál v první partii (tutorial): vždy jedna krátká věta, nikdy výsledek příkladu.
L.TUT_SIT = "Sedni si ke stolu."
L.TUT_HIDE = "Schovej svoje lodě."
L.TUT_START = "Lodě jsou schované. Klepni na Hrát."
L.TUT_READY = "Lodě jsou schované. Klepni na Hotovo."
L.TUT_PICK_EASY = "Vyber číslo."
L.TUT_PICK = "Klepni na políčko, ukáže příklad."
L.TUT_TYPE = "Spočítej příklad a napiš číslo."
L.TUT_FIRE = "Trefíš všechna místa s tímhle číslem."
L.TUT_ONCE = "Tohle číslo je tu jen jednou."
L.TUT_HIT = "Trefa! Loď pokračuje hned vedle."
L.TUT_AGAIN = "Ukázat, jak se hraje"
L.TUT_CLOSE = "Zavřít nápovědu"

-- „Jeden výstřel, 4 místa!“ (n je 2 až 4, jedno místo má TUT_ONCE).
function L.tutSpots(n: number): string
	return `Jeden výstřel, {L.places(n)}!`
end

return L
