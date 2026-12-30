--!strict
-- Časování efektu výstřelu: kdy dopadne které políčko čísla. Bez Roblox API, testuje se v Lune.
-- Nejdřív dvojice a × b (a nejvýš b), každá další o SHOT_PAIR_GAP později,
-- zrcadlové b × a o SHOT_MIRROR_GAP po své dvojici. Políčko na úhlopříčce dopadne jednou.
local Config = require("./Config")

export type Impact = { cell: string, at: number }

local ShotTimeline = {}

-- Dopady čísla seřazené podle času.
function ShotTimeline.impacts(n: number): { Impact }
	local out: { Impact } = {}
	local pair = 0
	for a = 1, Config.GRID_SIZE do
		local b = n // a
		if n % a == 0 and a <= b and b <= Config.GRID_SIZE then
			local at = Config.SHOT_FLIGHT + pair * Config.SHOT_PAIR_GAP
			table.insert(out, { cell = `{a},{b}`, at = at })
			if a ~= b then
				table.insert(out, { cell = `{b},{a}`, at = at + Config.SHOT_MIRROR_GAP })
			end
			pair += 1
		end
	end
	table.sort(out, function(x: Impact, y: Impact): boolean
		return x.at < y.at
	end)
	return out
end

-- Políčka, která v čase t od výstřelu už dopadla.
function ShotTimeline.revealed(n: number, t: number): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, impact in ShotTimeline.impacts(n) do
		if impact.at <= t + 1e-6 then
			out[impact.cell] = true
		end
	end
	return out
end

-- Konec efektu: chvíli po posledním dopadu, nejpozději SHOT_END.
function ShotTimeline.ends(n: number): number
	local last = 0
	for _, impact in ShotTimeline.impacts(n) do
		last = math.max(last, impact.at)
	end
	return math.min(last + Config.SHOT_SETTLE, Config.SHOT_END)
end

return ShotTimeline
