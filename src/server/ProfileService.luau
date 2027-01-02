--!strict
-- Napojení postupu hráčů (Shared/ProfileCore) na Roblox: DataStore, RemoteEventy a hráče.
-- Logika je v ProfileCore, aby šla testovat v simulaci (tests/sim).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Progress = require(Shared:WaitForChild("Progress"))
local ProfileCore = require(Shared:WaitForChild("ProfileCore"))
local LeaderboardService = require(script.Parent.LeaderboardService)
local MeasureService = require(script.Parent.MeasureService)

local ProfileService = {}

local core: ProfileCore.Core? = nil

local function remoteIn(folder: Instance, name: string): RemoteEvent
	local found = folder:FindFirstChild(name)
	if found and found:IsA("RemoteEvent") then
		return found
	end
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = folder
	return event
end

function ProfileService.shot(player: Player, n: number, hit: { string }, hitsBefore: { string }, tableLevel: number): Progress.Gain
	return if core then core.shot(player, n, hit, hitsBefore, tableLevel) else Progress.emptyGain()
end

function ProfileService.win(player: Player, tableLevel: number): Progress.Gain
	return if core then core.win(player, tableLevel) else Progress.emptyGain()
end

function ProfileService.saveSoon(player: Player)
	if core then
		core.saveSoon(player)
	end
end

-- Začátek a konec dohrané partie (tutoriál skončí s první dohranou partií, která s ním začala).
function ProfileService.matchStarted(player: Player)
	if core then
		core.matchStarted(player)
	end
end

function ProfileService.matchFinished(player: Player)
	if core then
		core.matchFinished(player)
	end
end

function ProfileService.start()
	if core then
		return
	end

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		local folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		remotes = folder
	end
	local progressEvent = remoteIn(remotes :: Instance, "Progress")
	local request = remoteIn(remotes :: Instance, "ProgressRequest")

	-- Úložiště: DataStore, nebo nic, když ve Studiu chybí přístup k API.
	local store: ProfileCore.Store? = nil
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.PROFILE_STORE)
	end)
	local startWarning: string? = nil
	if ok then
		local ds = result :: DataStore
		store = {
			get = function(key: string): any
				return ds:GetAsync(key)
			end,
			update = function(key: string, fn: (any) -> any)
				ds:UpdateAsync(key, fn)
			end,
		}
	else
		startWarning = tostring(result)
	end

	local c = ProfileCore.new({
		store = store,
		key = function(player: Player): string
			return `u{player.UserId}`
		end,
		now = os.clock,
		today = function(): number
			return os.time() // 86400
		end,
		delay = function(seconds: number, fn: () -> ())
			task.delay(seconds, fn)
		end,
		spawn = function(fn: () -> ())
			task.spawn(fn)
		end,
		warn = function(message: string)
			warn(message)
		end,
		connected = function(player: Player): boolean
			return player.Parent == Players
		end,
		send = function(player: Player, summary: Progress.Summary)
			progressEvent:FireClient(player, summary)
			LeaderboardService.stats(player, summary.wins, summary.earned)
		end,
		onSaved = function(player: Player, state: Progress.State)
			LeaderboardService.saved(player.UserId, state.wins, state.coins)
		end,
		-- Měření: příchod, trychtýř první hry jen u hráče s prázdným postupem.
		onLoaded = function(player: Player, fresh: boolean)
			MeasureService.get().joined(player, fresh)
		end,
		onTutorialEnd = function(player: Player, ending: string, origin: string)
			MeasureService.get().tutorial(player, ending, origin)
		end,
	})
	core = c
	if startWarning then
		warn(`[ProfileService] Úložiště postupu není k dispozici, hraje se bez ukládání: {startWarning}`)
	end

	-- Bez dat: klient si žádá svůj stav. "settings": změna nastavení. "album": otevření alba pro měření
	-- (četnost hlídá Measure). "tutorial": hlášení tutoriálu. Jinak nákup nebo volba barvy.
	-- Vše se ověří v ProfileCore (typy, povolené hodnoty, četnost).
	request.OnServerEvent:Connect(function(player: Player, action: any, data: any)
		if action == nil then
			c.request(player)
		elseif action == "album" then
			MeasureService.get().album(player)
		elseif action == "settings" then
			c.settings(player, data)
		elseif action == "tutorial" then
			c.tutorial(player, data)
		else
			c.color(player, action, data)
		end
	end)
	Players.PlayerAdded:Connect(c.added)
	Players.PlayerRemoving:Connect(c.removing)
	for _, player in Players:GetPlayers() do
		c.added(player)
	end

	-- Vypínání: uložit všechny (i ty, kteří právě odešli) a čekat nejdéle Config.PROFILE_CLOSE_SECONDS.
	game:BindToClose(function()
		c.shutdown(function(seconds: number)
			task.wait(seconds)
		end)
	end)
end

return ProfileService
