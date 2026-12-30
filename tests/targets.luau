--!strict
-- Testy nápovědy lehkého stolu. Spouští je tests/run.luau.
local GameLogic = require("../src/shared/GameLogic")
local MathUtils = require("../src/shared/MathUtils")
local Targets = require("../src/shared/Targets")

return function(expect: (string, any, any) -> ())
	local function sorted(list: { any }): { any }
		local out = table.clone(list)
		table.sort(out)
		return out
	end
	local function at(map: { [string]: number }, cells: { string }): { any }
		local out = {}
		for _, cell in cells do
			table.insert(out, map[cell] or 0)
		end
		return out
	end

	-- Začátek souboje: dosah podle počtu políček se stejným číslem.
	local start = Targets.reach({})
	expect("dosah 24", at(start, { "3,8", "4,6", "6,4", "8,3" }), { 4, 4, 4, 4 })
	expect("dosah 36", at(start, { "4,9", "6,6", "9,4" }), { 3, 3, 3 })
	expect("dosah 48", at(start, { "6,8", "8,6" }), { 2, 2 })
	expect("dosah 49", at(start, { "7,7" }), { 1 })
	expect("dvojčata 24", sorted(Targets.twins(24)), { "3,8", "4,6", "6,4", "8,3" })
	expect("na začátku nic nepokračuje", Targets.follow({}), {})

	-- Potopená loď [9,7] a [10,7]: okolí bez dosahu, odkrytá čísla taky.
	local sunkShots = {
		{ number = 63, hit = { "9,7" }, sunk = {} },
		{ number = 70, hit = { "10,7" }, sunk = { { "9,7", "10,7" } } },
	}
	local afterSunk = Targets.reach(sunkShots)
	expect(
		"okolí potopené lodě",
		at(afterSunk, { "8,6", "8,7", "8,8", "9,6", "9,8", "10,6", "10,8", "7,9", "9,7" }),
		{ 0, 0, 0, 0, 0, 0, 0, 0, 0 }
	)
	-- 48 je na [6,8] a [8,6], [8,6] sousedí s vrakem.
	expect("dosah 48 bez okolí vraku", at(afterSunk, { "6,8" }), { 1 })
	expect("po potopení nic nepokračuje", Targets.follow(sunkShots), {})

	-- Jeden zásah [6,4] číslem 24.
	local one = { { number = 24, hit = { "6,4" }, sunk = {} } }
	expect("jeden zásah", sorted(Targets.follow(one)), sorted({ "5,4", "7,4", "6,3", "6,5" }))

	-- Dva zásahy v řadě: jen konce.
	local two = { { number = 24, hit = { "6,4" }, sunk = {} }, { number = 30, hit = { "6,5" }, sunk = {} } }
	expect("dva zásahy v řadě", sorted(Targets.follow(two)), sorted({ "6,3", "6,6" }))
	local column = { { number = 24, hit = { "4,6" }, sunk = {} }, { number = 30, hit = { "5,6" }, sunk = {} } }
	expect("dva zásahy ve sloupci", sorted(Targets.follow(column)), sorted({ "3,6", "6,6" }))

	-- Dvě zasažené lodě: konce první a sousedé druhé.
	local ships = table.clone(two)
	table.insert(ships, { number = 81, hit = { "9,9" }, sunk = {} })
	expect(
		"dvě zasažené lodě",
		sorted(Targets.follow(ships)),
		sorted({ "6,3", "6,6", "8,9", "10,9", "9,8", "9,10" })
	)

	-- Rozehrané partie: rada pro hráče obsahuje aspoň radu počítače, u jedné lodi je stejná.
	local checked, single = 0, 0
	local function compare(state: GameLogic.State, seed: number)
		local shots = state.players[1].shots
		-- Kolik lodí soupeře je zasažených a nepotopených.
		local hitCells = {}
		for _, shot in shots do
			for _, cell in shot.hit do
				hitCells[cell] = true
			end
		end
		local open = 0
		for _, ship in state.players[2].ships do
			local count = 0
			for _, cell in ship do
				if hitCells[cell] then
					count += 1
				end
			end
			if count > 0 and count < #ship then
				open += 1
			end
		end
		if open == 0 then
			return
		end
		checked += 1
		local mine, bot = {}, {}
		for _, cell in Targets.follow(shots) do
			local x, y = MathUtils.pair(cell)
			mine[x * y] = true
		end
		local missing = {}
		for _, n in GameLogic.botOptions(state, 1) do
			bot[n] = true
			if not mine[n] then
				table.insert(missing, n)
			end
		end
		if #missing > 0 then
			expect(`rada obsahuje radu počítače, semínko {seed}, výstřel {#shots}`, sorted(missing), {})
		end
		if open == 1 then
			single += 1
			local extra = {}
			for n in mine do
				if not bot[n] then
					table.insert(extra, n)
				end
			end
			if #extra > 0 then
				expect(`rada u jedné lodi stejná, semínko {seed}, výstřel {#shots}`, sorted(extra), {})
			end
		end
	end
	-- 200 partií, rada se porovná po každém výstřelu. Hráč střílí jako počítač.
	for seed = 1, 200 do
		math.randomseed(seed)
		local rng = math.random
		local state = GameLogic.new(1)
		state.players[2].ships = GameLogic.fillShips({}, rng)
		while state.phase ~= "finished" do
			GameLogic.start(state, 1)
			local options = GameLogic.botOptions(state, 1)
			GameLogic.fire(state, 1, options[rng(1, #options)])
			if state.phase ~= "finished" then
				compare(state, seed)
			end
		end
	end
	-- Ať náhodné partie opravdu něco ověřily.
	expect("rozehrané partie se zásahem", checked >= 500, true)
	expect("rozehrané partie s jednou zasaženou lodí", single >= 300, true)
end
