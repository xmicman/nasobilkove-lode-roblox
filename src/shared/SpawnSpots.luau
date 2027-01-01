--!strict
-- Místa pro příchod na prostředním ostrůvku (plna-zatoka). Bez Roblox API.
-- Souřadnice zátoky: střed paluby je počátek, +Z míří k místu Start.
local Config = require("./Config")

export type Spot = { x: number, z: number }

local SpawnSpots = {}

-- Config.SPAWN_SPOTS míst na kružnici kolem středu paluby. První míří ke Startu, další střídavě
-- doleva a doprava, takže první příchozí stojí blízko Startu.
function SpawnSpots.layout(): { Spot }
	local count: number = Config.SPAWN_SPOTS
	local radius: number = Config.SPAWN_RADIUS
	local step = 2 * math.pi / count
	local spots: { Spot } = {}
	for i = 0, count - 1 do
		local k = math.ceil(i / 2) * (if i % 2 == 1 then 1 else -1)
		local angle = k * step
		table.insert(spots, { x = radius * math.sin(angle), z = radius * math.cos(angle) })
	end
	return spots
end

local function nearest(spot: Spot, others: { Spot }): number
	local best = math.huge
	for _, o in others do
		best = math.min(best, math.sqrt((spot.x - o.x) ^ 2 + (spot.z - o.z) ^ 2))
	end
	return best
end

-- První místo aspoň Config.SPAWN_GAP od všech postav, jinak místo nejdál od ostatních.
function SpawnSpots.pick(spots: { Spot }, others: { Spot }): Spot
	local gap: number = Config.SPAWN_GAP
	local best, bestDistance = spots[1], -1
	for _, spot in spots do
		local d = nearest(spot, others)
		if d >= gap then
			return spot
		end
		if d > bestDistance then
			best, bestDistance = spot, d
		end
	end
	return best
end

return SpawnSpots
