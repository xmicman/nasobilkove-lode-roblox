--!strict
-- Tutoriál v první partii (tutorial): pořadí kroků, přeskočení splněného, počet míst, svícení po zásahu,
-- F1 a F2, uložení a hlášení na serveru, konec partie, hra ve dvou a měření. Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local MathUtils = require("../src/shared/MathUtils")
local MatchMessages = require("../src/client/MatchMessages")
local Progress = require("../src/shared/Progress")
local Texts = require("../src/client/Texts")
local Tutorial = require("../src/shared/Tutorial")
local World = require("./sim/World")

type Expect = (string, any, any) -> ()

local function sorted(list: { string }): { string }
	local out = table.clone(list)
	table.sort(out)
	return out
end

-- Místní stav klienta; výchozí: sedí, nemíří, nic nenapsal, nic nedopadlo.
local function loc(over: { [string]: any }?): Tutorial.Local
	local l: { [string]: any } = { seated = true, aimed = false, typed = false, landed = 0, firstAgo = nil, afterFirst = false }
	for k, v in over or {} do
		l[k] = v
	end
	return l :: any
end

local function shot(n: number, hit: { string }?): any
	return { number = n, hit = hit or {}, sunk = {} }
end

-- Krok a cíl (nebo "-" bez kroku).
local function now(view: any, l: Tutorial.Local, steps: number?): { any }
	local s = Tutorial.current(Tutorial.input(view, l), steps or 0)
	if not s then
		return { "-" }
	end
	return { s.step, s.text, s.target or "-" }
end

local function three(): { { string } }
	return { { "1,1", "1,2", "1,3" }, { "3,1", "3,2" }, { "5,1", "5,2" } }
end

return function(expect: Expect)
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).tutorial

	-- ---------- Texty ----------
	for lang, texts in data.texty do
		local pack = Texts.packs[lang]
		for key, want in texts do
			expect(`tutoriál {lang}: {key}`, pack[key], want)
			expect(`tutoriál {lang}: {key} nejvýš {data.nejdelsi_veta} znaků`, utf8.len(want) <= data.nejdelsi_veta, true)
		end
	end

	-- ---------- Pořadí na lehkém stole ----------
	expect("tutoriál: nesedí → ke stolu", now(nil, loc({ seated = false })), { "sedni", "TUT_SIT", "table" })
	local idle = { phase = "idle", tableLevel = 1, placing = true, canStart = true, ships = {} }
	expect("tutoriál: sedí bez lodí → Náhodně", now(idle, loc()), { "schovej", "TUT_HIDE", "random" })
	local idleFull = { phase = "idle", tableLevel = 1, placing = true, canStart = true, ships = three() }
	expect("tutoriál: lodě leží → Hrát", now(idleFull, loc()), { "zacni", "TUT_START", "start" })
	local placingFull = { phase = "placing", tableLevel = 1, ships = three(), ready = false }
	expect("tutoriál: rozmísťování s loděmi → Hotovo", now(placingFull, loc()), { "zacni", "TUT_READY", "ready" })
	expect("tutoriál: hotový čeká na soupeře → nic", now({ phase = "placing", tableLevel = 1, ships = three(), ready = true }, loc()), { "-" })
	local myTurn = { phase = "battle", tableLevel = 1, yourTurn = true, ships = three(), shots = {} }
	expect("tutoriál lehký: na tahu → vyber číslo", now(myTurn, loc()), { "vyber", "TUT_PICK_EASY", "foeSea" })
	expect("tutoriál lehký: zamířeno → výstřel", now(myTurn, loc({ aimed = true })), { "vystrel", "TUT_FIRE", "fire" })
	expect("tutoriál: soupeř na tahu → nic", now({ phase = "battle", tableLevel = 1, yourTurn = false, ships = three(), shots = {} }, loc()), { "-" })

	-- ---------- Střední a těžký stůl ----------
	for _, level in { 2, 3 } do
		local v = { phase = "battle", tableLevel = level, yourTurn = true, ships = three(), shots = {} }
		expect(`tutoriál stůl {level}: bez míření`, now(v, loc()), { "vyber", "TUT_PICK", "foeSea" })
		expect(`tutoriál stůl {level}: zamířeno → klávesnice`, now(v, loc({ aimed = true })), { "napis", "TUT_TYPE", "keypad" })
		expect(`tutoriál stůl {level}: číslice → Vystřelit`, now(v, loc({ aimed = true, typed = true })), { "vystrel", "TUT_FIRE", "fire" })
	end

	-- ---------- Přeskočení splněného ----------
	do
		-- Střední stůl: bez míření napíše 24 a vystřelí. Střela letí, nic se neukáže.
		local v = { phase = "battle", tableLevel = 2, yourTurn = false, ships = three(), shots = { shot(24) } }
		local input = Tutorial.input(v, loc({ typed = false }))
		local done = Tutorial.completed(input, 0)
		expect("tutoriál: výstřel bez míření splní vyber, napiš i vystřel", {
			Tutorial.has(done, "vyber"),
			Tutorial.has(done, "napis"),
			Tutorial.has(done, "vystrel"),
		}, { true, true, true })
		expect("tutoriál: během letu nic", now(v, loc()), { "-" })
		expect("tutoriál: po dopadu počet míst", now(v, loc({ landed = 1, firstAgo = 0.5 })), { "mista", "tutSpots", "-" })
		-- Lodě ručně: stejné jako Náhodně.
		local manual = Tutorial.completed(Tutorial.input(idleFull, loc()), Tutorial.bit("sedni"))
		expect("tutoriál: lodě ručně splní schovej", Tutorial.has(manual, "schovej"), true)
		-- Splněný krok se neukáže, i když jeho podmínka zase platí (znovu u stolu bez lodí).
		expect("tutoriál: splněný krok se neopakuje", now(idle, loc(), Tutorial.bit("sedni") + Tutorial.bit("schovej")), { "-" })
	end

	-- ---------- Počet míst ----------
	for _, c in data.mista do
		local v = { phase = "battle", tableLevel = 1, yourTurn = false, ships = three(), shots = { shot(c.cislo) } }
		local s = Tutorial.current(Tutorial.input(v, loc({ landed = 1, firstAgo = 1 })), 0) :: Tutorial.Step
		expect(`tutoriál místa {c.cislo}: počet a políčka`, { s.count, sorted(s.glow) }, { c.pocet, sorted(c.policka) })
		for _, lang in { "cs", "en" } do
			if c[lang] then
				local pack = Texts.packs[lang]
				local text = if s.text == "tutSpots" then pack.tutSpots(s.count) else pack[s.text]
				expect(`tutoriál místa {c.cislo} {lang}`, text, c[lang])
			end
		end
	end
	do
		local v = { phase = "battle", tableLevel = 1, yourTurn = false, ships = three(), shots = { shot(24) } }
		expect("tutoriál místa: po 4 s zmizí", now(v, loc({ landed = 1, firstAgo = Config.TUTORIAL.infoSeconds })), { "-" })
		expect("tutoriál místa: zmizí, když hráč zamíří", now(v, loc({ landed = 1, firstAgo = 1, afterFirst = true })), { "-" })
	end

	-- ---------- Trefa: svítí jen neodkrytí sousedé ----------
	do
		local shots = {}
		for _, s in data.trefa.vystrely do
			table.insert(shots, shot(s.cislo, s.zasahy))
		end
		for level = 1, 3 do
			local v = { phase = "battle", tableLevel = level, yourTurn = true, ships = three(), shots = shots }
			local s = Tutorial.current(Tutorial.input(v, loc({ landed = 2, firstAgo = 10 })), 0) :: Tutorial.Step
			expect(`tutoriál trefa stůl {level}`, { s.step, s.text, sorted(s.glow) }, { "trefa", "TUT_HIT", sorted(data.trefa.svit) })
		end
		local after = table.clone(shots)
		table.insert(after, shot(30))
		local v = { phase = "battle", tableLevel = 1, yourTurn = false, ships = three(), shots = after }
		local done = Tutorial.completed(Tutorial.input(v, loc({ landed = 2, firstAgo = 10 })), 0)
		expect("tutoriál trefa: dalším výstřelem dokončený", Tutorial.finished(done), true)
	end

	-- ---------- F2 a F1 ----------
	do
		-- Stejné vlastní výstřely, jinak rozmístěné nezasažené lodě soupeře a jiné jeho výstřely.
		local own = { shot(20), shot(24, { "6,4" }) }
		local a = { phase = "battle", tableLevel = 2, yourTurn = true, ships = three(), shots = own,
			foe = "computer", foeShots = {}, foeShips = { { "6,4", "7,4" }, { "1,9", "1,10" }, { "9,1", "10,1" } } }
		local b = { phase = "battle", tableLevel = 2, yourTurn = true, ships = three(), shots = own,
			foe = "player", foeShots = { shot(12) }, foeShips = { { "6,4", "6,3", "6,2" }, { "3,9", "4,9" }, { "10,5", "10,6" } }, foeReady = true }
		local la = loc({ landed = 2, firstAgo = 10 })
		local sa = Tutorial.current(Tutorial.input(a, la), 0)
		local sb = Tutorial.current(Tutorial.input(b, la), 0)
		expect("F2: tutoriál stejný při jiných lodích soupeře", serde.encode("json", sa) == serde.encode("json", sb), true)
		expect("F2: vstup tutoriálu bez soupeře", serde.encode("json", Tutorial.input(a, la)) == serde.encode("json", Tutorial.input(b, la)), true)
		local src = fs.readFile("src/shared/Tutorial.luau")
		expect("F2: Tutorial.luau nečte pole soupeře", { string.find(src, "%.foe"), string.find(src, "%[\"foe") }, { nil, nil })
		local rules = {}
		for _, path in { "src/shared/GameLogic.luau", "src/shared/TableMatch.luau", "src/shared/ComputerCaptain.luau", "src/shared/Placement.luau" } do
			if string.find(string.lower(fs.readFile(path)), "tutorial", 1, true) then
				table.insert(rules, path)
			end
		end
		expect("F1: pravidla a počítač nečtou tutoriál", rules, {})
	end

	-- ---------- Jedna hláška najednou (MatchMessages) ----------
	do
		local payload = { phase = "battle", tableLevel = 2, yourTurn = true, ships = three(), shots = {}, foe = "computer" }
		local base: any = { tapToFire = false, touch = true, message = "", hints = {} }
		local function info(ctx: any): string
			return MatchMessages.panel(payload, ctx).info
		end
		local withTut = table.clone(base)
		withTut.tutorial = Texts.TUT_TYPE
		withTut.message = "Počítač vystřelil číslo 40. Jen voda. Jsi na tahu!"
		expect("tutoriál: věta nahradí hlášku partie", info(withTut), Texts.TUT_TYPE)
		local wrong = table.clone(withTut)
		wrong.message = Texts.WRONG_ANSWER
		wrong.notice = true
		expect("tutoriál: chybný výsledek má přednost", info(wrong), Texts.WRONG_ANSWER)
		local hinted = table.clone(withTut)
		hinted.hints = { "6 řad po 5" }
		expect("tutoriál: nápověda zůstává pod větou", info(hinted), `{Texts.TUT_TYPE}\n6 řad po 5`)
	end

	-- ---------- Server: uložení, hlášení, konec ----------
	local T = Config.MEASURE
	local function tutorialEvents(world: any, name: string): { { string } }
		local out = {}
		for _, s in world.sent do
			if s.kind == "event" and s.name == T.events.tutorial and s.player == name then
				table.insert(out, s.fields)
			end
		end
		return out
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

	do
		local world = World.new({ measure = "record" })
		world.store:update("u50", function()
			local s = Progress.new()
			s.coins = 900
			return s
		end)
		local old = world:join("Stary", 50)
		local anna = world:join("Anna")
		expect("tutoriál: nový hráč ho má", { anna.summary.tutorial, anna.summary.tutorialSteps }, { true, 0 })
		expect("tutoriál: dřívější hráč ho nemá", old.summary.tutorial, false)
		expect("tutoriál: dřívějšímu hráči nejde ukončit", old:tutorial({ kind = "close" }), false)

		-- Podvržená hlášení se zahodí.
		for i, bad in data.podvrzene do
			expect(`tutoriál: podvržené hlášení {i}`, anna:tutorial(bad), false)
		end
		expect("tutoriál: krok 1", anna:tutorial({ kind = "step", step = 1 }), true)
		expect("tutoriál: hlášení hned po sobě se zahodí", anna:tutorial({ kind = "step", step = 2 }, 0.05), false)
		expect("tutoriál: krok 2", anna:tutorial({ kind = "step", step = 2 }), true)
		expect("tutoriál: kroky v souhrnu", anna.summary.tutorialSteps, 3)
		expect("tutoriál: hlášení nemění mince ani nic jiného", { anna.summary.earned, anna.summary.wins, #anna.summary.cards }, { 0, 0, 0 })

		-- Odpojení a nové připojení: kroky zůstanou.
		local id = anna.player.id
		world:quit(anna)
		world:advance(1)
		local again = world:join("Anna", id)
		expect("tutoriál: po novém připojení běží se splněnými kroky", { again.summary.tutorial, again.summary.tutorialSteps }, { true, 3 })
		-- Trychtýř beze změny: hráč bez postupu (stav tutoriálu se nepočítá) přijde znovu jako nový, jako dřív.
		expect("tutoriál: trychtýř jako bez tutoriálu", steps(world, "Anna"), { 1, 1 })

		-- Dokončení jen se splněným krokem trefy.
		expect("tutoriál: dokončení bez trefy se zahodí", again:tutorial({ kind = "done" }), false)
		for step = 3, 8 do
			again:tutorial({ kind = "step", step = step })
		end
		expect("tutoriál: dokončení", again:tutorial({ kind = "done" }), true)
		expect("tutoriál: po dokončení neběží", again.summary.tutorial, false)
		expect("tutoriál: měření dokončený, nový hráč", tutorialEvents(world, "Anna"), { { T.tutorialEnds.done, T.tutorialOrigins.new } })

		-- Zapnutí z Nastavení a zavření křížkem.
		expect("tutoriál: zapnutí z Nastavení", again:tutorial({ kind = "restart" }), true)
		expect("tutoriál: znovu od začátku", { again.summary.tutorial, again.summary.tutorialSteps }, { true, 0 })
		expect("tutoriál: zavření", again:tutorial({ kind = "close" }), true)
		expect("tutoriál: měření zavřený, Nastavení", tutorialEvents(world, "Anna")[2], { T.tutorialEnds.closed, T.tutorialOrigins.again })
	end

	-- Konec první dohrané partie: nedokončený. Odchod uprostřed nic neukončí.
	do
		local world = World.new({ measure = "record" })
		local ben = world:join("Ben")
		world:sit(ben, 1)
		ben:act("start")
		ben:act("random")
		ben:act("ready")
		world:stand(ben.player)
		expect("tutoriál: odchod uprostřed ho neukončí", { ben.summary.tutorial, #tutorialEvents(world, "Ben") }, { true, 0 })
		world:sit(ben, 1)
		ben:act("start")
		ben:act("random")
		ben:act("ready")
		-- Dohraje partii: střílí všechna čísla, dokud partie neskončí.
		local numbers = MathUtils.tableNumbers()
		local i = 1
		for _ = 1, 3000 do
			local state = world:state()
			if not state or state.phase == "finished" then
				break
			end
			if state.turn == 1 and ben:myTurn() then
				ben:fire(numbers[i])
				i += 1
			else
				world:advance(1)
			end
		end
		expect("tutoriál: po dohrané partii skončí", ben.summary.tutorial, false)
		expect("tutoriál: měření nedokončený", tutorialEvents(world, "Ben"), { { T.tutorialEnds.unfinished, T.tutorialOrigins.new } })
		expect("tutoriál: trychtýř stejný jako bez tutoriálu", steps(world, "Ben"), { 1, 2, 3, 4, 5, 6, 7 })
	end

	-- Zapnutí z Nastavení uprostřed partie: ta partie ho neukončí, až další.
	do
		local world = World.new({ measure = "record" })
		local eva = world:join("Eva")
		eva:tutorial({ kind = "close" })
		world:sit(eva, 1)
		eva:act("start")
		eva:tutorial({ kind = "restart" })
		local state = world:state()
		expect("tutoriál z Nastavení běží", { eva.summary.tutorial, state ~= nil }, { true, true })
	end

	-- Hra ve dvou: každý podle svého pohledu, limit tahu beze změny.
	do
		local world = World.new({ measure = "record" })
		world.store:update("u60", function()
			local s = Progress.new()
			s.wins = 3
			return s
		end)
		local nova = world:join("Nova")
		local stary = world:join("Stary", 60)
		world:sit(nova, 1)
		world:sit(stary, 2)
		nova:act("start")
		stary:act("start")
		nova:act("random")
		stary:act("random")
		nova:act("ready")
		stary:act("ready")
		local function step(client: any): string
			if not client.summary.tutorial then
				return "-"
			end
			local s = Tutorial.current(Tutorial.input(client.payload, loc()), client.summary.tutorialSteps)
			return if s then s.step else "-"
		end
		local first = if nova.payload and nova.payload.yourTurn then nova else stary
		local second = if first == nova then stary else nova
		expect("tutoriál ve dvou: jen nový hráč", { nova.summary.tutorial, stary.summary.tutorial }, { true, false })
		expect("tutoriál ve dvou: na tahu", step(first), if first == nova then "vyber" else "-")
		expect("tutoriál ve dvou: druhý", step(second), "-")
		expect("tutoriál ve dvou: limit tahu stejný", { Config.TURN_WARN, Config.TURN_FORFEIT }, { 60, 60 })
	end
end
