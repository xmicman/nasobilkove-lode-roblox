--!strict
-- Postup hráčů bez Roblox API: drží ho v paměti, ukládá přes úložiště z prostředí (Env)
-- a posílá každému jen jeho souhrn. Ve hře ho napojí ProfileService na DataStore, v testech
-- simulace (tests/sim) na úložiště v paměti, které umí selhat.
-- Když úložiště nejde, hra jede dál: odměny se sčítají do změn (delta) a uložení i načtení
-- se zkouší znovu. Ukládá se vždy přes update, které uložený stav se změnami jen spojí.
local Config = require("./Config")
local Progress = require("./Progress")

local ProfileCore = {}

-- Hráč je pro jádro jen klíč (ve hře Player, v testech tabulka).
export type Player = any

export type Store = {
	get: (key: string) -> any, -- smí vyhodit chybu
	update: (key: string, fn: (old: any) -> any) -> (), -- smí vyhodit chybu
}

export type Env = {
	store: Store?, -- nil: úložiště není (Studio bez přístupu k API)
	key: (player: Player) -> string,
	now: () -> number, -- os.clock
	today: () -> number, -- den v UTC (os.time() // 86400)
	delay: (seconds: number, fn: () -> ()) -> (),
	spawn: (fn: () -> ()) -> (), -- spustí hned, ve hře v novém vlákně (úložiště čeká)
	warn: (message: string) -> (),
	connected: (player: Player) -> boolean,
	send: (player: Player, summary: Progress.Summary) -> (),
	-- Po načtení a po každém povedeném uložení (žebříček): stav, který je v úložišti.
	onSaved: ((player: Player, state: Progress.State) -> ())?,
	-- Po načtení postupu (mereni-hry): fresh = hráč přišel s prázdným postupem.
	onLoaded: ((player: Player, fresh: boolean) -> ())?,
	-- Tutoriál skončil (tutorial): ending "done" / "closed" / "unfinished", origin "new" / "again".
	onTutorialEnd: ((player: Player, ending: string, origin: string) -> ())?,
}

type Entry = {
	state: Progress.State, -- aktuální postup (po načtení spojený s uloženým)
	delta: Progress.State, -- změny od posledního uložení
	loaded: boolean,
	saving: boolean,
	saveAgain: boolean, -- během ukládání přišla další změna nebo žádost
	scheduled: boolean,
	lastRequest: number,
	lastPurchase: number,
	lastSettings: number,
	lastTutorial: number,
	tutorialInMatch: boolean, -- tutoriál běžel, když začala rozehraná partie (jen v paměti)
	player: Player, -- komu postup patří (i po odchodu, kvůli zápisu do žebříčku)
}

local SAVE_ATTEMPTS = 30

export type Core = {
	added: (player: Player) -> (),
	removing: (player: Player) -> (),
	shot: (player: Player, n: number, hit: { string }, hitsBefore: { string }, tableLevel: number) -> Progress.Gain,
	win: (player: Player, tableLevel: number) -> Progress.Gain,
	saveSoon: (player: Player) -> (),
	request: (player: Player) -> (),
	color: (player: Player, action: any, id: any) -> string?,
	settings: (player: Player, raw: any) -> boolean,
	tutorial: (player: Player, data: any) -> boolean,
	matchStarted: (player: Player) -> (),
	matchFinished: (player: Player) -> (),
	saveAll: () -> (),
	inFlight: () -> number,
	state: (player: Player) -> Progress.State?, -- pro testy
}

function ProfileCore.new(env: Env): Core
	local entries: { [Player]: Entry } = {}
	local warned = false
	local inFlight = 0 -- rozběhnutá ukládání, na která čeká vypínání serveru

	-- Jedno upozornění pro vývojáře, dítě nic nevidí.
	local function warnOnce(err: any)
		if not warned then
			warned = true
			env.warn(`[ProfileService] Postup se teď nedá načíst nebo uložit, hraje se dál a zkusí se to znovu: {err}`)
		end
	end

	local function push(player: Player)
		local entry = entries[player]
		if entry and env.connected(player) then
			local summary = Progress.summary(entry.state, env.today())
			-- Klient převezme uložené nastavení, až když je postup načtený.
			summary.loaded = entry.loaded
			env.send(player, summary)
		end
	end

	local function isEmpty(d: Progress.State): boolean
		return d.coins == 0
			and d.wins == 0
			and #d.cards == 0
			and #d.finds == 0
			and d.completedDays == 0
			and #d.dailyShots == 0
			and d.spent == 0
			and #d.colors == 0
			and d.color == nil
			and d.settings == nil
	end

	-- Je co ukládat: změna postupu, nebo jen stavu tutoriálu (ten do isEmpty nepatří, aby první
	-- hra hráče zůstala pro měření „fresh“).
	local function hasChanges(d: Progress.State): boolean
		return not isEmpty(d) or d.tutorial ~= nil
	end

	-- Nový hráč (prázdný uložený postup bez tutoriálu) dostane tutoriál od začátku.
	local function startTutorial(entry: Entry, fresh: boolean)
		if fresh and entry.state.tutorial == nil then
			Progress.tutorialStart(entry.state, entry.delta, "new")
		end
	end

	-- Uloží změny. Jde i před načtením: update je s uloženým stavem jen spojí.
	-- Při chybě se změny vrátí a zkusí se to znovu, i když hráč mezitím odešel.
	local function saveEntry(entry: Entry, key: string, attempt: number)
		local store = env.store
		if not store then
			return
		end
		if entry.saving then
			entry.saveAgain = true
			return
		end
		if not hasChanges(entry.delta) then
			return
		end
		entry.saving = true
		inFlight += 1
		local snapshot = entry.delta
		entry.delta = Progress.new()
		local ok, err = pcall(function()
			store.update(key, function(old: any)
				return Progress.merge(Progress.sanitize(old), snapshot)
			end)
		end)
		entry.saving = false
		inFlight -= 1
		if ok and env.onSaved then
			env.onSaved(entry.player, entry.state)
		end
		if not ok then
			warnOnce(err)
			-- Nic se neztratí: neuložené změny se spojí s tím, co přibylo mezitím.
			entry.delta = Progress.merge(snapshot, entry.delta)
			if attempt < SAVE_ATTEMPTS then
				env.delay(Config.PROFILE_RETRY, function()
					saveEntry(entry, key, attempt + 1)
				end)
			end
			return
		end
		if entry.saveAgain then
			entry.saveAgain = false
			saveEntry(entry, key, 1)
		end
	end

	local function save(player: Player)
		local entry = entries[player]
		if entry then
			saveEntry(entry, env.key(player), 1)
		end
	end

	local function scheduleSave(player: Player)
		local entry = entries[player]
		if not entry or entry.scheduled then
			return
		end
		entry.scheduled = true
		env.delay(Config.PROFILE_SAVE_SECONDS, function()
			if entries[player] == entry then
				entry.scheduled = false
				save(player)
			end
		end)
	end

	-- Načte uložený postup a spojí ho s tím, co hráč mezitím získal. Při chybě zkouší znovu.
	local function load(player: Player)
		local entry = entries[player]
		local store = env.store
		if not entry or not store then
			return
		end
		local ok, data = pcall(function()
			return store.get(env.key(player))
		end)
		if entries[player] ~= entry then
			return
		end
		if not ok then
			warnOnce(data)
			env.delay(Config.PROFILE_RETRY, function()
				load(player)
			end)
			return
		end
		local stored = Progress.sanitize(data)
		entry.state = Progress.merge(stored, entry.delta)
		entry.loaded = true
		startTutorial(entry, isEmpty(stored) and stored.tutorial == nil)
		push(player)
		if env.onLoaded then
			env.onLoaded(player, isEmpty(stored))
		end
		-- Hráč s postupem z dřívějška se do žebříčku dostane hned, ne až po další změně.
		if env.onSaved then
			env.onSaved(player, entry.state)
		end
	end

	local function endTutorial(entry: Entry, ending: string): boolean
		local origin = Progress.tutorialEnd(entry.state, entry.delta, ending)
		if not origin then
			return false
		end
		if env.onTutorialEnd then
			env.onTutorialEnd(entry.player, ending, origin)
		end
		return true
	end

	local core = {} :: Core

	function core.added(player: Player)
		if entries[player] then
			return
		end
		entries[player] = {
			state = Progress.new(),
			delta = Progress.new(),
			loaded = false,
			saving = false,
			saveAgain = false,
			scheduled = false,
			lastRequest = -math.huge,
			lastPurchase = -math.huge,
			lastSettings = -math.huge,
			lastTutorial = -math.huge,
			tutorialInMatch = false,
			player = player,
		}
		if not env.store then
			-- Bez úložiště není co načítat: stav v paměti je celý postup (hráč je vždy nový).
			entries[player].loaded = true
			startTutorial(entries[player], true)
		end
		push(player)
		if not env.store and env.onLoaded then
			env.onLoaded(player, true)
		end
		env.spawn(function()
			load(player)
		end)
	end

	function core.removing(player: Player)
		if not entries[player] then
			return
		end
		save(player)
		entries[player] = nil
	end

	-- Započte výstřel hráče a vrátí, co jím získal.
	function core.shot(player: Player, n: number, hit: { string }, hitsBefore: { string }, tableLevel: number): Progress.Gain
		local entry = entries[player]
		if not entry then
			return Progress.emptyGain()
		end
		local gain = Progress.shot(entry.state, n, hit, hitsBefore, tableLevel, env.today())
		Progress.track(entry.delta, gain, entry.state)
		push(player)
		scheduleSave(player)
		return gain
	end

	-- Započte výhru hráče a vrátí její odměnu.
	function core.win(player: Player, tableLevel: number): Progress.Gain
		local entry = entries[player]
		if not entry then
			return Progress.emptyGain()
		end
		local gain = Progress.win(entry.state, tableLevel)
		Progress.track(entry.delta, gain, entry.state)
		push(player)
		scheduleSave(player)
		return gain
	end

	-- Uložit hned (konec partie).
	function core.saveSoon(player: Player)
		env.spawn(function()
			save(player)
		end)
	end

	-- Klient si smí jen vyžádat svůj stav, žádná data od něj se nečtou.
	function core.request(player: Player)
		local entry = entries[player]
		if not entry then
			return
		end
		local now = env.now()
		if now - entry.lastRequest < Config.ACTION_COOLDOWN then
			return
		end
		entry.lastRequest = now
		push(player)
	end

	-- Nákup ("buy") nebo volba ("choose") barvy moře. Vrátí kód z Progress, nebo nil,
	-- když se požadavek zahodil bez posouzení (četnost, typy, postup ještě není načtený).
	function core.color(player: Player, action: any, id: any): string?
		local entry = entries[player]
		if not entry or (action ~= "buy" and action ~= "choose") or type(id) ~= "string" then
			return nil
		end
		local now = env.now()
		if now - entry.lastRequest < Config.ACTION_COOLDOWN then
			return nil
		end
		if action == "buy" and now - entry.lastPurchase < Config.PURCHASE_COOLDOWN then
			return nil
		end
		entry.lastRequest = now
		-- Před načtením není známý zůstatek ani koupené barvy.
		if not entry.loaded then
			return nil
		end
		local code
		if action == "buy" then
			entry.lastPurchase = now
			code = Progress.buy(entry.state, id)
		else
			code = Progress.choose(entry.state, id)
		end
		if code == "ok" then
			Progress.trackColor(entry.delta, id, action == "buy")
			push(player)
			core.saveSoon(player)
		end
		return code
	end

	-- Změna nastavení od klienta: celé nastavení, nejvýš jednou za SETTINGS_COOLDOWN.
	-- Přijme se i před načtením: jde do delty a po načtení vyhraje nad uloženým.
	function core.settings(player: Player, raw: any): boolean
		local entry = entries[player]
		if not entry then
			return false
		end
		local now = env.now()
		if now - entry.lastSettings < Config.SETTINGS_COOLDOWN then
			return false
		end
		local clean = Progress.settings(raw)
		if not clean then
			return false
		end
		entry.lastSettings = now
		entry.state.settings = clean
		entry.delta.settings = table.clone(clean)
		push(player)
		-- Bez okamžitého zápisu: uloží se do PROFILE_SAVE_SECONDS a vždy při odchodu ze hry.
		scheduleSave(player)
		return true
	end

	-- Hlášení tutoriálu od klienta (tutorial): { kind = "step", step = 1..8 }, { kind = "close" },
	-- { kind = "done" } (jen se splněným posledním krokem) a { kind = "restart" } z Nastavení.
	-- Nejvýš jedno za TUTORIAL.reportCooldown. Partii, mince ani nic jiného nemění.
	function core.tutorial(player: Player, data: any): boolean
		local entry = entries[player]
		if not entry or type(data) ~= "table" or type(data.kind) ~= "string" then
			return false
		end
		local now = env.now()
		if now - entry.lastTutorial < Config.TUTORIAL.reportCooldown then
			return false
		end
		entry.lastTutorial = now
		local changed = false
		if data.kind == "step" then
			changed = Progress.tutorialStep(entry.state, entry.delta, data.step)
		elseif data.kind == "close" then
			changed = endTutorial(entry, "closed")
		elseif data.kind == "done" then
			changed = endTutorial(entry, "done")
		elseif data.kind == "restart" then
			Progress.tutorialStart(entry.state, entry.delta, "again")
			-- Zapnutí z Nastavení platí od další partie: rozehraná ho neukončí.
			entry.tutorialInMatch = false
			changed = true
		end
		if changed then
			push(player)
			scheduleSave(player)
		end
		return changed
	end

	-- Začala partie: zapamatuje se, jestli tutoriál běží (konec této partie ho pak ukončí).
	function core.matchStarted(player: Player)
		local entry = entries[player]
		if entry then
			entry.tutorialInMatch = Progress.tutorialRunning(entry.state)
		end
	end

	-- Partie dohraná (ne odchod): tutoriál, který s ní začal a pořád běží, skončí jako nedokončený.
	function core.matchFinished(player: Player)
		local entry = entries[player]
		if entry and entry.tutorialInMatch then
			entry.tutorialInMatch = false
			if endTutorial(entry, "unfinished") then
				push(player)
				scheduleSave(player)
			end
		end
	end

	-- Vypínání serveru: uložit všechny.
	function core.saveAll()
		for player in entries do
			env.spawn(function()
				save(player)
			end)
		end
	end

	function core.inFlight(): number
		return inFlight
	end

	function core.state(player: Player): Progress.State?
		local entry = entries[player]
		return if entry then entry.state else nil
	end

	return core
end

return ProfileCore
