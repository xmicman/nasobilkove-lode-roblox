--!strict
-- Hudba (hudba): jaká skladba a jak nahlas, bez Roblox API. Hraje ji klient (Music).
local Config = require("./Config")

local MusicPlan = {}

export type State = {
	seated: boolean, -- hráč sedí u stolu
	effect: boolean, -- letí raketa nebo dopadá (hudba se ztlumí)
	music: string, -- nastavení: "on" | "off"
	victory: boolean?, -- hraje vítězná písnička (po výhře, do konce skladby)
}

-- track: "bay" (zátoka), "table" (stůl), "win" (vítězná písnička), nebo nil (ticho).
export type Target = { track: string?, volume: number }

function MusicPlan.target(state: State): Target
	if state.music == "off" then
		return { track = nil, volume = 0 }
	end
	if state.victory then
		return { track = "win", volume = Config.MUSIC.winVolume }
	end
	local volume: number = Config.MUSIC.volume
	if state.effect then
		volume *= Config.MUSIC.duck
	end
	return { track = if state.seated then "table" else "bay", volume = volume }
end

-- Cílová hlasitost každé skladby: hrající má volume, ostatní 0 (prolnou se za Config.MUSIC.fade).
function MusicPlan.volumes(target: Target): { [string]: number }
	return {
		bay = if target.track == "bay" then target.volume else 0,
		table = if target.track == "table" then target.volume else 0,
		win = if target.track == "win" then target.volume else 0,
	}
end

return MusicPlan
