--!strict
-- Měření hry (mereni-hry): pořadí kroků trychtýře, každý jednou, události partie, soukromí polí,
-- podvržená hlášení, U2 a výpadek měření. Skutečné TableMatch, ProfileCore a Measure v simulaci.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local MathUtils = require("../src/shared/MathUtils")
local Progress = require("../src/shared/Progress")
local World = require("./sim/World")

type Expect = (string, any, any) -> ()

-- Čísla, která zasáhnou všechna políčka lodí.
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

-- Hráč střílí na lodě soupeře (strana 3 - side), dokud partie neskončí.
local function playOut(world: any, client: any, side: number): boolean
	local plan = hitNumbers(world:state().players[3 - side].ships)
	local i = 1
	for _ = 1, 2000 do
		local state = world:state()
		if not state or state.phase == "finished" then
			return state ~= nil
		end
		if state.turn == side and client:myTurn() then
			client:fire(plan[i])
			i += 1
		else
			world:advance(1)
		end
	end
	return false
end

local function steps(world: any, name: string): { number }
	local out = {}
	for _, s in world.sent do
		if s.kind == "step" and s.player == name then
			table.insert(out, s.number)
		end
	end
	return out
end

local function events(world: any, name: string?, event: string?): { any }
	local out = {}
	for _, s in world.sent do
		if s.kind == "event" and (name == nil or s.player == name) and (event == nil or s.name == event) then
			table.insert(out, s)
		end
	end
	return out
end

return function(expect: Expect)
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).mereni
	local M = Config.MEASURE

	expect("měření: názvy kroků", M.steps, data.kroky)
	local names = {}
	for _, key in { "start", "finish", "left", "mistakes", "album", "tutorial" } do
		table.insert(names, M.events[key])
	end
	expect("měření: názvy událostí", names, data.udalosti)

	-- Nový hráč: příchod, usednutí, první loď ručně, zbytek Náhodně, výstřel se zásahem,
	-- dohraná partie a druhá partie. Pak vstane, znovu usedne a hraje: nic se neopakuje.
	do
		local world = World.new({ measure = "record" })
		local anna = world:join("Anna")
		expect("měření nový hráč: po příchodu krok 1", steps(world, "Anna"), { 1 })
		world:sit(anna, 1)
		anna:act("place", { row = 1, col = 1, vertical = false })
		expect("měření nový hráč: první loď", steps(world, "Anna"), { 1, 2, 3 })
		anna:act("random")
		anna:act("start")
		anna:act("ready")
		expect("měření nový hráč: dohraje partii", playOut(world, anna, 1), true)
		anna:act("again")
		expect("měření nový hráč: kroky 1 až 8 v pořadí, každý jednou", steps(world, "Anna"), { 1, 2, 3, 4, 5, 6, 7, 8 })
		world:stand(anna.player)
		world:sit(anna, 1)
		anna:act("start")
		anna:act("random")
		anna:act("ready")
		playOut(world, anna, 1)
		expect("měření nový hráč: opakované kroky se neposílají", #steps(world, "Anna"), 8)
		local starts = events(world, "Anna", M.events.start)
		expect("měření: začátek partie s počítačem na lehkém stole", starts[1].fields, { "Obtížnost - 1", "Soupeř - počítač" })
		expect("měření: konec partie", events(world, "Anna", M.events.finish)[1].fields, { "Obtížnost - 1", "Soupeř - počítač" })
	end

	-- Náhodné rozmístění: kroky 3 a 4 najednou, v tomto pořadí.
	do
		local world = World.new({ measure = "record" })
		local ben = world:join("Ben")
		world:sit(ben, 1)
		ben:act("random")
		expect("měření Náhodně: kroky 3 a 4", steps(world, "Ben"), { 1, 2, 3, 4 })
	end

	-- Kroky se nepřeskakují: kdo první partii nedohraje a začne druhou, krok 8 nepošle (chybí 7).
	do
		local world = World.new({ measure = "record" })
		local eva = world:join("Eva")
		world:sit(eva, 1)
		eva:act("start")
		eva:act("random")
		eva:act("ready")
		world:stand(eva.player)
		world:sit(eva, 1)
		eva:act("start")
		expect("měření: druhá partie bez dohrané první nepošle krok 8", steps(world, "Eva"), { 1, 2, 3, 4 })
	end

	-- Vracející se hráč: žádný krok trychtýře, události partie ano.
	do
		local world = World.new({ measure = "record", level = 2 })
		world.store:update("u5", function()
			local s = Progress.new()
			s.coins = 120
			s.wins = 2
			return s
		end)
		local cyril = world:join("Cyril", 5)
		world:sit(cyril, 1)
		cyril:act("start")
		cyril:act("random")
		cyril:act("ready")
		playOut(world, cyril, 1)
		expect("měření vracející se hráč: žádný krok", steps(world, "Cyril"), {})
		expect("měření vracející se hráč: začátek a konec partie", #events(world, "Cyril", M.events.start) + #events(world, "Cyril", M.events.finish), 2)
		expect("měření: střední stůl", events(world, "Cyril", M.events.start)[1].fields[1], "Obtížnost - 2")
	end

	-- Odchod uprostřed: souboj dvou hráčů na těžkém stole, odchod při rozmísťování.
	do
		local world = World.new({ measure = "record", level = 3 })
		local a, b = world:join("A"), world:join("B")
		world:sit(a, 1)
		world:sit(b, 2)
		a:act("random")
		b:act("random")
		a:act("ready")
		b:act("ready")
		world:stand(a.player)
		local left = events(world, "A", M.events.left)
		expect("měření odchod: jedna událost", #left, 1)
		expect("měření odchod: pole", left[1].fields, { "Obtížnost - 3", "Soupeř - hráč", "Fáze - souboj" })
		playOut(world, b, 2)
		expect("měření odchod: konec partie jen za toho, kdo zůstal", { #events(world, "A", M.events.finish), #events(world, "B", M.events.finish) }, { 0, 1 })

		local c = world:join("C")
		world:sit(c, 1, "T2")
		c:act("start")
		world:stand(c.player)
		local placing = events(world, "C", M.events.left)
		expect("měření odchod při rozmísťování", placing[1].fields, { "Obtížnost - 3", "Soupeř - počítač", "Fáze - rozmísťování" })
	end

	-- Chybné výsledky: jedno hlášení po konci partie. Podvržená a opakovaná hlášení se zahodí.
	-- U2: stejná partie s hlášením i bez něj má stejný stav partie i postup.
	do
		local function game(report: boolean): (any, any)
			local world = World.new({ measure = "record", seed = 11 })
			local d = world:join("D")
			world:sit(d, 1)
			d:act("start")
			d:act("random")
			d:act("ready")
			d:act("mistakes", { number = 2 }) -- ještě před koncem: zahodí se
			playOut(world, d, 1)
			if report then
				for _, bad in data.podvrzene do
					d:act("mistakes", { number = bad }, 1.1)
				end
				d:act("mistakes", { count = 3 }, 1.1)
				d:act("mistakes", { number = 3 }, 1.1)
				d:act("mistakes", { number = 4 }, 1.1)
			end
			local result = serde.encode("json", { world:state(), world.profile.state(d.player) })
			return world, result
		end
		local world, withReport = game(true)
		local mistakes = events(world, "D", M.events.mistakes)
		expect("měření chybné výsledky: jedna událost s hodnotou 3", #mistakes, 1)
		expect("měření chybné výsledky: hodnota a pole", { mistakes[1].number, mistakes[1].fields }, { 3, { "Obtížnost - 1" } })
		local _, without = game(false)
		expect("U2: hlášení chybných výsledků nic nemění", withReport == without, true)

		-- Podvržená hlášení bez platného: nic se nepošle.
		local w2 = World.new({ measure = "record", seed = 11 })
		local e = w2:join("E")
		w2:sit(e, 1)
		e:act("start")
		e:act("random")
		e:act("ready")
		playOut(w2, e, 1)
		for _, bad in data.podvrzene do
			e:act("mistakes", { number = bad }, 1.1)
		end
		e:act("mistakes", "abc", 1.1)
		e:act("mistakes", { number = 0 }, 1.1)
		expect("měření podvržená hlášení: nic se nepošle", #events(w2, "E", M.events.mistakes), 0)
	end

	-- Album: 5× za 2 s jedna událost, po 10 s další.
	do
		local world = World.new({ measure = "record" })
		local f = world:join("F")
		local measure = world.measure :: any
		local album = data.album
		for _ = 1, album.otevreni do
			world:advance(album.sekund / album.otevreni)
			measure.album(f.player)
		end
		expect("měření album: 5× za 2 s jedna událost", #events(world, "F", M.events.album), album.udalosti)
		world:advance(M.albumCooldown)
		measure.album(f.player)
		expect("měření album: po 10 s další", #events(world, "F", M.events.album), 2)
	end

	-- Soukromí a limity: 6 partií, pole jen z povolených hodnot, nejvýš 3, nejvýš 6 názvů událostí.
	do
		local all = {}
		for level = 1, 3 do
			local world = World.new({ measure = "record", level = level, seed = 20 + level })
			local g, h = world:join("G"), world:join("H")
			world:sit(g, 1)
			g:act("start")
			g:act("random")
			g:act("ready")
			playOut(world, g, 1)
			g:act("mistakes", { number = level }, 1.1)
			world:sit(h, 1, "T2")
			local i = world:join("I")
			world:sit(i, 2, "T2")
			h:act("random")
			i:act("random")
			h:act("ready")
			i:act("ready")
			world:stand(i.player)
			for _, s in world.sent do
				table.insert(all, s)
			end
		end
		local badFields, tooMany, eventNames = {}, 0, {}
		for _, s in all do
			if #s.fields > data.nejvic_poli then
				tooMany += 1
			end
			for _, v in s.fields do
				if not table.find(data.pole, v) then
					table.insert(badFields, v)
				end
			end
			if s.kind == "event" and not table.find(eventNames, s.name) then
				table.insert(eventNames, s.name)
			end
			if s.kind == "step" and M.steps[s.number] ~= s.name then
				table.insert(badFields, s.name)
			end
		end
		expect("měření soukromí: pole jen z povolených hodnot", badFields, {})
		expect("měření soukromí: nejvýš 3 pole", tooMany, 0)
		local known = true
		for _, n in eventNames do
			known = known and table.find(data.udalosti, n) ~= nil
		end
		expect("měření: nejvýš 6 názvů událostí, všechny známé", { #eventNames <= data.nejvic_nazvu, known }, { true, true })
		-- Nedohraný tutoriál nových hráčů skončí s první dohranou partií (událost Tutorial).
		expect("měření: proběhly všechny druhy událostí kromě alba", #eventNames, 5)
	end

	-- Výpadek: odeslání vždy selže, partie proběhne stejně jako bez měření.
	do
		local function game(measure: string?): string
			local world = World.new({ measure = measure, seed = 31 })
			local j = world:join("J")
			world:sit(j, 1)
			j:act("start")
			j:act("random")
			j:act("ready")
			playOut(world, j, 1)
			j:act("mistakes", { number = 3 }, 1.1)
			return serde.encode("json", { world:state(), world.profile.state(j.player) })
		end
		expect("měření výpadek: partie stejná jako bez měření", game("fail") == game(nil), true)
		expect("měření: partie stejná s měřením i bez něj", game("record") == game(nil), true)
	end

	-- Zdroje: AnalyticsService jen v MeasureService, tam IsStudio a pcall. Klient a src/shared nic.
	do
		local found = {}
		for _, dir in { "src/client", "src/shared", "src/server" } do
			for _, file in fs.readDir(dir) do
				local path = `{dir}/{file}`
				if fs.isFile(path) and (string.find(fs.readFile(path), "AnalyticsService:", 1, true) or string.find(fs.readFile(path), "GetService(\"AnalyticsService\")", 1, true)) then
					table.insert(found, path)
				end
			end
		end
		expect("měření zdroje: AnalyticsService jen v MeasureService", found, { "src/server/MeasureService.luau" })
		local source = fs.readFile("src/server/MeasureService.luau")
		expect("měření zdroje: nic ve Studiu, pcall, nové vlákno", {
			string.find(source, "IsStudio()", 1, true) ~= nil,
			string.find(source, "pcall(", 1, true) ~= nil,
			string.find(source, "task.spawn(", 1, true) ~= nil,
			string.find(source, "UserId", 1, true) == nil,
			string.find(source, "HttpService", 1, true) == nil,
		}, { true, true, true, true, true })
	end
end
