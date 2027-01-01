--!strict
-- Hudba na klientovi (hudba): dvě skladby ve smyčce přes AudioPlayer a Wire do AudioDeviceOutput.
-- Co a jak nahlas hrát, rozhoduje MusicPlan. Skladba s prázdným id v Config.MUSIC se nevytvoří.
-- Hudbu slyší jen tento hráč, server o ní nic neví.
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MusicPlan = require(Shared:WaitForChild("MusicPlan"))

type Track = { player: AudioPlayer, tween: Tween?, target: number }

type Fields = {
	folder: Folder,
	tracks: { [string]: Track },
	warned: boolean,
	onWinEnded: () -> (), -- vítězná písnička dohrála (Main.client vrátí hudbu stolu)
}

local Music = {}
Music.__index = Music

export type Music = typeof(setmetatable({} :: Fields, Music))

function Music.new(): Music
	local folder = Instance.new("Folder")
	folder.Name = "NasobilkoveLodeHudba"
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "Vystup"
	output.Parent = folder
	local tracks: { [string]: Track } = {}
	local self: Fields = { folder = folder, tracks = tracks, warned = false, onWinEnded = function() end }
	for _, key in { "bay", "table", "win" } do
		local id = (Config.MUSIC :: any)[key]
		if type(id) == "string" and id ~= "" then
			local player = Instance.new("AudioPlayer")
			player.Name = key
			player.Asset = "rbxassetid://" .. id
			player.Looping = key ~= "win" -- vítězná písnička jednou
			player.Volume = 0
			player.Parent = folder
			local wire = Instance.new("Wire")
			wire.SourceInstance = player
			wire.TargetInstance = output
			wire.Parent = player
			tracks[key] = { player = player, tween = nil, target = 0 }
			if key == "win" then
				player.Ended:Connect(function()
					self.onWinEnded()
				end)
			end
		end
	end
	folder.Parent = SoundService
	return setmetatable(self, Music)
end

-- Plynule na hlasitosti podle MusicPlan. Skladba na nule se zastaví, nová se spustí.
function Music.apply(self: Music, target: MusicPlan.Target)
	local volumes = MusicPlan.volumes(target)
	for key, track in self.tracks do
		local volume = volumes[key] or 0
		if volume ~= track.target then
			track.target = volume
			if track.tween then
				track.tween:Cancel()
			end
			if volume > 0 and not track.player.IsPlaying then
				if key == "win" then
					track.player.TimePosition = 0
				end
				local ok, err = pcall(function()
					track.player:Play()
				end)
				if not ok and not self.warned then
					self.warned = true
					warn(`[Music] Skladbu se nepodařilo pustit: {err}`)
				end
			end
			local tween = TweenService:Create(track.player, TweenInfo.new(Config.MUSIC.fade), { Volume = volume })
			track.tween = tween
			tween.Completed:Connect(function(state: Enum.PlaybackState)
				if state == Enum.PlaybackState.Completed and track.target == 0 then
					track.player:Stop()
				end
			end)
			tween:Play()
		end
	end
end

return Music
