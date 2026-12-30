--!strict
-- Postup hráčů: drží ho v paměti, ukládá do DataStore a posílá každému jen jeho souhrn.
-- Pravidla jsou v Shared/Progress. Když úložiště nejde (Studio bez přístupu k API, výpadek),
-- hra jede dál: odměny se sčítají do změn (delta) a uložení i načtení se zkouší znovu.
-- Uložení vždy přes UpdateAsync, které uložený stav se změnami jen spojí, nikdy nepřepíše.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Progress = require(Shared:WaitForChild("Progress"))

local ProfileService = {}

type Entry = {
	state: Progress.State, -- aktuální postup (po načtení spojený s uloženým)
	delta: Progress.State, -- změny od posledního uložení
	loaded: boolean,
	saving: boolean,
	saveAgain: boolean, -- během ukládání přišla další změna nebo žádost
	scheduled: boolean,
	lastRequest: number,
}

local entries: { [Player]: Entry } = {}
local store: DataStore? = nil
local warned = false
local started = false
local progressEvent: RemoteEvent

local function today(): number
	return os.time() // 86400
end

local function keyOf(player: Player): string
	return `u{player.UserId}`
end

-- Jedno upozornění pro vývojáře, dítě nic nevidí.
local function warnOnce(err: any)
	if not warned then
		warned = true
		warn(`[ProfileService] Postup se teď nedá načíst nebo uložit, hraje se dál a zkusí se to znovu: {err}`)
	end
end

local function push(player: Player)
	local entry = entries[player]
	if entry and player.Parent == Players then
		progressEvent:FireClient(player, Progress.summary(entry.state, today()))
	end
end

local save: (player: Player) -> ()

local function scheduleSave(player: Player)
	local entry = entries[player]
	if not entry or entry.scheduled then
		return
	end
	entry.scheduled = true
	task.delay(Config.PROFILE_SAVE_SECONDS, function()
		if entries[player] == entry then
			entry.scheduled = false
			save(player)
		end
	end)
end

local function isEmpty(d: Progress.State): boolean
	return d.coins == 0 and d.wins == 0 and #d.cards == 0 and #d.finds == 0 and d.completedDays == 0 and #d.dailyShots == 0
end

-- Uloží změny. Jde i před načtením: UpdateAsync je s uloženým stavem jen spojí.
-- Při chybě se změny vrátí a zkusí se to znovu, i když hráč mezitím odešel (nejvýš SAVE_ATTEMPTS krát).
local SAVE_ATTEMPTS = 30
local inFlight = 0 -- rozběhnutá ukládání, na která čeká vypínání serveru
local function saveEntry(entry: Entry, key: string, attempt: number)
	local ds = store
	if not ds then
		return
	end
	if entry.saving then
		entry.saveAgain = true
		return
	end
	if isEmpty(entry.delta) then
		return
	end
	entry.saving = true
	inFlight += 1
	local snapshot = entry.delta
	entry.delta = Progress.new()
	local ok, err = pcall(function()
		ds:UpdateAsync(key, function(old: any)
			return Progress.merge(Progress.sanitize(old), snapshot)
		end)
	end)
	entry.saving = false
	inFlight -= 1
	if not ok then
		warnOnce(err)
		-- Nic se neztratí: neuložené změny se spojí s tím, co přibylo mezitím.
		entry.delta = Progress.merge(snapshot, entry.delta)
		if attempt < SAVE_ATTEMPTS then
			task.delay(Config.PROFILE_RETRY, function()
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

save = function(player: Player)
	local entry = entries[player]
	if entry then
		saveEntry(entry, keyOf(player), 1)
	end
end

-- Načte uložený postup a spojí ho s tím, co hráč mezitím získal. Při chybě zkouší znovu.
local function load(player: Player)
	local entry = entries[player]
	local ds = store
	if not entry or not ds then
		return
	end
	local ok, data = pcall(function()
		return ds:GetAsync(keyOf(player))
	end)
	if entries[player] ~= entry then
		return
	end
	if not ok then
		warnOnce(data)
		task.delay(Config.PROFILE_RETRY, function()
			load(player)
		end)
		return
	end
	entry.state = Progress.merge(Progress.sanitize(data), entry.delta)
	entry.loaded = true
	push(player)
end

local function onPlayerAdded(player: Player)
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
	}
	push(player)
	task.spawn(load, player)
end

local function onPlayerRemoving(player: Player)
	local entry = entries[player]
	if not entry then
		return
	end
	save(player)
	entries[player] = nil
end

-- Započte výstřel hráče a vrátí, co jím získal.
function ProfileService.shot(player: Player, n: number, hit: { string }, hitsBefore: { string }, tableLevel: number): Progress.Gain
	local entry = entries[player]
	if not entry then
		return Progress.emptyGain()
	end
	local gain = Progress.shot(entry.state, n, hit, hitsBefore, tableLevel, today())
	Progress.track(entry.delta, gain, entry.state)
	push(player)
	scheduleSave(player)
	return gain
end

-- Započte výhru hráče a vrátí její odměnu.
function ProfileService.win(player: Player, tableLevel: number): Progress.Gain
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

-- Uložit hned (konec partie). Neblokuje.
function ProfileService.saveSoon(player: Player)
	task.spawn(save, player)
end

function ProfileService.start()
	if started then
		return
	end
	started = true

	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.PROFILE_STORE)
	end)
	if ok then
		store = result
	else
		warnOnce(result)
	end

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		local folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		remotes = folder
	end
	local function remote(name: string): RemoteEvent
		local found = (remotes :: Instance):FindFirstChild(name)
		if found and found:IsA("RemoteEvent") then
			return found
		end
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = remotes
		return event
	end
	progressEvent = remote("Progress")
	local request = remote("ProgressRequest")

	-- Klient si smí jen vyžádat svůj stav, žádná data od něj se nečtou.
	request.OnServerEvent:Connect(function(player: Player)
		local entry = entries[player]
		if not entry then
			return
		end
		local now = os.clock()
		if now - entry.lastRequest < Config.ACTION_COOLDOWN then
			return
		end
		entry.lastRequest = now
		push(player)
	end)

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	game:BindToClose(function()
		for player in entries do
			task.spawn(save, player)
		end
		task.wait()
		local deadline = os.clock() + 25
		while inFlight > 0 and os.clock() < deadline do
			task.wait(0.2)
		end
	end)
end

return ProfileService
