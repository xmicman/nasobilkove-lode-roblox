--!strict
-- Testy stavu, který server posílá klientovi. Spouští je tests/run.luau.
local serde = require("@lune/serde")
local GameLogic = require("../src/shared/GameLogic")
local MatchView = require("../src/shared/MatchView")

return function(expect: (string, any, any) -> ())
	local mine = { { "1,1", "1,2", "1,3" }, { "3,1", "3,2" }, { "5,1", "5,2" } }
	local foes = { { "10,5", "10,6", "10,7" }, { "7,9", "8,9" }, { "5,9", "5,10" } }

	-- Vrátí nezasažená políčka lodí hráče owner, která jsou vidět v JSON pohledu.
	local function leaked(state: GameLogic.State, side: number, owner: number): { string }
		local json = serde.encode("json", MatchView.build(state, side, {}))
		local hit: { [string]: boolean } = {}
		for _, shot in state.players[3 - owner].shots do
			for _, cell in shot.hit do
				hit[cell] = true
			end
		end
		local out = {}
		for _, ship in state.players[owner].ships do
			for _, cell in ship do
				if not hit[cell] and string.find(json, `"{cell}"`, 1, true) then
					table.insert(out, cell)
				end
			end
		end
		return out
	end

	-- Rozmístění
	local state = GameLogic.new(2)
	state.players[1].ships = { mine[1] }
	local placing = MatchView.build(state, 1, { remaining = 89.2, event = { kind = "placed" } })
	expect("rozmístění: zbývá 90 s", placing.secondsLeft, 90)
	expect("rozmístění: soupeř", placing.foe, "computer")
	expect("rozmístění: kdo začínal", placing.first, nil)
	expect("rozmístění: událost", placing.event, { kind = "placed" })
	expect("rozmístění: obtížnost", placing.tableLevel, 2)
	local refused = MatchView.build(state, 1, { remaining = 3, event = { kind = "error", code = "not_ready" } })
	expect("rozmístění: odmítnutí", refused.event, { kind = "error", code = "not_ready" })

	-- Souboj, začíná hráč 2
	state.players[1].ships = mine
	state.players[2].ships = foes
	state.players[1].ready, state.players[2].ready = true, true
	GameLogic.start(state, 2)
	local extras: MatchView.Extras = { remaining = 10, first = 2, event = { kind = "start", first = 2 } }
	local one, two = MatchView.build(state, 1, extras), MatchView.build(state, 2, extras)
	expect("souboj: bez odpočtu", one.secondsLeft, nil)
	expect("začínal z pohledu strany 1", { one.first, one.event }, { "foe", { kind = "start", first = "foe" } })
	expect("začínal z pohledu strany 2", { two.first, two.event }, { "you", { kind = "start", first = "you" } })
	expect("souboj: na tahu strana 2", { one.yourTurn, two.yourTurn }, { false, true })

	local moves = { { 2, 3 }, { 1, 50 }, { 2, 1 }, { 1, 60 }, { 2, 4 }, { 1, 70 }, { 2, 9 }, { 1, 63 }, { 2, 16 }, { 1, 72 }, { 2, 25 } }
	for i, m in moves do
		local _, err = GameLogic.fire(state, m[1], m[2])
		expect(`souboj: výstřel {m[2]}`, err, nil)
		for side = 1, 2 do
			local view = MatchView.build(state, side, { first = 2, event = { kind = "shot", by = m[1], number = m[2] } })
			expect(`tah {i}, strana {side}: bez foeShips`, view.foeShips, nil)
			expect(`tah {i}, strana {side}: kdo střílel`, view.event.by, if m[1] == side then "you" else "foe")
			expect(`tah {i}, strana {side}: lodě soupeře utajené`, leaked(state, side, 3 - side), {})
		end
	end

	-- Konec: poslední loď hráče 2 potopí 45
	GameLogic.fire(state, 1, 45)
	expect("konec: fáze", state.phase, "finished")
	local final = MatchView.build(state, 1, { first = 2 })
	expect("konec: lodě soupeře", final.foeShips, foes)
	expect("konec: výhra", final.won, true)
	expect("konec: kdo začínal", final.first, "foe")
	expect("konec: bez odpočtu", final.secondsLeft, nil)

	-- Bez partie
	expect("bez partie", MatchView.idle(3, true), { phase = "idle", tableLevel = 3, canStart = true, reason = "alone", waitingAgain = false, placing = false })
	expect("čeká na konec cizí partie", MatchView.idle(1, false, "busy").reason, "busy")
	expect("hrát spolu, už klepl", MatchView.idle(1, true, "together", true).waitingAgain, true)

	-- Partie dvou hráčů: pohled jedné strany nikdy neprozradí lodě druhé.
	local duo = GameLogic.new(1)
	duo.players[1].ships = mine
	duo.players[2].ships = foes
	for side = 1, 2 do
		local view = MatchView.build(duo, side, { remaining = 50, vsPlayer = true })
		expect(`dva hráči, rozmísťování, strana {side}: soupeř`, view.foe, "player")
		expect(`dva hráči, rozmísťování, strana {side}: lodě soupeře utajené`, leaked(duo, side, 3 - side), {})
	end
	duo.players[1].ready, duo.players[2].ready = true, true
	GameLogic.start(duo, 1)
	GameLogic.fire(duo, 1, 50)
	for side = 1, 2 do
		local view = MatchView.build(duo, side, { first = 1, vsPlayer = true, event = { kind = "forfeit", by = 2 } })
		expect(`dva hráči, souboj, strana {side}: lodě soupeře utajené`, leaked(duo, side, 3 - side), {})
		expect(`dva hráči, souboj, strana {side}: bez foeShips`, view.foeShips, nil)
		expect(`propadnutí z pohledu strany {side}`, view.event, { kind = "forfeit", by = if side == 2 then "you" else "foe" })
	end
	local warned = MatchView.build(duo, 2, { vsPlayer = true, turnWarning = true, foeReplaced = true })
	expect("upozornění jen hráči na tahu", { warned.turnWarning, MatchView.build(duo, 1, { turnWarning = true }).turnWarning }, { true, false })
	expect("za soupeře hraje počítač", warned.foeReplaced, true)
	expect("soupeř odešel", MatchView.build(duo, 1, { event = { kind = "foe_left" } }).event, { kind = "foe_left" })

	-- Odměny jen po konci partie, jen vlastní.
	local gain = { coins = 120, cards = { 49 }, finds = { "ctverec" }, daily = 100, win = true }
	expect("odměny během partie nejsou", MatchView.build(duo, 1, { rewards = gain }).rewards, nil)
	duo.phase = "finished"
	expect("odměny po konci", MatchView.build(duo, 1, { rewards = gain }).rewards, {
		coins = 120,
		cards = { { number = 49, rarity = "legendarni" } },
		finds = { "ctverec" },
		daily = 100,
	})
	expect("bez odměn nic", MatchView.build(duo, 2, {}).rewards, nil)
end
