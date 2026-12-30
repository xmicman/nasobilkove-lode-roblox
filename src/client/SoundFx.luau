--!strict
-- Zvuky hry na klientovi. Hrají ve SoundService lokálního hráče, ostatní hráči je neslyší.
-- Id a výška jsou v Config.SOUNDS. Zvuk s prázdným id se tiše přeskočí, dokud se nenahraje vlastní.
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SoundPlan = require(Shared:WaitForChild("SoundPlan"))

type Fields = {
	folder: Folder,
	templates: { [string]: Sound },
	playing: { [string]: { Sound } },
	enabled: boolean,
}

local SoundFx = {}
SoundFx.__index = SoundFx

export type SoundFx = typeof(setmetatable({} :: Fields, SoundFx))

function SoundFx.new(): SoundFx
	local folder = Instance.new("Folder")
	folder.Name = "NasobilkoveLodeZvuky"
	folder.Parent = SoundService
	local templates: { [string]: Sound } = {}
	for key, entry in Config.SOUNDS :: any do
		if SoundPlan.has(key) then
			local sound = Instance.new("Sound")
			sound.Name = key
			sound.SoundId = entry.id
			sound.PlaybackSpeed = entry.speed
			sound.Volume = Config.SOUND_VOLUME
			sound.Parent = folder
			templates[key] = sound
		end
	end
	local self: Fields = { folder = folder, templates = templates, playing = {}, enabled = true }
	return setmetatable(self, SoundFx)
end

-- Přehraje zvuk, pokud je zapnutý, má soubor a stejných zrovna nehraje moc.
function SoundFx.play(self: SoundFx, key: string)
	local template = self.templates[key]
	if not self.enabled or not template then
		return
	end
	local list = self.playing[key] or {}
	self.playing[key] = list
	if not SoundPlan.allow(#list) then
		return
	end
	local sound = template:Clone()
	sound.Parent = self.folder
	table.insert(list, sound)
	local function done()
		local i = table.find(list, sound)
		if i then
			table.remove(list, i)
		end
		sound:Destroy()
	end
	sound.Ended:Once(done)
	sound.Stopped:Once(done)
	sound:Play()
	-- Pojistka, kdyby se soubor nenačetl a Ended nepřišlo.
	task.delay(10, function()
		if sound.Parent then
			done()
		end
	end)
end

function SoundFx.stopAll(self: SoundFx)
	for _, list in self.playing do
		for _, sound in table.clone(list) do
			sound:Stop()
		end
	end
end

function SoundFx.setEnabled(self: SoundFx, on: boolean)
	self.enabled = on
	if not on then
		self:stopAll()
	end
end

function SoundFx.destroy(self: SoundFx)
	self:stopAll()
	self.folder:Destroy()
	self.playing = {}
	self.templates = {}
end

return SoundFx
