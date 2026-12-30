--!strict
-- Testy časování efektu výstřelu. Spouští je tests/run.luau.
local Config = require("../src/shared/Config")
local MathUtils = require("../src/shared/MathUtils")
local ShotTimeline = require("../src/shared/ShotTimeline")

return function(expect: (string, any, any) -> ())
	local function times(n: number): { string }
		local out = {}
		for _, impact in ShotTimeline.impacts(n) do
			table.insert(out, `{impact.cell}@{string.format("%.1f", impact.at)}`)
		end
		return out
	end
	expect("dopady 24", times(24), { "3,8@1.0", "4,6@1.2", "8,3@1.4", "6,4@1.6" })
	expect("dopady 36", times(36), { "4,9@1.0", "6,6@1.2", "9,4@1.4" })
	expect("dopady 49", times(49), { "7,7@1.0" })
	expect("dopady 1", times(1), { "1,1@1.0" })
	expect("dopady 100", times(100), { "10,10@1.0" })
	expect("dopady 10", times(10), { "1,10@1.0", "2,5@1.2", "10,1@1.4", "5,2@1.6" })
	local seen = ShotTimeline.revealed(24, 1.1)
	expect("24 v čase 1,1 s", { seen["3,8"] == true, seen["4,6"] == true, seen["8,3"] == true, seen["6,4"] == true }, { true, false, false, false })
	expect("24 před dopadem", next(ShotTimeline.revealed(24, 0.9)), nil)
	local late, cells, all = {}, 0, true
	for _, n in MathUtils.tableNumbers() do
		local stop = ShotTimeline.ends(n)
		if stop > Config.SHOT_END + 1e-6 then
			table.insert(late, n)
		end
		-- Každé políčko čísla dopadne právě jednou a před koncem efektu.
		local impacts = ShotTimeline.impacts(n)
		cells += #impacts
		all = all and #impacts == #MathUtils.cellsFor(n)
		local shown = ShotTimeline.revealed(n, stop)
		for _, cell in MathUtils.cellsFor(n) do
			all = all and shown[cell] == true
		end
	end
	expect("efekt skončí nejpozději za 2,2 s", late, {})
	expect("každé políčko dopadne jednou před koncem", all, true)
	expect("dopady pokryjí celou tabulku", cells, 100)
	expect("konec 49", string.format("%.1f", ShotTimeline.ends(49)), "1.6")
	expect("konec 24", string.format("%.1f", ShotTimeline.ends(24)), "2.2")
	expect("počítač čeká na efekt a kameru", Config.BOT_DELAY >= Config.SHOT_END + Config.CAMERA_HOLD + Config.CAMERA_SECONDS, true)
end
