--!strict
-- Pravidla přehrávání zvuků bez Roblox API, testuje se v Lune.
local Config = require("./Config")

local SoundPlan = {}

-- Smí zaznít další stejný zvuk, když jich už `playing` hraje?
function SoundPlan.allow(playing: number): boolean
	return playing < Config.SOUND_MAX_SAME
end

-- Má zvuk nastavený soubor? Prázdné id se přeskočí.
function SoundPlan.has(key: string): boolean
	local entry = (Config.SOUNDS :: any)[key]
	return entry ~= nil and type(entry.id) == "string" and entry.id ~= ""
end

return SoundPlan
