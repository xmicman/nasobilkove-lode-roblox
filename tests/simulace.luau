--!strict
-- Simulace celých partií: skutečné TableMatch, ProfileCore a MatchMessages, virtuální čas,
-- úložiště v paměti. Každá kontrola má název „průchod: krok“. Spouští ji tests/run.luau.
local Config = require("../src/shared/Config")
local MathUtils = require("../src/shared/MathUtils")
local Rewards = require("../src/shared/Rewards")
local Texts = require("../src/client/Texts")
local Clock = require("./sim/Clock")
local Store = require("./sim/Store")
local World = require("./sim/World")
local TableSign = require("../src/shared/TableSign")
local ComputerCaptain = require("../src/shared/ComputerCaptain")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

type Expect = (string, any, any) -> ()

-- ---------- Pomůcky ----------

-- Čísla, která zasáhnou všechna políčka lodí (v pořadí lodí).
local function hitNumbers(ships: { { string } }): { number }
	local out = {}
	for _, ship in ships do
		for _, cell in ship do
			local r, c = MathUtils.pair(cell)
			if not table.find(out, r * c) then
				table.insert(out, r * c)
			end
		end
	end
	return out
end

-- Čísla, která žádnou loď nezasáhnou.
local function missNumbers(ships: { { string } }): { number }
	local taken = {}
	for _, ship in ships do
		for _, cell in ship do
			taken[cell] = true
		end
	end
	local out = {}
	for _, n in MathUtils.tableNumbers() do
		local ok = true
		for _, cell in MathUtils.cellsFor(n) do
			if taken[cell] then
				ok = false
			end
		end
		if ok then
			table.insert(out, n)
		end
	end
	return out
end

local function contains(text: string, part: string): boolean
	return string.find(text, part, 1, true) ~= nil
end

-- Usedne, klepne Hrát s počítačem, Náhodně a Hotovo.
local function startVsComputer(world: any, client: any, side: number)
	world:sit(client, side)
	client:act("start")
	client:act("random")
	client:act("ready")
end

-- Oba usednou, dají Náhodně a Hotovo. Vrátí, kdo začíná (1, nebo 2).
local function startTogether(world: any, a: any, b: any): number
	world:sit(a, 1)
	world:sit(b, 2)
	a:act("random")
	b:act("random")
	a:act("ready")
	b:act("ready")
	return world:state().turn
end

-- Hraje, dokud partie neskončí. plans[strana] = čísla, která ta strana střílí;
-- strana bez plánu je počítač, nebo čeká. Vrátí počet kroků (pojistka proti zacyklení).
local function playOut(world: any, clients: { [number]: any }, plans: { [number]: { number } }): boolean
	local next = { 1, 1 }
	for _ = 1, 2000 do
		local state = world:state()
		if not state or state.phase == "finished" then
			return state ~= nil
		end
		local side = state.turn
		local client, plan = clients[side], plans[side]
		if client and plan and client:myTurn() then
			local n = plan[next[side]]
			if not n then
				return false
			end
			next[side] += 1
			client:fire(n)
		else
			world:advance(1)
		end
	end
	return false
end

-- Mince, které výstřely hráče vynesly (zásahy, denní úkol) a výhra, spočítané nezávisle na Progress.
local function expectedCoins(shots: { any }, won: boolean, level: number, day: number): number
	local hits = 0
	local daily = {}
	local row = Rewards.dailyRow(day)
	for _, shot in shots do
		hits += #shot.hit
		if Rewards.countsForDaily(shot.number, row) and not table.find(daily, shot.number) then
			table.insert(daily, shot.number)
		end
	end
	local coins = Rewards.coins(hits, won, level)
	if #daily >= Config.DAILY_SHOTS then
		coins += Config.DAILY_COINS
	end
	return coins
end

-- ---------- Průchody ----------

return function(expect: Expect)
	-- Hodiny a úložiště samotné
	do
		local clock = Clock.new()
		local order = {}
		clock:delay(2, function()
			table.insert(order, "b")
		end)
		clock:delay(1, function()
			table.insert(order, "a")
			clock:delay(0.5, function()
				table.insert(order, "a2")
			end)
		end)
		clock:advance(1.9)
		expect("Hodiny: pořadí úloh", order, { "a", "a2" })
		clock:advance(0.1)
		expect("Hodiny: úloha přesně v čase", { order, clock:pending() }, { { "a", "a2", "b" }, 0 })
		local store = Store.new()
		store.failUpdate = 1
		local ok = pcall(function()
			store:update("k", function()
				return 1
			end)
		end)
		store:update("k", function(old)
			return (old or 0) + 2
		end)
		expect("Úložiště: výpadek a pak uložení", { ok, store:saved("k") }, { false, 2 })
	end

	-- Výhra hráče proti počítači (střední stůl)
	do
		local name = "S počítačem, výhra hráče"
		local world = World.new({ level = 2 })
		local p = world:join("Seat1")
		world:sit(p, 1)
		expect(`{name}: info po usednutí`, p:info(), Texts.PLACE_PROMPT)
		expect(`{name}: tlačítko po usednutí`, p:buttons(), { "Otočit (3 naležato)", "Náhodně", "Hrát s počítačem", "Odejít" })
		p:act("start")
		expect(`{name}: rozmisťování`, { p:phase(), p:buttons() }, { "placing", { "Otočit (3 naležato)", "Náhodně", "Hotovo (neaktivní)" } })
		expect(`{name}: Otočit`, p:rotate(), true)
		expect(`{name}: po Otočit nastojato`, p:buttons()[1], "Otočit (3 nastojato)")
		p:act("place", { row = 2, col = 4, vertical = p.vertical })
		local first = table.clone(p.payload.ships[1])
		table.sort(first)
		expect(`{name}: loď nastojato`, first, { "2,4", "3,4", "4,4" })
		expect(`{name}: další loď stejným směrem`, p:buttons()[1], "Otočit (2 nastojato)")
		-- Vzít loď zpátky a Začít znovu (zadání znovu-rozmistit)
		p:act("place", { row = 9, col = 8, vertical = false })
		expect(`{name}: dvě lodě`, #p.payload.ships, 2)
		local left = p.payload.secondsLeft
		p:act("undo")
		local kept = table.clone(p.payload.ships[1])
		table.sort(kept)
		expect(`{name}: zpátky jen poslední loď`, { #p.payload.ships, kept }, { 1, { "2,4", "3,4", "4,4" } })
		expect(`{name}: po zpátky Otočit ukazuje dvojku`, p:buttons()[1], "Otočit (2 nastojato)")
		-- Přetažení lodě (presunuti-lodi): trojka za prostřední díl na [6,6], pak Vzít loď zpátky zvedne dvojku.
		p:act("place", { row = 9, col = 8, vertical = false })
		p:act("move", { from = { row = 3, col = 4 }, to = { row = 6, col = 6 }, vertical = true })
		local movedShip = table.clone(p.payload.ships[1])
		table.sort(movedShip)
		expect(`{name}: přetažená trojka`, { #p.payload.ships, movedShip }, { 2, { "5,6", "6,6", "7,6" } })
		p:act("move", { from = { row = 6, col = 6 }, to = { row = 9, col = 6 }, vertical = false })
		expect(`{name}: přetažení na zakázané místo`, { p.payload.ships[1], p.payload.event and p.payload.event.code }, {
			{ "5,6", "6,6", "7,6" },
			"blocked",
		})
		p:act("undo")
		expect(`{name}: zpátky zvedne dvojku, ne přetaženou`, p.payload.ships, { { "5,6", "6,6", "7,6" } })
		p:act("clear")
		expect(`{name}: začít znovu vyprázdní moře a schová tlačítka`, { #p.payload.ships, p:buttons() }, {
			0,
			{ "Otočit (3 nastojato)", "Náhodně", "Hotovo (neaktivní)" },
		})
		expect(`{name}: odpočet běží dál`, p.payload.secondsLeft <= left - 1, true)
		p:act("random")
		p:act("undo")
		p:act("undo", nil, 0.02) -- příliš rychle po předchozím úkonu, server ho zahodí
		expect(`{name}: po Náhodně zpátky dvě lodě, Hotovo neaktivní`, { #p.payload.ships, p:buttons()[5] }, { 2, "Hotovo (neaktivní)" })
		p:act("random")
		expect(`{name}: po Náhodně je Hotovo aktivní`, p:buttons()[5], "Hotovo")
		p:act("ready")
		expect(`{name}: souboj začal`, p:phase(), "battle")
		local before = table.clone(world:state().players[1].ships)
		local grab = before[1][1]
		local gr, gc = string.match(grab, "(%d+),(%d+)")
		p:act("move", { from = { row = tonumber(gr), col = tonumber(gc) }, to = { row = 1, col = 1 }, vertical = false })
		expect(`{name}: po Hotovo přetažení odmítnuto`, world:state().players[1].ships, before)
		local foe = world:state().players[2]
		local done = playOut(world, { p }, { hitNumbers(foe.ships) })
		local state = world:state()
		expect(`{name}: dohráno`, done, true)
		expect(`{name}: vyhrál hráč`, { state.winner, p.payload.won }, { 1, true })
		expect(`{name}: lodě počítače až na konci`, p.payload.foeShips ~= nil, true)
		expect(`{name}: nápis`, p:banner()[1], Texts.WON)
		expect(`{name}: tlačítko`, p:buttons(), { "Hrát znovu", "Odejít" })
		local coins = expectedCoins(state.players[1].shots, true, 2, world.clock:today())
		expect(`{name}: odměna v partii`, p.payload.rewards.coins + (p.payload.rewards.daily or 0), coins)
		expect(`{name}: postup`, p.summary.coins, coins)
		expect(`{name}: uloženo hned po konci`, world.store:saved("u1").coins, coins)
		-- Hrát znovu sám: hned nová partie s počítačem.
		p:act("again")
		expect(`{name}: znovu`, { p:phase(), p.payload.foe }, { "placing", "computer" })
	end

	-- Výhra počítače
	do
		local name = "S počítačem, výhra počítače"
		local world = World.new({ level = 1 })
		local p = world:join("Seat1")
		startVsComputer(world, p, 1)
		local foe = world:state().players[2]
		local done = playOut(world, { p }, { missNumbers(foe.ships) })
		expect(`{name}: dohráno`, done, true)
		expect(`{name}: prohra`, { p:phase(), p.payload.won }, { "finished", false })
		expect(`{name}: nápis`, p:banner()[1], "Tentokrát vyhrál počítač.")
		expect(
			`{name}: počty výstřelů`,
			p:banner()[2],
			`Výstřelů: ty {#p.payload.shots}, počítač {#p.payload.foeShots}.`
		)
		expect(`{name}: bez zásahu bez mincí`, p.payload.rewards.coins, 0)
	end

	-- Čekání na rozmístění: po 90 s server lodě doplní
	do
		local name = "S počítačem, bez rozmístění"
		local world = World.new()
		local p = world:join("Seat1")
		world:sit(p, 1)
		p:act("start")
		world:advance(Config.PLACING_SECONDS - 1)
		expect(`{name}: po 89 s ještě rozmisťuje`, p:phase(), "placing")
		world:advance(1.1)
		expect(`{name}: po 90 s souboj`, { p:phase(), #world:state().players[1].ships }, { "battle", 3 })
	end

	-- Ve dvou až do výhry
	do
		local name = "Ve dvou, Hotovo jen Seat1"
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		world:sit(a, 1)
		expect(`{name}: sám u stolu`, a:buttons(), { "Otočit (3 naležato)", "Náhodně", "Hrát s počítačem", "Odejít" })
		world:sit(b, 2)
		expect(`{name}: partie začne sama`, { a:phase(), b:phase(), a.payload.foe }, { "placing", "placing", "player" })
		a:act("random")
		a:act("ready")
		expect(`{name}: info hráče Seat1`, a:info(), Texts.WAITING)
		a:act("clear")
		a:act("undo")
		expect(`{name}: po Hotovo lodě zůstanou`, #world:state().players[1].ships, 3)
		expect(`{name}: tlačítka Seat1`, a:buttons(), { "Otočit (neaktivní)", "Náhodně (neaktivní)", "Hotovo (neaktivní)" })
		expect(`{name}: Seat2 rozmisťuje dál`, b:buttons(), { "Otočit (3 naležato)", "Náhodně", "Hotovo (neaktivní)" })
		b:act("random")
		b:act("ready")
		expect(`{name}: souboj`, { a:phase(), b:phase() }, { "battle", "battle" })

		name = "Ve dvou, výhra"
		local first = world:state().turn
		local starter = if first == 1 then a else b
		local other = if first == 1 then b else a
		expect(`{name}: kdo začíná`, { starter.message, other.message }, { Texts.YOU_START, "Začíná soupeř." })
		expect(`{name}: druhý čeká`, other:buttons(), { "Vystřelit (neaktivní)" })
		local st = world:state()
		local done = playOut(world, { a, b }, { hitNumbers(st.players[2].ships), missNumbers(st.players[1].ships) })
		expect(`{name}: dohráno`, done, true)
		expect(`{name}: Seat1 vyhrál`, { a:phase(), a.payload.won }, { "finished", true })
		expect(`{name}: Seat2 prohrál`, { b:phase(), b.payload.won }, { "finished", false })
		expect(`{name}: lodě soupeře až teď`, { a.payload.foeShips ~= nil, b.payload.foeShips ~= nil }, { true, true })
		expect(`{name}: nápis Seat2`, b:banner()[1], "Tentokrát vyhrál soupeř.")
		local hits = 0
		for _, shot in a.payload.shots do
			hits += #shot.hit
		end
		expect(`{name}: Seat1 má 7 zásahů`, hits, 7)

		-- Odměny: každý jen své.
		name = "Ve dvou, odměny"
		local day = world.clock:today()
		local coinsA = expectedCoins(st.players[1].shots, true, 2, day)
		local coinsB = expectedCoins(st.players[2].shots, false, 2, day)
		local function total(r: any): number
			return r.coins + (r.daily or 0)
		end
		expect(`{name}: Seat1`, { total(a.payload.rewards), a.summary.coins }, { coinsA, coinsA })
		expect(`{name}: Seat2`, { total(b.payload.rewards), b.summary.coins }, { coinsB, coinsB })
		expect(`{name}: karty Seat2 jen ze zásahů`, #b.summary.cards, 0)

		-- Odveta: Seat1 klepne, čeká; pak Seat2.
		name = "Ve dvou, odveta"
		a:act("again")
		expect(`{name}: Seat1 čeká`, { a:buttons(), contains(a:info(), Texts.WAIT_AGAIN) }, { { "Hrát znovu (neaktivní)", "Odejít" }, true })
		expect(`{name}: Seat2 může`, b:buttons(), { "Hrát znovu", "Odejít" })
		b:act("again")
		expect(`{name}: nová partie ve dvou`, { a:phase(), b:phase(), a.payload.foe }, { "placing", "placing", "player" })
		expect(`{name}: nový stav`, #world:state().players[1].shots, 0)
	end

	-- Na sedadlo počítače si nikdo nepřisedne, po konci partie Hrát spolu
	do
		local name = "Přisednutí"
		local world = World.new()
		local a, b = world:join("Seat1"), world:join("Seat2")
		startVsComputer(world, a, 1)
		expect(`{name}: sedadlo počítače obsazené`, world:sit(b, 2), false)
		expect(`{name}: partie běží dál`, { a:phase(), a.payload.foe, b.payload }, { "battle", "computer", nil })
		local done = playOut(world, { a }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: dohráno`, done, true)
		-- Postava počítače sedí, dokud nedoběhne efekt posledního výstřelu (postava-po-dopadu).
		world:advance(Config.SHOT_END)
		expect(`{name}: 2,2 s po konci ještě obsazené`, world:sit(b, 2), false)
		world:advance(4 - Config.SHOT_END)
		expect(`{name}: 4 s po konci volno`, world:sit(b, 2), true)
		expect(`{name}: Seat2 smí hrát spolu`, { b:info(), b:buttons() }, { Texts.TOGETHER_HINT, { "Otočit (3 naležato)", "Náhodně", "Hrát spolu", "Odejít" } })
		expect(`{name}: Seat1 nabídka`, a:buttons(), { "Hrát spolu", "Odejít" })
		b:act("start")
		expect(`{name}: Seat2 čeká`, { b:info(), b:buttons() }, { Texts.WAIT_AGAIN, { "Otočit (3 naležato)", "Náhodně", "Hrát spolu (neaktivní)", "Odejít" } })
		a:act("again")
		expect(`{name}: partie ve dvou`, { a:phase(), b:phase(), b.payload.foe }, { "placing", "placing", "player" })
	end

	-- Postava počítače u stolu
	do
		local name = "Postava počítače"
		local function isName(text: string, _side: number): boolean
			return table.find(ComputerCaptain.KEYS, text) ~= nil
		end
		-- Hra s počítačem: postava na Seat2 od začátku do konce, jméno se nemění.
		local world = World.new()
		local a, c = world:join("A"), world:join("C")
		world:sit(a, 1)
		expect(`{name}: před hrou nikdo`, world:computer(), { "", "" })
		a:act("start")
		local captain = world:computer()[2]
		expect(`{name}: postava na Seat2`, { world:computer()[1], isName(captain, 2) }, { "", true })
		a:act("random")
		a:act("ready")
		local count = world.statusCount
		local again = world:sit(c, 2)
		expect(`{name}: jiný hráč si nesedne`, { again, world.statusCount }, { false, count })
		world:advance(Config.BOT_DELAY * 4)
		expect(`{name}: jméno po výstřelech stejné`, world:computer()[2], captain)
		local done = playOut(world, { a }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: 0 s po konci postava sedí`, { done, world:computer()[2] }, { true, captain })
		world:advance(Config.SHOT_END)
		expect(`{name}: 2,2 s po konci postava sedí`, { world:computer()[2], world:sit(c, 2) }, { captain, false })
		world:advance(4 - Config.SHOT_END)
		expect(`{name}: 4 s po konci bez postavy`, world:computer(), { "", "" })
		expect(`{name}: po konci si sedne`, world:sit(c, 2), true)

		-- Odchod při rozmísťování: partie se zruší, postava zmizí.
		world = World.new()
		a = world:join("A")
		world:sit(a, 1)
		a:act("start")
		world:stand(a.player)
		expect(`{name}: zrušení`, { world:computer(), TableSign.code(world.statuses.T1) }, { { "", "" }, "free" })

		-- Odchod v souboji dvou hráčů: postava na odešlém sedadle, nikdo si tam nesedne.
		world = World.new()
		local p1, p2 = world:join("Seat1"), world:join("Seat2")
		c = world:join("C")
		startTogether(world, p1, p2)
		expect(`{name}: dva hráči bez postavy`, world:computer(), { "", "" })
		p2:act("leave", nil, 0.1)
		expect(`{name}: postava za odešlého`, { world:computer()[1], isName(world:computer()[2], 2) }, { "", true })
		expect(`{name}: odešlý ani třetí si nesedne`, { world:sit(p2, 2), world:sit(c, 2) }, { false, false })
		expect(`{name}: cedulka`, TableSign.code(world.statuses.T1), "computer")
		local replaced = world:computer()[2]
		done = playOut(world, { p1 }, { hitNumbers(world:state().players[2].ships) })
		world:advance(Config.SHOT_END)
		expect(`{name}: postava za odešlého sedí 2,2 s po konci`, { done, world:computer()[2] }, { true, replaced })
		world:advance(4 - Config.SHOT_END)
		expect(`{name}: po konci volno`, { world:computer(), world:sit(c, 2) }, { { "", "" }, true })

		-- Třetí propadnutí: postava až po odchodu hráče.
		world = World.new({ level = 2 })
		p1, p2 = world:join("Seat1"), world:join("Seat2")
		startTogether(world, p1, p2)
		if world:state().turn == 2 then
			p2:fire(missNumbers(world:state().players[1].ships)[1])
		end
		local miss = missNumbers(world:state().players[1].ships)
		local nextMiss = 2
		for i = 1, Config.FORFEITS_TO_BOT do
			world:advance(Config.TURN_WARN + Config.TURN_FORFEIT + 0.1)
			if i < Config.FORFEITS_TO_BOT then
				p2:fire(miss[nextMiss])
				nextMiss += 1
			end
		end
		expect(`{name}: za Seat1 hraje počítač`, p1.payload.youReplaced, true)
		expect(`{name}: hráč sedí, postava ne`, world:computer(), { "", "" })
		local before = world.match.match("T1").sides[1].name
		world:stand(p1.player)
		expect(`{name}: po odchodu postava`, { world:computer()[1], world:computer()[1] == before }, { before, true })
	end

	-- Postava počítače po konci partie sedí, dokud nedoběhne efekt posledního výstřelu (postava-po-dopadu).
	do
		local name = "Postava po dopadu"
		expect(`{name}: sedí déle, než trvá efekt`, Config.CAPTAIN_STAY > Config.SHOT_END, true)

		-- Prohra hráče: počítač potopí poslední loď.
		local world = World.new()
		local a, c = world:join("A"), world:join("C")
		startVsComputer(world, a, 1)
		local captain = world:computer()[2]
		local done = playOut(world, { a }, { missNumbers(world:state().players[2].ships) })
		expect(`{name}: počítač vyhrál`, { done, world:state().winner }, { true, 2 })
		world:advance(Config.SHOT_END)
		expect(`{name}: 2,2 s po prohře postava sedí`, { world:computer()[2], world:sit(c, 2) }, { captain, false })
		world:advance(4 - Config.SHOT_END)
		expect(`{name}: 4 s po prohře bez postavy`, world:computer(), { "", "" })

		-- Hráč odejde hned po konci: postava stejně dosedí.
		world = World.new()
		a = world:join("A")
		startVsComputer(world, a, 1)
		captain = world:computer()[2]
		done = playOut(world, { a }, { hitNumbers(world:state().players[2].ships) })
		world:advance(1)
		world:stand(a.player)
		world:advance(Config.SHOT_END - 1)
		expect(`{name}: po odchodu hráče postava dosedí`, { done, world:computer()[2] }, { true, captain })
		world:advance(4 - Config.SHOT_END)
		expect(`{name}: pak zmizí`, world:computer(), { "", "" })

		-- Nová hra 1 s po konci: postava nové hry po 3 s od konce staré nezmizí.
		world = World.new()
		a = world:join("A")
		startVsComputer(world, a, 1)
		done = playOut(world, { a }, { hitNumbers(world:state().players[2].ships) })
		world:advance(1 - 0.6)
		a:act("again")
		local fresh = world:computer()[2]
		world:advance(Config.CAPTAIN_STAY + 1)
		expect(`{name}: nová hra drží postavu`, { done, a:phase(), fresh ~= "", world:computer()[2] }, { true, "placing", true, fresh })
	end

	-- Odchod soupeře při rozmísťování
	do
		local name = "Odchod při rozmísťování"
		local world = World.new()
		local a, b = world:join("Seat1"), world:join("Seat2")
		world:sit(a, 1)
		world:sit(b, 2)
		b:act("leave")
		expect(`{name}: Seat2 nesedí`, b.payload, nil)
		expect(`{name}: partie zrušena`, world:state(), nil)
		expect(`{name}: Seat1 sám`, { a:phase(), a:buttons() }, { "idle", { "Otočit (3 naležato)", "Náhodně", "Hrát s počítačem", "Odejít" } })
	end

	-- Odchod soupeře v souboji
	do
		local name = "Odchod v souboji"
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		startTogether(world, a, b)
		-- Seat2 má být na tahu: případně Seat1 vystřelí jednou mimo.
		if world:state().turn == 1 then
			a:fire(missNumbers(world:state().players[2].ships)[1])
		end
		expect(`{name}: na tahu Seat2`, world:state().turn, 2)
		b:act("leave", nil, 0.1)
		local left = a.events[#a.events]
		expect(`{name}: událost`, left and left.kind, "foe_left")
		expect(`{name}: info hned`, a:info(), Texts.FOE_LEFT)
		local shots = #world:state().players[2].shots
		world:advance(Config.BOT_DELAY - 0.1)
		expect(`{name}: počítač ještě nestřílí`, #world:state().players[2].shots, shots)
		world:advance(0.2)
		expect(`{name}: počítač vystřelil po 4 s`, #world:state().players[2].shots, shots + 1)
		expect(`{name}: připomínka počítače`, contains(a:info(), Texts.FOE_REPLACED), true)
		expect(`{name}: text o počítači`, contains(a.message or "", "Počítač vystřelil"), true)
		local done = playOut(world, { a }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: dohraje s počítačem`, { done, a.payload.won }, { true, true })
		expect(`{name}: nápis o počítači`, a:banner()[1], Texts.WON)
	end

	-- Odchod soupeře po konci partie
	do
		local name = "Odchod po konci"
		local world = World.new()
		local a, b = world:join("Seat1"), world:join("Seat2")
		startTogether(world, a, b)
		local st = world:state()
		playOut(world, { a, b }, { hitNumbers(st.players[2].ships), missNumbers(st.players[1].ships) })
		a:act("again")
		expect(`{name}: Seat1 čeká na odvetu`, a.payload.waitingAgain, true)
		world:quit(b)
		expect(`{name}: nikdo nečeká`, { a.payload.waitingAgain, a:buttons() }, { false, { "Hrát s počítačem", "Odejít" } })
		a:act("again")
		expect(`{name}: hra s počítačem`, { a:phase(), a.payload.foe }, { "placing", "computer" })
	end

	-- Limit na tah
	do
		local name = "Limit na tah"
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		startTogether(world, a, b)
		if world:state().turn == 2 then
			b:fire(missNumbers(world:state().players[1].ships)[1])
		end
		local missB = missNumbers(world:state().players[1].ships)
		local nextB = 2
		expect(`{name}: na tahu Seat1`, world:state().turn, 1)
		world:advance(Config.TURN_WARN - 1)
		expect(`{name}: po 59 s bez upozornění`, contains(a:info(), Texts.TURN_WARNING), false)
		world:advance(1.1)
		expect(`{name}: po 60 s upozornění nahoře`, string.split(a:info(), "\n")[1], Texts.TURN_WARNING)
		expect(`{name}: Seat2 upozornění nevidí`, contains(b:info(), Texts.TURN_WARNING), false)
		world:advance(Config.TURN_FORFEIT)
		expect(`{name}: po 120 s tah propadl`, world:state().turn, 2)
		expect(`{name}: Seat1 vidí`, a:info(), Texts.FORFEIT_YOU)
		expect(`{name}: Seat2 vidí`, b:info(), Texts.FORFEIT_FOE)
		expect(`{name}: propadnutí nic nevystřelilo`, #world:state().players[1].shots, 0)
		-- Další dvě propadnutí: Seat2 vždy hned vystřelí, Seat1 čeká.
		for i = 2, Config.FORFEITS_TO_BOT do
			b:fire(missB[nextB])
			nextB += 1
			world:advance(Config.TURN_WARN + Config.TURN_FORFEIT + 0.1)
			expect(`{name}: propadnutí {i}`, world:state().turn, 2)
		end
		expect(`{name}: po třetím hraje za Seat1 počítač`, a.payload.youReplaced, true)
		expect(`{name}: Seat1 vidí`, { a:info(), a:buttons() }, { Texts.REPLACED, { "Vystřelit (neaktivní)" } })
		expect(`{name}: Seat2 vidí počítač`, contains(b:info(), Texts.FOE_REPLACED), true)
		local shots = #world:state().players[1].shots
		b:fire(missB[nextB])
		world:advance(Config.BOT_DELAY + 0.1)
		expect(`{name}: počítač za Seat1 vystřelil`, #world:state().players[1].shots, shots + 1)
		-- Seat1 už střílet nesmí.
		local turnShots = #world:state().players[1].shots
		if world:state().turn == 1 then
			a:fire(1)
		end
		expect(`{name}: Seat1 nestřílí`, #world:state().players[1].shots, turnShots)
	end

	-- Moje moře na vlastním tahu: návrat po 10 s, limit běží, prohlížení se po tahu vypne
	do
		local name = "Moje moře"
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		startTogether(world, a, b)
		if world:state().turn == 2 then
			b:fire(missNumbers(world:state().players[1].ships)[1])
		end
		expect(`{name}: na tahu nabídka`, a:buttons(), { Texts.OWN_SEA, Texts.FIRE })
		expect(`{name}: soupeř nabídku nemá`, b:buttons(), { Texts.FIRE .. " (neaktivní)" })
		expect(`{name}: soupeř nepřepne`, b:toggleOwn(), false)
		-- Čas od začátku tahu Seat1.
		local start = world.clock:now()
		local function at(t: number)
			world:advance(start + t - world.clock:now())
		end
		expect(`{name}: přepnutí`, { a:toggleOwn(), a:buttons(), a:info() }, { true, { Texts.BACK_TO_FIRE }, Texts.OWN_SEA_INFO })
		local shots = #world:state().players[1].shots
		a:fire(missNumbers(world:state().players[2].ships)[1], 0.6)
		expect(`{name}: při prohlížení nestřílí`, { #world:state().players[1].shots, world:state().turn }, { shots, 1 })
		at(Config.OWN_SEA_SECONDS - 0.1)
		expect(`{name}: po 9,9 s ještě prohlíží`, a:isViewing(), true)
		at(Config.OWN_SEA_SECONDS)
		expect(`{name}: po 10 s zpět na střelbu`, { a:isViewing(), a:buttons() }, { false, { Texts.OWN_SEA, Texts.FIRE } })
		-- Prohlížení od 55. sekundy tahu: upozornění v 60., návrat v 65.
		at(55)
		a:toggleOwn()
		at(Config.TURN_WARN + 0.1)
		expect(`{name}: upozornění bez odpočtu`, { a:isViewing(), a:info() }, { true, Texts.TURN_WARNING .. "\n" .. Texts.OWN_SEA_INFO })
		at(65)
		expect(`{name}: v 65. s zpět`, { a:isViewing(), string.split(a:info(), "\n")[1] }, { false, Texts.TURN_WARNING })
		-- Prohlížení při propadnutí tahu: vypne se a další tah začne mořem soupeře.
		at(Config.TURN_WARN + Config.TURN_FORFEIT - 3)
		a:toggleOwn()
		expect(`{name}: prohlíží před propadnutím`, a:isViewing(), true)
		at(Config.TURN_WARN + Config.TURN_FORFEIT + 0.1)
		expect(`{name}: propadnutí vypne prohlížení`, { world:state().turn, a:isViewing() }, { 2, false })
		b:fire(missNumbers(world:state().players[1].ships)[2])
		expect(`{name}: další tah mořem soupeře`, { a:isViewing(), a:buttons() }, { false, { Texts.OWN_SEA, Texts.FIRE } })
		-- Zpět na střelbu a výstřel projde.
		a:toggleOwn()
		expect(`{name}: zpět`, a:toggleOwn(), false)
		a:fire(missNumbers(world:state().players[2].ships)[1])
		expect(`{name}: po návratu vystřelí`, world:state().turn, 2)
	end

	-- Žádný limit proti počítači
	do
		local name = "Limit proti počítači"
		local world = World.new()
		local p = world:join("Seat1")
		startVsComputer(world, p, 1)
		world:advance(Config.BOT_DELAY + 1) -- případný první výstřel počítače
		expect(`{name}: na tahu hráč`, world:state().turn, 1)
		world:advance(300)
		expect(`{name}: po 300 s pořád hráč, bez upozornění`, { world:state().turn, p.payload.turnWarning }, { 1, false })
	end

	-- Odpojení a návrat
	do
		local name = "Odpojení a návrat"
		local world = World.new({ level = 1 })
		local p = world:join("Seat1", 42)
		startVsComputer(world, p, 1)
		world:advance(Config.BOT_DELAY + 1)
		-- Lodě počítače tak, aby 24 zasáhla jedno políčko.
		world:state().players[2].ships = { { "4,6", "4,7", "4,8" }, { "1,1", "1,2" }, { "9,9", "10,9" } }
		expect(`{name}: před výstřelem`, p.summary.coins, 0)
		p:fire(24)
		expect(`{name}: zásah`, #world:state().players[1].shots[1].hit, 1)
		expect(`{name}: +10 mincí a karta`, { p.summary.coins, p.summary.cards }, { 10, { 24 } })
		world:quit(p)
		expect(`{name}: partie zrušena`, world:state(), nil)
		local again = world:join("Seat1", 42)
		expect(`{name}: po návratu`, { again.summary.coins, again.summary.cards }, { 10, { 24 } })
	end

	-- Výpadek načtení: 500 uložených + 40 získaných
	do
		local name = "Výpadek načtení"
		local world = World.new()
		world.store.data["u7"] = { coins = 500 }
		world.store.failGet = 1
		local p = world:join("Seat1", 7)
		expect(`{name}: zatím bez uloženého`, p.summary.coins, 0)
		world.profile.shot(p.player, 24, { "3,8", "4,6", "6,4", "8,3" }, {}, 1)
		expect(`{name}: získal 40`, p.summary.coins, 40)
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: po načtení`, p.summary.coins, 540)
		world:quit(p)
		expect(`{name}: uloženo`, world.store:saved("u7").coins, 540)
		expect(`{name}: jedno upozornění`, #world.warnings, 1)
	end

	-- Výpadek uložení: nic se neztratí
	do
		local name = "Výpadek uložení"
		local world = World.new()
		world.store.data["u8"] = { coins = 100 }
		local p = world:join("Seat1", 8)
		world.store.failUpdate = 2
		world.profile.shot(p.player, 24, { "4,6" }, {}, 1)
		world:quit(p)
		expect(`{name}: zatím neuloženo`, world.store:saved("u8").coins, 100)
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: druhý pokus taky selhal`, world.store:saved("u8").coins, 100)
		world:advance(Config.PROFILE_RETRY)
		expect(`{name}: třetí pokus uložil`, world.store:saved("u8").coins, 110)
		world:advance(Config.PROFILE_RETRY * 3)
		expect(`{name}: neuloží se dvakrát`, world.store:saved("u8").coins, 110)
		local back = world:join("Seat1", 8)
		expect(`{name}: po návratu`, back.summary.coins, 110)
	end

	-- Spolehlivé ukládání (ukladani-postupu)
	local function wait(world: any): (number) -> ()
		return function(seconds: number)
			world:advance(seconds)
		end
	end
	local FOUR = { "3,8", "4,6", "6,4", "8,3" }

	do
		local name = "Vypínání serveru s výpadkem"
		local world = World.new()
		world.store.data["u1"] = { coins = 100 }
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 24, FOUR, {}, 1)
		world.store.failUpdate = 1
		local start = world.clock:now()
		world.profile.shutdown(wait(world))
		expect(`{name}: uloženo`, world.store:saved("u1").coins, 140)
		expect(`{name}: nic nečeká`, world.profile.pending(), 0)
		expect(`{name}: vypnuto před limitem`, world.clock:now() - start < Config.PROFILE_CLOSE_SECONDS, true)
	end

	do
		local name = "Hráč odešel těsně před vypnutím"
		local world = World.new()
		world.store.data["u1"] = { coins = 100 }
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 24, { "3,8", "4,6", "6,4" }, {}, 1)
		world.store.failUpdate = 1
		world:quit(p)
		expect(`{name}: uložení při odchodu selhalo`, world.store:saved("u1").coins, 100)
		world.profile.shutdown(wait(world))
		expect(`{name}: uloženo před vypnutím`, world.store:saved("u1").coins, 130)
		world:advance(Config.PROFILE_RETRY * 3)
		expect(`{name}: neuloží se dvakrát`, world.store:saved("u1").coins, 130)
	end

	do
		local name = "Limit vypínání"
		local world = World.new()
		world.store.data["u1"] = { coins = 100 }
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 24, FOUR, {}, 1)
		world.store.failUpdate = 1000
		local start = world.clock:now()
		world.profile.shutdown(wait(world))
		local waited = world.clock:now() - start
		expect(`{name}: čeká nejdéle limit`, waited >= Config.PROFILE_CLOSE_SECONDS and waited < Config.PROFILE_CLOSE_SECONDS + 1, true)
		expect(`{name}: zkoušelo se opakovaně`, world.store.updates > 5, true)
		expect(`{name}: hráči nic`, #world.warnings, 1)
	end

	do
		local name = "Pole od novějšího serveru"
		local world = World.new()
		world.store.data["u1"] = { version = 2, coins = 300, pets = { kocka = 1 } }
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 24, { "4,6", "6,4" }, {}, 1)
		world:quit(p)
		local saved = world.store:saved("u1")
		expect(`{name}: uloženo`, { saved.coins, saved.pets, saved.version }, { 320, { kocka = 1 }, 2 })
	end

	do
		local name = "Denní úkol splněný už dříve"
		local world = World.new()
		local today = world.clock:today()
		world.store.data["u1"] = { coins = 500, day = today, dailyShots = { 15, 40, 50 }, dailyDone = true, completedDays = 4 }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		for _, n in { 15, 40, 50 } do
			local gain = world.profile.shot(p.player, n, {}, {}, 1)
			expect(`{name}: {n} bez denní odměny`, gain.daily, nil)
		end
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: po načtení`, { p.summary.coins, p.summary.completedDays }, { 500, 4 })
		world:quit(p)
		local saved = world.store:saved("u1")
		expect(`{name}: uloženo`, { saved.coins, saved.completedDays }, { 500, 4 })
	end

	do
		local name = "Denní úkol dokončený po načtení"
		local world = World.new()
		local today = world.clock:today()
		world.store.data["u1"] = { coins = 500, day = today, dailyShots = { 15 }, completedDays = 4 }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 40, {}, {}, 1)
		world.profile.shot(p.player, 50, {}, {}, 1)
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: po načtení`, { p.summary.coins, p.summary.completedDays, p.summary.dailyDone }, { 600, 5, true })
		world:quit(p)
		local saved = world.store:saved("u1")
		expect(`{name}: uloženo jednou`, { saved.coins, saved.completedDays, saved.dailyDone }, { 600, 5, true })
	end

	do
		local name = "Denní úkol uložený před načtením"
		local world = World.new()
		local today = world.clock:today()
		world.store.data["u1"] = { coins = 500, day = today, dailyShots = { 15 }, completedDays = 4 }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 40, {}, {}, 1)
		world.profile.shot(p.player, 50, {}, {}, 1)
		world.profile.saveSoon(p.player)
		expect(`{name}: spojením dokončeno v úložišti`, world.store:saved("u1").completedDays, 5)
		world:advance(Config.PROFILE_RETRY + 0.1)
		world.profile.shot(p.player, 25, {}, {}, 1)
		world:quit(p)
		local saved = world.store:saved("u1")
		expect(`{name}: odměna jen jednou`, { saved.coins, saved.completedDays, p.summary.coins }, { 600, 5, 600 })
	end

	do
		local name = "Karta, kterou už má"
		local world = World.new()
		world.store.data["u1"] = { cards = { 24 } }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		local gain = world.profile.shot(p.player, 24, { "4,6" }, {}, 1)
		expect(`{name}: neohlásí se`, { gain.cards, gain.coins }, { {}, 10 })
	end

	do
		local name = "Nová karta během výpadku"
		local world = World.new()
		world.store.data["u1"] = { cards = { 24 } }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		local gain = world.profile.shot(p.player, 49, { "7,7" }, {}, 1)
		expect(`{name}: neohlásí se`, gain.cards, {})
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: v albu`, p.summary.cards, { 24, 49 })
		world:quit(p)
		expect(`{name}: uložená`, world.store:saved("u1").cards, { 24, 49 })
	end

	do
		local name = "Načtení během ukládání"
		local world = World.new()
		world.store.data["u1"] = { coins = 200 }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		world.profile.shot(p.player, 24, { "3,8", "4,6", "6,4" }, {}, 1)
		-- Uprostřed ukládání dojde na další pokus o načtení.
		world.store.duringUpdate = function()
			world:advance(Config.PROFILE_RETRY + 0.1)
		end
		world.profile.saveSoon(p.player)
		expect(`{name}: album`, p.summary.coins, 230)
		expect(`{name}: uloženo`, world.store:saved("u1").coins, 230)
	end

	do
		local name = "Opakovaná volba barvy"
		local world = World.new()
		world.store.data["u1"] = { coins = 300, spent = 200, colors = { "bonbony" }, color = "bonbony" }
		local p = world:join("Seat1", 1)
		for _ = 1, 50 do
			expect(`{name}: kód`, p:color("choose", "bonbony", 0.2), "ok")
		end
		expect(`{name}: nic nezapsáno`, world.store:writesFor("u1"), 0)
		expect(`{name}: zvolené Bonbony`, p.summary.color, "bonbony")
		expect(`{name}: jiná barva`, p:color("choose", "modre"), "ok")
		expect(`{name}: neukládá hned`, world.store:writesFor("u1"), 0)
		world:advance(Config.PROFILE_SAVE_SECONDS + 1)
		expect(`{name}: uloženo průběžně`, { world.store:writesFor("u1"), world.store:saved("u1").color }, { 1, "modre" })
	end

	-- Bez úložiště (Studio bez přístupu k API): hraje se dál
	do
		local name = "Bez úložiště"
		local world = World.new({ noStore = true })
		local p = world:join("Seat1")
		startVsComputer(world, p, 1)
		local done = playOut(world, { p }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: dohráno s odměnou`, { done, p.payload.rewards.coins > 0, p.summary.coins > 0 }, { true, true, true })
	end

	-- Barvy moře
	do
		local name = "Barvy, nákup"
		local world = World.new()
		world.store.data["u1"] = { coins = 250 }
		local p = world:join("Seat1", 1)
		expect(`{name}: na začátku`, { p.summary.coins, p.summary.colors, p.summary.color }, { 250, { "modre" }, "modre" })
		expect(`{name}: do žebříčku hned po načtení`, world.board[1], { wins = 0, coins = 250 })
		expect(`{name}: kód`, p:color("buy", "bonbony"), "ok")
		expect(`{name}: souhrn`, { p.summary.coins, p.summary.earned, p.summary.colors, p.summary.color }, {
			50,
			250,
			{ "modre", "bonbony" },
			"bonbony",
		})
		local saved = world.store:saved("u1")
		expect(`{name}: uloženo hned`, { saved.coins, saved.spent, saved.colors, saved.color }, { 250, 200, { "bonbony" }, "bonbony" })
		expect(`{name}: žebříček dál 250`, world.board[1], { wins = 0, coins = 250 })
		expect(`{name}: zpět k modré`, { p:color("choose", "modre"), p.summary.color }, { "ok", "modre" })
		expect(`{name}: nekoupená`, { p:color("choose", "perlet"), p.summary.color }, { "not_owned", "modre" })
		expect(`{name}: podruhé`, { p:color("buy", "bonbony"), p.summary.coins }, { "owned", 50 })
	end
	-- Nastavení: uloží se k postupu, server ověří typy, hodnoty a četnost.
	do
		local name = "Nastavení, uložení"
		local world = World.new()
		world.store.data["u3"] = { coins = 300 }
		local p = world:join("Seat1", 3)
		expect(`{name}: výchozí a načteno`, { p.summary.settings, p.summary.loaded }, { { effects = "all", view = "grid", language = "auto", music = "on" }, true })
		expect(`{name}: přijato`, p:settings({ effects = "fewer", view = "table", language = "auto" }), true)
		expect(`{name}: hned v souhrnu`, p.summary.settings, { effects = "fewer", view = "table", language = "auto", music = "on" })
		expect(`{name}: zatím neuloženo`, world.store:saved("u3").settings, nil)
		world:advance(Config.PROFILE_SAVE_SECONDS + 0.1)
		expect(`{name}: uloženo nejpozději po minutě`, world.store:saved("u3").settings, { effects = "fewer", view = "table", language = "auto", music = "on" })
		expect(`{name}: mince zůstaly`, world.store:saved("u3").coins, 300)
		p:settings({ effects = "all", view = "table", language = "auto" })
		world:quit(p)
		local back = world:join("Seat1", 3)
		expect(`{name}: jiný server`, back.summary.settings, { effects = "all", view = "table", language = "auto", music = "on" })
	end
	do
		local name = "Nastavení, podvržené"
		local world = World.new()
		world.store.data["u4"] = { coins = 100, settings = { effects = "fewer", view = "grid", language = "auto" } }
		local p = world:join("Seat1", 4)
		local accepted = 0
		for _, raw in {
			{ effects = "hodně", view = "grid" },
			{ effects = "all", view = "grid", coins = 5000 },
			{ effects = "all", view = "grid", sound = false },
			{ effects = "all" },
			"all",
			5,
		} do
			if p:settings(raw) then
				accepted += 1
			end
		end
		expect(`{name}: nic nepřijato`, { accepted, p.summary.settings, p.summary.coins }, { 0, { effects = "fewer", view = "grid", language = "auto", music = "on" }, 100 })
		world:quit(p)
		expect(`{name}: uložené beze změny`, { world.store:saved("u4").settings, world.store:saved("u4").coins }, {
			{ effects = "fewer", view = "grid", language = "auto" },
			100,
		})
	end
	do
		local name = "Nastavení, rychlé požadavky"
		local world = World.new()
		local p = world:join("Seat1", 5)
		local accepted = 0
		for i = 1, 10 do
			local effects = if i % 2 == 1 then "fewer" else "all"
			if p:settings({ effects = effects, view = "grid" }, 0.05) then
				accepted += 1
			end
		end
		expect(`{name}: zpracovaný jen první`, { accepted, p.summary.settings.effects }, { 1, "fewer" })
		expect(`{name}: konečný stav po intervalu`, p:settings({ effects = "all", view = "grid", language = "auto" }, Config.SETTINGS_COOLDOWN), true)
		world:quit(p)
		expect(`{name}: uložen konečný stav`, world.store:saved("u5").settings, { effects = "all", view = "grid", language = "auto", music = "on" })
	end
	do
		local name = "Nastavení před načtením"
		local world = World.new()
		world.store.data["u6"] = { coins = 70, settings = { effects = "all", view = "table", language = "auto" } }
		world.store.failGet = 1
		local p = world:join("Seat1", 6)
		expect(`{name}: nenačteno`, p.summary.loaded, false)
		expect(`{name}: přijato i tak`, p:settings({ effects = "fewer", view = "grid", language = "auto" }), true)
		world:advance(Config.PROFILE_RETRY + 0.1)
		expect(`{name}: změna vyhrála nad uloženým`, { p.summary.loaded, p.summary.settings, p.summary.coins }, {
			true,
			{ effects = "fewer", view = "grid", language = "auto", music = "on" },
			70,
		})
	end
	do
		local name = "Barvy, málo mincí"
		local world = World.new()
		world.store.data["u1"] = { coins = 150 }
		local p = world:join("Seat1", 1)
		expect(`{name}: odmítnuto`, { p:color("buy", "bonbony"), p.summary.coins, p.summary.colors }, { "too_poor", 150, { "modre" } })
		expect(`{name}: nic neuloženo`, world.store:saved("u1").spent, nil)
	end
	do
		local name = "Barvy, rychlé požadavky"
		local world = World.new()
		world.store.data["u1"] = { coins = 5000 }
		local p = world:join("Seat1", 1)
		local codes = {}
		for i = 1, 10 do
			local id = ({ "bonbony", "koral", "perlet" })[(i - 1) % 3 + 1]
			table.insert(codes, p:color("buy", id, 0.05) or "zahozeno")
		end
		expect(`{name}: zpracovaný jen první`, codes[1], "ok")
		expect(`{name}: koupeno jednou`, { p.summary.colors, p.summary.coins }, { { "modre", "bonbony" }, 4800 })
		local bad = 0
		for _, req in { { "buy", 5 }, { 7, "koral" }, { "buy", { "koral" } }, { "give", "koral" }, { nil, nil } } do
			if p:color(req[1], req[2]) == nil then
				bad += 1
			end
		end
		expect(`{name}: neplatné typy zahozeny`, { bad, p.summary.coins, p.summary.colors }, { 5, 4800, { "modre", "bonbony" } })
		expect(`{name}: neznámá barva`, { p:color("buy", "zlato"), p.summary.coins }, { "unknown", 4800 })
	end
	do
		local name = "Barvy, před načtením"
		local world = World.new()
		world.store.data["u1"] = { coins = 900 }
		world.store.failGet = 1
		local p = world:join("Seat1", 1)
		expect(`{name}: odmítnuto`, { p:color("buy", "bonbony"), p.summary.coins }, { nil, 0 })
		world:advance(Config.PROFILE_RETRY)
		expect(`{name}: po načtení`, { p:color("buy", "bonbony"), p.summary.coins }, { "ok", 700 })
	end
	do
		local name = "Barvy, odpojení po nákupu"
		local world = World.new()
		world.store.data["u1"] = { coins = 700 }
		local p = world:join("Seat1", 1)
		p:color("buy", "koral")
		world:quit(p)
		local back = world:join("Seat1", 1)
		expect(`{name}: po návratu`, { back.summary.coins, back.summary.earned, back.summary.color }, { 100, 700, "koral" })
	end
	do
		local name = "Barvy, výpadek uložení"
		local world = World.new()
		world.store.data["u1"] = { coins = 700 }
		local p = world:join("Seat1", 1)
		world.store.failUpdate = 2
		p:color("buy", "koral")
		world:quit(p)
		expect(`{name}: zatím neuloženo`, world.store:saved("u1").spent, nil)
		world:advance(Config.PROFILE_RETRY * 2 + 1)
		local saved = world.store:saved("u1")
		expect(`{name}: uloženo napotřetí`, { saved.coins, saved.spent, saved.colors, saved.color }, { 700, 600, { "koral" }, "koral" })
		local back = world:join("Seat1", 1)
		expect(`{name}: po návratu`, { back.summary.coins, back.summary.color }, { 100, "koral" })
	end
	do
		local name = "Barvy, bez úložiště"
		local world = World.new({ noStore = true })
		local p = world:join("Seat1")
		world.profile.shot(p.player, 24, { "3,8", "4,6", "6,4", "8,3" }, {}, 3)
		world.profile.shot(p.player, 12, { "2,6", "3,4", "4,3", "6,2" }, {}, 3)
		expect(`{name}: koupit jde`, { p:color("buy", "bonbony"), p.summary.coins }, { "ok", 40 })
	end
	do
		local name = "Barvy, zisk po nákupu"
		local world = World.new({ level = 2 })
		world.store.data["u1"] = { coins = 1200 }
		local p = world:join("Seat1", 1)
		p:color("buy", "bonbony")
		startVsComputer(world, p, 1)
		local done = playOut(world, { p }, { hitNumbers(world:state().players[2].ships) })
		local gained = p.payload.rewards.coins + (p.payload.rewards.daily or 0)
		expect(`{name}: dohráno`, done, true)
		expect(`{name}: k utrácení`, p.summary.coins, 1000 + gained)
		expect(`{name}: získané celkem`, { p.summary.earned, world.board[1].coins }, { 1200 + gained, 1200 + gained })
		expect(`{name}: výhra v žebříčku`, world.board[1].wins, 1)
	end

	-- Ochrana před klientem
	do
		local name = "Ochrana"
		local world = World.new({ level = 2 })
		local a, b, c = world:join("Seat1"), world:join("Seat2"), world:join("Divák")
		startTogether(world, a, b)
		if world:state().turn == 1 then
			a:fire(missNumbers(world:state().players[2].ships)[1])
		end
		local st = world:state()
		local function snapshot(): string
			return `{st.turn}/{#st.players[1].shots}/{#st.players[2].shots}/{st.phase}`
		end
		local before = snapshot()
		a:fire(12)
		local last = a.events[#a.events]
		expect(`{name}: cizí tah`, { last and last.code, snapshot() }, { "not_your_turn", before })
		c:fire(12)
		expect(`{name}: nesedící hráč`, { c.received, snapshot() }, { 0, before })
		local count = b.received
		for _, bad in { { 5, nil }, { "fire", "24" }, { "fire", { number = {} } }, { "nic", {} }, { nil, nil } } do
			b:act(bad[1], bad[2])
		end
		b:act("place", { row = "a", col = 1 })
		b:act("fire", { number = 11 })
		expect(`{name}: špatné typy`, snapshot(), before)
		expect(`{name}: chyba čísla mimo tabulku`, b.events[#b.events].code, "not_in_table")
		local coins = b.summary.coins
		b:act("coins", { coins = 9999 })
		world.profile.request(b.player)
		expect(`{name}: požadavek s mincemi`, { b.summary.coins, snapshot() }, { coins, before })
		expect(`{name}: odpověď jen na dva výstřely`, b.received - count, 2)
		-- Rychlé výstřely: první se zpracuje (11 není v tabulce), druhý za 0,2 s se zahodí.
		local n = missNumbers(st.players[1].ships)[1]
		local shotsB = #st.players[2].shots
		b:fire(11, 0.6)
		local r = b.received
		b:fire(n, 0.2)
		expect(`{name}: výstřel po 0,2 s zahozen`, { b.received, snapshot() }, { r, before })
		b:fire(n, 0.4)
		expect(`{name}: po 0,6 s projde`, { #st.players[2].shots, st.turn }, { shotsB + 1, 1 })
	end

	-- Dva stoly zároveň, cedulky a mola
	do
		local name = "Dva stoly"
		local world = World.new({ level = 1 })
		local a, b, c = world:join("A"), world:join("B"), world:join("C")
		local function sign(id: string): string?
			local status = world.statuses[id]
			return if status then Texts.SIGN[TableSign.code(status)] else nil
		end
		local function molos(id: string): { { number } }
			local status = world.statuses[id]
			return { TableSign.ships(status, 1), TableSign.ships(status, 2) }
		end
		local full = { { 3, 2, 2 }, { 3, 2, 2 } }
		world:sit(a, 1)
		expect(`{name}: jeden čeká`, sign("T1"), "Čeká hráč. Přisedni si!")
		world:sit(b, 2)
		expect(`{name}: dva hráči`, { sign("T1"), molos("T1") }, { "Hraje se", full })
		a:act("place", { row = 5, col = 4, vertical = false })
		expect(`{name}: položená loď délky 3`, molos("T1"), { { 2, 2 }, { 3, 2, 2 } })
		b:act("random")
		expect(`{name}: Náhodně`, molos("T1"), { { 2, 2 }, {} })

		world:sit(c, 1, "T2")
		expect(`{name}: druhý stůl čeká`, sign("T2"), "Čeká hráč. Přisedni si!")
		c:act("start")
		expect(`{name}: druhý stůl s počítačem`, { sign("T2"), molos("T2") }, { "Hraje s počítačem", { { 3, 2, 2 }, {} } })
		expect(`{name}: první stůl beze změny`, { sign("T1"), molos("T1") }, { "Hraje se", { { 2, 2 }, {} } })
		expect(`{name}: dvě samostatné partie`, {
			world:state("T1") ~= world:state("T2"),
			world.match.match("T2").vsPlayer,
			world:state("T1").players[1].ships[1] ~= nil,
			#world:state("T2").players[1].ships,
		}, { true, false, true, 0 })
		expect(`{name}: každý vidí svou partii`, { c.payload.tableLevel, c.payload.phase, a.payload.phase }, { 1, "placing", "placing" })

		a:act("random")
		a:act("ready")
		b:act("ready")
		expect(`{name}: v souboji prázdná mola`, { a:phase(), molos("T1") }, { "battle", { {}, {} } })

		world:stand(c.player)
		expect(`{name}: odchod při rozmísťování`, { sign("T2"), molos("T2"), world:state("T2") }, { "Volno", full, nil })

		local done = playOut(world, { a, b }, {
			hitNumbers(world:state().players[2].ships),
			hitNumbers(world:state().players[1].ships),
		})
		expect(`{name}: dohráno`, done, true)
		expect(`{name}: po konci plná mola`, { sign("T1"), molos("T1") }, { "Hraje se", full })
		world:stand(a.player)
		expect(`{name}: jeden zůstal`, sign("T1"), "Čeká hráč. Přisedni si!")
		world:stand(b.player)
		expect(`{name}: oba odešli`, { sign("T1"), molos("T1") }, { "Volno", full })
	end

	-- Lodě hned po usednutí (lode-hned-po-usednuti)
	do
		local name = "Před startem, sám"
		local function sorted(ship: { string }): { string }
			local copy = table.clone(ship)
			table.sort(copy)
			return copy
		end
		local function molo(world: any, side: number): { number }
			local status = world.statuses[world.tableId]
			return if status then TableSign.ships(status, side) else {}
		end
		local function sign(world: any): string
			local status = world.statuses[world.tableId]
			return if status then Texts.SIGN[TableSign.code(status)] else ""
		end

		-- Tři lodě před startem: rovnou souboj se stejnými loděmi.
		local world = World.new({ level = 1 })
		local p = world:join("Seat1")
		world:sit(p, 1)
		expect(`{name}: po usednutí`, { p:phase(), p.payload.placing, p:info(), p.payload.secondsLeft }, { "idle", true, Texts.PLACE_PROMPT, nil })
		p:act("place", { row = 5, col = 9, vertical = false })
		expect(`{name}: první klepnutí položí trojku`, sorted(p.payload.ships[1]), { "5,10", "5,8", "5,9" })
		expect(`{name}: molo ubývá, cedulka stejná`, { molo(world, 1), molo(world, 2), sign(world) }, { { 2, 2 }, { 3, 2, 2 }, "Čeká hráč. Přisedni si!" })
		p:act("random")
		expect(`{name}: náhodně tři lodě`, { #p.payload.ships, p:info() }, { 3, Texts.SHIPS_READY_START })
		expect(`{name}: bez Hotovo`, p:buttons(), { "Otočit (neaktivní)", "Náhodně", "Začít znovu", "Vzít loď zpátky", "Hrát s počítačem", "Odejít" })
		local fleet = table.clone(p.payload.ships)
		p:act("ready")
		expect(`{name}: Hotovo před startem nic`, { p:phase(), world:state(), #p.payload.ships }, { "idle", nil, 3 })
		p:act("start")
		expect(`{name}: rovnou souboj`, { p:phase(), world:state().players[1].ships }, { "battle", fleet })
		expect(`{name}: koncept smazán`, molo(world, 1), {})

		-- Jedna loď: rozmísťování s odpočtem a loď zůstane.
		world = World.new({ level = 1 })
		p = world:join("Seat1")
		world:sit(p, 1)
		p:act("place", { row = 1, col = 1, vertical = false })
		p:act("start")
		expect(`{name}: jedna loď, rozmísťování`, { p:phase(), p.payload.secondsLeft, sorted(p.payload.ships[1]), p:buttons()[1] }, {
			"placing",
			Config.PLACING_SECONDS,
			{ "1,1", "1,2", "1,3" },
			"Otočit (2 naležato)",
		})

		-- Bez lodí jako dřív.
		world = World.new({ level = 1 })
		p = world:join("Seat1")
		world:sit(p, 1)
		p:act("start")
		expect(`{name}: bez lodí`, { p:phase(), #p.payload.ships, p.payload.secondsLeft }, { "placing", 0, Config.PLACING_SECONDS })

		-- Odchod před startem smaže lodě, výměna hráče na sedadle cizí lodě nedostane.
		world = World.new({ level = 1 })
		p = world:join("Seat1")
		world:sit(p, 1)
		p:act("place", { row = 1, col = 2, vertical = false })
		p:act("place", { row = 5, col = 5, vertical = false })
		world:stand(p.player)
		expect(`{name}: po odchodu plné molo`, molo(world, 1), { 3, 2, 2 })
		world:sit(p, 1)
		expect(`{name}: znovu usedne, prázdné moře`, #p.payload.ships, 0)
		p:act("place", { row = 1, col = 2, vertical = false })
		world:stand(p.player)
		local q = world:join("Novy")
		world:sit(q, 1)
		expect(`{name}: nový hráč na sedadle bez cizích lodí`, { #q.payload.ships, molo(world, 1) }, { 0, { 3, 2, 2 } })

		-- Podvržené polohy a úkony nic nezmění.
		q:act("place", { row = 1, col = 2, vertical = false })
		local before = table.clone(q.payload.ships)
		for _, bad in { { row = 11, col = 1 }, { row = "5", col = 5 }, { row = -1, col = 3 }, { col = 4 }, "text" } do
			q:act("place", bad)
		end
		q:act("move", { from = { row = 1, col = 1 }, to = { row = 0, col = 0 }, vertical = false })
		expect(`{name}: podvržené polohy`, world.match.match(world.tableId) == nil and #q.payload.ships == 1 and q.payload.ships[1][1] == before[1][1], true)

		-- Odpojení smaže lodě.
		world:quit(q)
		expect(`{name}: odpojení, plné molo`, molo(world, 1), { 3, 2, 2 })

		-- Klepnutí na moře soupeře před startem: jen zpráva na klientovi (Main.client), server nic nedostane.

		-- Hrát znovu po konci partie začíná prázdné. Během souboje clear a undo odmítnuty.
		world = World.new({ level = 2 })
		p = world:join("Seat1")
		world:sit(p, 1)
		p:act("random")
		p:act("start")
		local mine = table.clone(world:state().players[1].ships)
		p:act("clear")
		p:act("undo")
		expect(`{name}: v souboji clear a undo nic`, world:state().players[1].ships, mine)
		local done = playOut(world, { p }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: dohráno`, done, true)
		p:act("place", { row = 1, col = 2, vertical = false })
		expect(`{name}: po konci se nepokládá`, { p:phase(), p.payload.placing }, { "finished", nil })
		p:act("again")
		expect(`{name}: Hrát znovu prázdné`, { p:phase(), #p.payload.ships }, { "placing", 0 })
	end

	-- Scénáře startu s loděmi položenými před startem (tests/scenare.json, predStartem).
	do
		local data = serde.decode("json", fs.readFile("tests/scenare.json")).predStartem
		for _, case in data.starty do
			local world = World.new({ level = 1 })
			local p = world:join("Seat1")
			world:sit(p, 1)
			for _, cell in case.klepnuti do
				p:act("place", { row = cell[1], col = cell[2], vertical = false })
			end
			p:act("start")
			expect(`před startem: {case.nazev}`, { p:phase(), p.payload.secondsLeft, #p.payload.ships }, { case.faze, case.odpocet, case.lode })
		end
		expect("před startem: mezera Odejít", Config.LEAVE_GAP >= data.mezeraOdejit, true)
	end

	do
		local name = "Před startem, ve dvou"
		-- První má tři lodě, druhý přisedne bez lodí: první je hotový, souboj po Hotovo druhého.
		local world = World.new({ level = 2 })
		local a, b = world:join("Seat1"), world:join("Seat2")
		world:sit(a, 1)
		a:act("place", { row = 1, col = 2, vertical = false })
		a:act("place", { row = 5, col = 5, vertical = false })
		local secret = table.clone(a.payload.ships)
		world:sit(b, 2)
		local leaked = false
		for _, ship in secret do
			for _, cell in ship do
				for _, mine in b.payload.ships or {} do
					if table.find(mine, cell) then
						leaked = true
					end
				end
			end
		end
		expect(`{name}: druhý nevidí lodě prvního`, { b:phase(), b.payload.foeShips, #b.payload.ships, leaked }, { "placing", nil, 0, false })
		expect(`{name}: první s dvěma loděmi rozmisťuje dál`, { a:phase(), #a.payload.ships, a.payload.ready }, { "placing", 2, false })

		world = World.new({ level = 2 })
		a, b = world:join("Seat1"), world:join("Seat2")
		world:sit(a, 1)
		a:act("random")
		world:sit(b, 2)
		expect(`{name}: první hotový už při startu`, { a:phase(), a.payload.ready, a:info() }, { "placing", true, Texts.WAITING })
		b:act("random")
		b:act("ready")
		expect(`{name}: souboj po Hotovo druhého`, { a:phase(), b:phase() }, { "battle", "battle" })

		-- Po konci partie prvního s počítačem si přisedne druhý, položí tři lodě a oba klepnou na Hrát spolu.
		world = World.new({ level = 2 })
		local c, d = world:join("Seat1"), world:join("Seat2")
		world:sit(c, 1)
		c:act("random")
		c:act("start")
		expect(`{name}: první hraje s počítačem`, c:phase(), "battle")
		local done = playOut(world, { c }, { hitNumbers(world:state().players[2].ships) })
		expect(`{name}: dohráno`, done, true)
		world:advance(Config.CAPTAIN_STAY + 0.1) -- postava počítače odejde až po dopadu
		world:sit(d, 2)
		expect(`{name}: druhý smí pokládat`, { d:phase(), d.payload.reason, d.payload.placing }, { "idle", "together", true })
		d:act("random")
		d:act("start")
		c:act("again")
		expect(`{name}: druhý hotový, první rozmisťuje`, { c:phase(), c.payload.ready, #c.payload.ships, d.payload.ready }, { "placing", false, 0, true })
	end

	-- Plná zátoka: 6 stolů, 12 hráčů, střídají se. U T4 soupeř po 5 výstřelech odejde.
	-- Každý stav, který klient dostane, musí být z jeho stolu a bez nezasažených lodí soupeře (F2).
	do
		local name = "Plná zátoka"
		local world = World.new({ level = 2 })
		local ids = { "T1", "T2", "T3", "T4", "T5", "T6" }
		local seatOf: { [any]: { id: string, side: number } } = {}
		local foreign, leaks, received = {}, {}, 0

		-- Všechny řetězce v pohledu kromě vlastních lodí a výstřelů soupeře (jako F2 v invarianty.luau).
		local function strings(t: any, out: { string })
			for k, v in t do
				if type(v) == "table" then
					if k ~= "ships" and k ~= "foeShots" then
						strings(v, out)
					end
				elseif type(v) == "string" then
					table.insert(out, v)
				end
			end
		end

		local clients = {}
		for i, id in ids do
			for side = 1, 2 do
				local client = world:join(`{id}/{side}`)
				seatOf[client] = { id = id, side = side }
				local onState = client.onState
				client.onState = function(self: any, payload: any)
					received += 1
					local seat = seatOf[self]
					local state = world:state(seat.id)
					if payload and state then
						if serde.encode("json", payload.ships or {}) ~= serde.encode("json", state.players[seat.side].ships) then
							table.insert(foreign, `{seat.id}/{seat.side}`)
						end
						local hit: { [string]: boolean } = {}
						for _, shot in state.players[seat.side].shots do
							for _, cell in shot.hit do
								hit[cell] = true
							end
						end
						local found = {}
						strings(payload, found)
						for _, ship in state.players[3 - seat.side].ships do
							for _, cell in ship do
								if not hit[cell] and table.find(found, cell) and state.phase ~= "finished" then
									table.insert(leaks, `{seat.id}/{seat.side}: {cell}`)
								end
							end
						end
					end
					onState(self, payload)
				end
				clients[(i - 1) * 2 + side] = client
			end
		end
		for i, id in ids do
			local a, b = clients[i * 2 - 1], clients[i * 2]
			world:sit(a, 1, id)
			world:sit(b, 2, id)
			a:act("random")
			b:act("random")
			a:act("ready")
			b:act("ready")
		end
		local started = 0
		for _, id in ids do
			if world:state(id) and world:state(id).phase == "battle" then
				started += 1
			end
		end

		local plans, next = {}, {}
		for _, id in ids do
			local state = world:state(id)
			plans[id] = { hitNumbers(state.players[2].ships), hitNumbers(state.players[1].ships) }
			next[id] = { 1, 1 }
		end
		local t4Shots, left = 0, nil
		for _ = 1, 400 do
			local running = 0
			for i, id in ids do
				local state = world:state(id)
				if state and state.phase == "battle" then
					running += 1
					local side = state.turn
					local client = clients[(i - 1) * 2 + side]
					if client ~= left and client:myTurn() then
						local n = plans[id][side][next[id][side]]
						next[id][side] += 1
						client:fire(n)
						if id == "T4" then
							t4Shots += 1
							if t4Shots == 5 then
								left = clients[8]
								left:act("leave", nil, 0.1)
							end
						end
					end
				end
			end
			if running == 0 then
				break
			end
			world:advance(1)
		end
		local winners = {}
		for _, id in ids do
			local state = world:state(id)
			table.insert(winners, if state and state.phase == "finished" then state.winner else 0)
		end
		expect(`{name}: 6 partií začalo`, started, 6)
		expect(`{name}: všechny doběhly, u T4 vyhrál ten, kdo zůstal`, { winners[4], table.find(winners, 0) }, { 1, nil })
		expect(`{name}: nikdo nedostal stav cizího stolu`, { received > 100, foreign }, { true, {} })
		expect(`{name}: F2 v každém pohledu`, leaks, {})
	end
end
