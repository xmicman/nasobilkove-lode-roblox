--!strict
-- Odměny. Čisté funkce, ukládání řeší server.
local Config = require("./Config")
local MathUtils = require("./MathUtils")

local Rewards = {}

function Rewards.coins(hitCount: number, won: boolean, tableLevel: number): number
	return (hitCount * Config.HIT_COINS + (if won then Config.WIN_COINS else 0)) * Config.TABLES[tableLevel].coins
end

-- Objevy, na které výstřel dosáhl. hitsBefore = zásahy hráče před tímto výstřelem.
function Rewards.finds(n: number, hit: { string }, hitsBefore: { string }): { string }
	local cells = MathUtils.cellsFor(n)
	local found = {}
	if #cells > 1 then
		table.insert(found, "zrcadlo")
	end
	if #cells % 2 == 1 then -- lichý počet: jedno políčko leží na zrcadle
		table.insert(found, "ctverec")
	end
	if #cells == 3 then
		table.insert(found, "trojice")
	end
	if table.find({ 2, 3, 5, 7 }, n) then
		table.insert(found, "prouzek")
	end
	for _, cell in hit do
		local x, y = MathUtils.pair(cell)
		for _, old in hitsBefore do
			local u, v = MathUtils.pair(old)
			if math.abs(x - u) + math.abs(y - v) == 1 and not table.find(found, "soused") then
				table.insert(found, "soused")
			end
		end
	end
	if #hit > 1 then
		table.insert(found, "dvojity_zasah")
	end
	return found
end

-- dayNumber = počet dnů od 1. 1. 1970 v UTC (os.time() // 86400).
function Rewards.dailyRow(dayNumber: number): number
	return Config.DAILY_ROWS[dayNumber % #Config.DAILY_ROWS + 1]
end

function Rewards.countsForDaily(n: number, row: number): boolean
	return n % row == 0 and n // row >= 1 and n // row <= Config.GRID_SIZE
end

-- Odměna za splněný den; completedDays už zahrnuje dnešek.
function Rewards.dailyCoins(completedDays: number): number
	return Config.DAILY_COINS + (if completedDays % 7 == 0 then Config.WEEK_COINS else 0)
end

return Rewards
