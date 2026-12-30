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

export type SoundCue = { sound: string, at: number }
type ShotLike = { number: number, hit: { string }, sunk: { any }, superBomb: boolean? }

-- Zvuky výstřelu s časy: odpal, dopad každého políčka (výbuch nebo voda), fanfára super-bomby
-- s prvním dopadem a potopení s posledním. Při reduced (méně efektů) bez odpalu, vše hned.
function ShotTimeline.sounds(shot: ShotLike, reduced: boolean): { SoundCue }
	local big = shot.superBomb == true
	local hit: { [string]: boolean } = {}
	for _, cell in shot.hit do
		hit[cell] = true
	end
	local out: { SoundCue } = {}
	local function at(t: number): number
		return if reduced then 0 else t
	end
	if not reduced then
		table.insert(out, { sound = if big then "launch_big" else "launch", at = 0 })
	end
	local impacts = ShotTimeline.impacts(shot.number)
	for i, impact in impacts do
		if i == 1 and big then
			table.insert(out, { sound = "fanfare", at = at(impact.at) })
		end
		local kind = if hit[impact.cell] then "boom" else "splash"
		table.insert(out, { sound = if big then kind .. "_big" else kind, at = at(impact.at) })
	end
	local last = impacts[#impacts]
	if last and #shot.sunk > 0 then
		table.insert(out, { sound = "sink", at = at(last.at) })
	end
	-- Stabilní řazení podle času (table.sort stabilní není).
	local order: { [SoundCue]: number } = {}
	for i, cue in out do
		order[cue] = i
	end
	table.sort(out, function(x: SoundCue, y: SoundCue): boolean
		if x.at ~= y.at then
			return x.at < y.at
		end
		return order[x] < order[y]
	end)
	return out
end

return ShotTimeline
