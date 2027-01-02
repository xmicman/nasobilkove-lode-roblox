--!strict
-- Postup hráče: mince, výhry, karty, objevy, denní úkol a barvy moře. Čisté funkce bez hodin a Roblox API,
-- den dostávají zvenku (os.time() // 86400). Ukládání a posílání řeší server (ProfileService).
local Config = require("./Config")
local MathUtils = require("./MathUtils")
local Rewards = require("./Rewards")

local Progress = {}

export type State = {
	version: number,
	coins: number, -- mince získané celkem (žebříček); k utrácení je coins - spent
	spent: number, -- mince utracené celkem
	colors: { string }, -- koupené barvy moře (bez modré, ta je zdarma)
	color: string?, -- zvolená barva; nil = modrá (v deltě: hráč nic nezvolil)
	wins: number,
	cards: { number }, -- čísla s kartou, seřazená
	finds: { string }, -- objevy
	day: number, -- den v UTC, ke kterému patří dailyShots a dailyDone
	dailyShots: { number }, -- různá čísla dnešní řady
	dailyDone: boolean,
	completedDays: number,
	settings: Settings?, -- nastavení; nil = výchozí (v deltě: hráč nic nezměnil)
	-- Tutoriál (tutorial): nil = hráč ho nemá (v deltě: beze změny), "new" běží u nového hráče,
	-- "again" běží po zapnutí z Nastavení, "off" skončil. tutorialSteps: bity splněných kroků.
	tutorial: string?,
	tutorialSteps: number,
}

export type Settings = {
	effects: string, -- "all" | "fewer"
	view: string, -- "grid" | "table"
	language: string, -- "auto" | "cs" | "en" (auto: hráč ještě nevolil)
	music: string, -- "on" | "off" (hudba)
}

-- Co hráč získal jedním výstřelem, výhrou nebo za celou partii.
export type Gain = {
	coins: number,
	cards: { number },
	finds: { string },
	daily: number?, -- mince za splněný denní úkol
	win: boolean,
	-- Karty a objevy zapsané před načtením postupu (ukladani-postupu): jdou do změn k uložení,
	-- ale neohlásí se, protože server neví, jestli je hráč už nemá. Klientovi se neposílají.
	quiet: { cards: { number }, finds: { string } }?,
}

-- Souhrn pro klienta: jen to, co potřebuje album.
export type Summary = {
	coins: number, -- k utrácení
	earned: number, -- získané celkem
	colors: { string }, -- koupené barvy včetně modré, v pořadí nabídky
	color: string, -- zvolená barva
	wins: number,
	cards: { number },
	finds: { string },
	completedDays: number,
	dailyRow: number,
	dailyCount: number,
	dailyNeeded: number,
	dailyDone: boolean,
	settings: Settings,
	tutorial: boolean, -- tutoriál běží
	tutorialSteps: number, -- splněné kroky tutoriálu (bity)
	loaded: boolean?, -- doplní ProfileCore: postup je načtený z úložiště
}

Progress.FINDS = { "zrcadlo", "ctverec", "trojice", "prouzek", "soused", "dvojity_zasah" }
Progress.VERSION = 1
local MAX_COINS = 1e12

-- Pole uloženého postupu, kterým tato verze rozumí. Ostatní zapsal novější server a zápis je zachová.
Progress.FIELDS = {
	"version",
	"coins",
	"spent",
	"colors",
	"color",
	"wins",
	"cards",
	"finds",
	"day",
	"dailyShots",
	"dailyDone",
	"completedDays",
	"settings",
	"tutorial",
	"tutorialSteps",
}

function Progress.new(): State
	return {
		version = Progress.VERSION,
		coins = 0,
		spent = 0,
		colors = {},
		color = nil,
		wins = 0,
		cards = {},
		finds = {},
		day = 0,
		dailyShots = {},
		dailyDone = false,
		completedDays = 0,
		settings = nil,
		tutorial = nil,
		tutorialSteps = 0,
	}
end

local SETTING_VALUES: { [string]: { any } } = {
	effects = { "all", "fewer" },
	view = { "grid", "table" },
	language = { "auto", "cs", "en" },
	music = { "on", "off" },
}

function Progress.defaultSettings(): Settings
	local d = Config.SETTINGS_DEFAULT
	return { effects = d.effects, view = d.view, language = d.language, music = d.music }
end

-- Ověří nastavení od klienta nebo z úložiště: tabulka s klíči effects a view, volitelně language
-- a music (starší uložení je nemá, doplní se „auto“ a „on“), vše s povolenými hodnotami. Cokoli jiného vrátí nil.
function Progress.settings(raw: any): Settings?
	if type(raw) ~= "table" then
		return nil
	end
	local count = 0
	for key, value in raw do
		local allowed = if type(key) == "string" then SETTING_VALUES[key] else nil
		if not allowed or not table.find(allowed, value) then
			return nil
		end
		count += 1
	end
	local optional = (if raw.language == nil then 0 else 1) + (if raw.music == nil then 0 else 1)
	if raw.effects == nil or raw.view == nil or count ~= 2 + optional then
		return nil
	end
	local d = Config.SETTINGS_DEFAULT
	return { effects = raw.effects, view = raw.view, language = raw.language or d.language, music = raw.music or d.music }
end

-- ---------- Tutoriál ----------

local TUTORIAL_STATES = { "new", "again", "off" }
local TUTORIAL_ALL = 2 ^ #Config.TUTORIAL.steps - 1

-- Bity splněných kroků od klienta nebo z úložiště: celé číslo 0 až 2^8 - 1, jinak nil.
function Progress.tutorialSteps(raw: any): number?
	if type(raw) ~= "number" or raw ~= raw or raw ~= math.floor(raw) or raw < 0 or raw > TUTORIAL_ALL then
		return nil
	end
	return raw
end

function Progress.tutorialRunning(p: State): boolean
	return p.tutorial == "new" or p.tutorial == "again"
end

-- Zapíše stav tutoriálu do stavu i do delty (ukládají se spolu).
local function setTutorial(p: State, delta: State, value: string, steps: number)
	p.tutorial, p.tutorialSteps = value, steps
	delta.tutorial, delta.tutorialSteps = value, steps
end

-- Nový hráč (prázdný uložený postup): tutoriál běží od začátku.
function Progress.tutorialStart(p: State, delta: State, origin: string)
	setTutorial(p, delta, origin, 0)
end

-- Splněný krok step (1 až 8). Vrátí true, když se stav změnil.
function Progress.tutorialStep(p: State, delta: State, step: any): boolean
	local n = #Config.TUTORIAL.steps
	if not Progress.tutorialRunning(p) or type(step) ~= "number" or step ~= math.floor(step) or step < 1 or step > n then
		return false
	end
	local b = 2 ^ (step - 1)
	if (p.tutorialSteps // b) % 2 == 1 then
		return false
	end
	setTutorial(p, delta, p.tutorial :: string, p.tutorialSteps + b)
	return true
end

-- Ukončí běžící tutoriál. ending: "done" (jen se splněným posledním krokem), "closed", "unfinished".
-- Vrátí, odkud se spustil ("new" / "again"), nebo nil, když se nic neukončilo.
function Progress.tutorialEnd(p: State, delta: State, ending: string): string?
	if not Progress.tutorialRunning(p) then
		return nil
	end
	local last = 2 ^ (#Config.TUTORIAL.steps - 1)
	if ending == "done" and (p.tutorialSteps // last) % 2 ~= 1 then
		return nil
	end
	local origin = p.tutorial :: string
	setTutorial(p, delta, "off", p.tutorialSteps)
	return origin
end

function Progress.emptyGain(): Gain
	return { coins = 0, cards = {}, finds = {}, daily = nil, win = false }
end

local function insertSorted(list: { number }, n: number)
	table.insert(list, n)
	table.sort(list)
end

-- Nový den smaže rozdělaný denní úkol. Splněné dny zůstávají.
local function rollDay(p: State, day: number)
	if p.day ~= day then
		p.day = day
		p.dailyShots = {}
		p.dailyDone = false
	end
end

-- Započte jeden výstřel hráče číslem n. hit: zasažená políčka, hitsBefore: jeho zásahy předtím.
-- known = false: postup hráče ještě není načtený (ukladani-postupu). Nové karty a objevy se pak
-- zapíšou jen do gain.quiet (neohlásí se) a denní úkol se nevyhodnotí, číslo dne se jen zapamatuje.
-- Úkol dokončí a odmění až spojení s uloženým stavem (Progress.merge).
function Progress.shot(
	p: State,
	n: number,
	hit: { string },
	hitsBefore: { string },
	tableLevel: number,
	day: number,
	known: boolean?
): Gain
	local gain = Progress.emptyGain()
	local announce = known ~= false
	local cards, finds = gain.cards, gain.finds
	if not announce then
		local quiet = { cards = {}, finds = {} }
		gain.quiet = quiet
		cards, finds = quiet.cards, quiet.finds
	end
	gain.coins = Rewards.coins(#hit, false, tableLevel)
	if #hit > 0 and not table.find(p.cards, n) then
		insertSorted(p.cards, n)
		table.insert(cards, n)
	end
	for _, find in Rewards.finds(n, hit, hitsBefore) do
		if not table.find(p.finds, find) then
			table.insert(p.finds, find)
			table.insert(finds, find)
		end
	end
	rollDay(p, day)
	if not p.dailyDone and Rewards.countsForDaily(n, Rewards.dailyRow(day)) and not table.find(p.dailyShots, n) then
		if not announce then
			if #p.dailyShots < Config.DAILY_SHOTS then
				table.insert(p.dailyShots, n)
			end
		else
			table.insert(p.dailyShots, n)
		end
		if announce and #p.dailyShots >= Config.DAILY_SHOTS then
			p.dailyDone = true
			p.completedDays += 1
			gain.daily = Rewards.dailyCoins(p.completedDays)
		end
	end
	p.coins += gain.coins + (gain.daily or 0)
	return gain
end

-- Výhra hráče na stole tableLevel.
function Progress.win(p: State, tableLevel: number): Gain
	local gain = Progress.emptyGain()
	gain.coins = Rewards.coins(0, true, tableLevel)
	gain.win = true
	p.coins += gain.coins
	p.wins += 1
	return gain
end

-- Sečte dva zisky (souhrn partie).
function Progress.addGain(total: Gain, g: Gain): Gain
	total.coins += g.coins
	for _, n in g.cards do
		if not table.find(total.cards, n) then
			table.insert(total.cards, n)
		end
	end
	for _, f in g.finds do
		if not table.find(total.finds, f) then
			table.insert(total.finds, f)
		end
	end
	if g.daily then
		total.daily = (total.daily or 0) + g.daily
	end
	total.win = total.win or g.win
	return total
end

-- Zapíše zisk do změn od posledního uložení. state je aktuální stav po zisku (kvůli dennímu úkolu).
-- dailyDone v deltě znamená „odměnu za dnešek nese tato delta“. Úkol dokončený až spojením
-- s uloženým stavem ji nenese, takže ho spojení při uložení dokončí a odmění samo, nejvýš jednou.
function Progress.track(delta: State, g: Gain, state: State)
	delta.coins += g.coins + (g.daily or 0)
	if g.win then
		delta.wins += 1
	end
	local quiet = g.quiet
	for _, list in { g.cards, if quiet then quiet.cards else {} } do
		for _, n in list do
			if not table.find(delta.cards, n) then
				insertSorted(delta.cards, n)
			end
		end
	end
	for _, list in { g.finds, if quiet then quiet.finds else {} } do
		for _, f in list do
			if not table.find(delta.finds, f) then
				table.insert(delta.finds, f)
			end
		end
	end
	if delta.day ~= state.day then
		delta.dailyDone = false
	end
	if g.daily then
		delta.completedDays += 1
		delta.dailyDone = true
	end
	delta.day = state.day
	delta.dailyShots = table.clone(state.dailyShots)
end

-- Spojí uložený stav se změnami: mince, výhry a dny se sečtou, karty a objevy sjednotí,
-- u denního úkolu platí novější den. Nikdy nic neubere.
function Progress.merge(saved: State, delta: State): State
	local out = Progress.sanitize(saved)
	out.coins = math.min(out.coins + delta.coins, MAX_COINS)
	out.spent = math.min(out.spent + delta.spent, MAX_COINS)
	for _, id in delta.colors do
		if not table.find(out.colors, id) then
			table.insert(out.colors, id)
		end
	end
	if delta.color then
		out.color = delta.color
	end
	-- Nastavení: vyhrává poslední změna.
	if delta.settings then
		out.settings = table.clone(delta.settings)
	end
	-- Tutoriál: stav a kroky se mění spolu, vyhrává poslední změna.
	if delta.tutorial then
		out.tutorial = delta.tutorial
		out.tutorialSteps = delta.tutorialSteps
	end
	out.wins += delta.wins
	out.completedDays += delta.completedDays
	for _, n in delta.cards do
		if not table.find(out.cards, n) then
			insertSorted(out.cards, n)
		end
	end
	for _, f in delta.finds do
		if not table.find(out.finds, f) then
			table.insert(out.finds, f)
		end
	end
	if delta.day > out.day then
		out.day = delta.day
		out.dailyShots = table.clone(delta.dailyShots)
		out.dailyDone = delta.dailyDone
	elseif delta.day == out.day and delta.day > 0 then
		local wasDone = out.dailyDone or delta.dailyDone
		for _, n in delta.dailyShots do
			if not table.find(out.dailyShots, n) and #out.dailyShots < Config.DAILY_SHOTS then
				table.insert(out.dailyShots, n)
			end
		end
		out.dailyDone = wasDone
	end
	-- Úkol se dokončil až spojením (část čísel byla uložená, část ne, nebo čísla přišla před načtením
	-- postupu): odměna se dá teď, jednou.
	if delta.day > 0 and out.day == delta.day and not out.dailyDone and #out.dailyShots >= Config.DAILY_SHOTS then
		out.dailyDone = true
		out.completedDays += 1
		out.coins = math.min(out.coins + Rewards.dailyCoins(out.completedDays), MAX_COINS)
	end
	return out
end

local function count(v: any): number
	if type(v) ~= "number" or v ~= v then
		return 0
	end
	return math.clamp(math.floor(v), 0, MAX_COINS)
end

-- Zápis do úložiště: ke spojenému stavu přidá pole z uložených dat raw, kterým tato verze nerozumí
-- (zapsal je novější server), a nechá vyšší z obou verzí. Z neznámých polí nic nečte.
function Progress.keepUnknown(merged: State, raw: any): any
	local out: any = merged
	if type(raw) ~= "table" then
		return out
	end
	for key, value in raw do
		if not table.find(Progress.FIELDS, key) then
			out[key] = value
		end
	end
	local stored = raw.version
	if type(stored) == "number" and stored == stored and stored > out.version and stored == math.floor(stored) then
		out.version = stored
	end
	return out
end

-- ---------- Barvy moře ----------

-- Cena barvy, nebo nil pro neznámou barvu (i jiný typ než řetězec).
function Progress.price(id: any): number?
	if type(id) ~= "string" then
		return nil
	end
	for _, c in Config.SEA_COLORS do
		if c.id == id then
			return c.price
		end
	end
	return nil
end

-- Mince k utrácení.
function Progress.balance(p: State): number
	return math.max(0, p.coins - p.spent)
end

function Progress.owns(p: State, id: any): boolean
	local price = Progress.price(id)
	return price ~= nil and (price == 0 or table.find(p.colors, id) ~= nil)
end

-- Koupí barvu id a hned ji zvolí. Vrátí "ok", "unknown", "owned", nebo "too_poor".
function Progress.buy(p: State, id: any): string
	local price = Progress.price(id)
	if not price then
		return "unknown"
	elseif Progress.owns(p, id) then
		return "owned"
	elseif Progress.balance(p) < price then
		return "too_poor"
	end
	p.spent += price
	table.insert(p.colors, id)
	p.color = id
	return "ok"
end

-- Zvolí koupenou barvu. Vrátí "ok", "unknown", nebo "not_owned".
function Progress.choose(p: State, id: any): string
	if not Progress.price(id) then
		return "unknown"
	elseif not Progress.owns(p, id) then
		return "not_owned"
	end
	p.color = if id == "modre" then nil else id
	return "ok"
end

-- Zapíše povedený nákup nebo volbu do změn od posledního uložení (bez kontrol, ty už proběhly).
function Progress.trackColor(delta: State, id: string, bought: boolean)
	if bought then
		delta.spent += Progress.price(id) or 0
		if not table.find(delta.colors, id) then
			table.insert(delta.colors, id)
		end
	end
	delta.color = id
end

-- Z načtených dat (cokoli) udělá platný stav. Neznámé věci zahodí.
function Progress.sanitize(raw: any): State
	local p = Progress.new()
	if type(raw) ~= "table" then
		return p
	end
	p.coins = count(raw.coins)
	p.spent = count(raw.spent)
	if type(raw.colors) == "table" then
		for _, id in raw.colors do
			if Progress.price(id) and id ~= "modre" and not table.find(p.colors, id) then
				table.insert(p.colors, id)
			end
		end
	end
	if Progress.owns(p, raw.color) and raw.color ~= "modre" then
		p.color = raw.color
	end
	p.settings = Progress.settings(raw.settings)
	if table.find(TUTORIAL_STATES, raw.tutorial) then
		p.tutorial = raw.tutorial
		p.tutorialSteps = Progress.tutorialSteps(raw.tutorialSteps) or 0
	end
	p.wins = count(raw.wins)
	p.completedDays = count(raw.completedDays)
	p.day = count(raw.day)
	p.dailyDone = raw.dailyDone == true
	if type(raw.cards) == "table" then
		for _, n in raw.cards do
			if type(n) == "number" and #MathUtils.cellsFor(n) > 0 and n == math.floor(n) and not table.find(p.cards, n) then
				insertSorted(p.cards, n)
			end
		end
	end
	if type(raw.finds) == "table" then
		for _, f in raw.finds do
			if type(f) == "string" and table.find(Progress.FINDS, f) and not table.find(p.finds, f) then
				table.insert(p.finds, f)
			end
		end
	end
	if type(raw.dailyShots) == "table" then
		for _, n in raw.dailyShots do
			if type(n) == "number" and n == math.floor(n) and not table.find(p.dailyShots, n) and #p.dailyShots < Config.DAILY_SHOTS then
				table.insert(p.dailyShots, n)
			end
		end
	end
	return p
end

-- Co uvidí klient v albu, pro den day.
function Progress.summary(p: State, day: number): Summary
	local today = p.day == day
	local colors = {}
	for _, c in Config.SEA_COLORS do
		if Progress.owns(p, c.id) then
			table.insert(colors, c.id)
		end
	end
	return {
		coins = Progress.balance(p),
		earned = p.coins,
		colors = colors,
		color = p.color or "modre",
		wins = p.wins,
		cards = table.clone(p.cards),
		finds = table.clone(p.finds),
		completedDays = p.completedDays,
		dailyRow = Rewards.dailyRow(day),
		dailyCount = if today then #p.dailyShots else 0,
		dailyNeeded = Config.DAILY_SHOTS,
		dailyDone = today and p.dailyDone,
		settings = if p.settings then table.clone(p.settings) else Progress.defaultSettings(),
		tutorial = p.tutorial == "new" or p.tutorial == "again",
		tutorialSteps = p.tutorialSteps,
	}
end

return Progress
