--!strict
-- Hudba (hudba): MusicPlan, nastavení a kontrola zdrojů. Spouští tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local MusicPlan = require("../src/shared/MusicPlan")
local Texts = require("../src/client/Texts")

type Expect = (string, any, any) -> ()

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

return function(expect: Expect)
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).hudba

	for _, c in data.stav do
		local t = MusicPlan.target({ seated = c.sedi, effect = c.efekt, music = c.hudba, victory = c.vyhra })
		expect(`hudba: {c.nazev}`, { t.track, near(t.volume, c.hlasitost) }, { c.skladba, true })
		local v = MusicPlan.volumes(t)
		local silent = true
		for key, volume in v do
			if key ~= c.skladba and volume ~= 0 then
				silent = false
			end
		end
		expect(`hudba: {c.nazev}, ostatní skladby ticho`, silent, true)
	end
	expect("hudba: prolnutí a ztlumení", { Config.MUSIC.fade, Config.MUSIC.duck }, { data.prolnuti, data.ztlumeni })
	expect("hudba: výchozí nastavení zapnutá", Config.SETTINGS_DEFAULT.music, "on")
	-- Id skladeb: prázdné (hra bez hudby), nebo číslo assetu.
	local ids = true
	for _, key in { "bay", "table", "win" } do
		local id = (Config.MUSIC :: any)[key]
		ids = ids and type(id) == "string" and (id == "" or string.match(id, "^%d+$") ~= nil)
	end
	expect("hudba: id skladeb prázdné nebo číslo", ids, true)

	for lang, row in data.texty do
		local pack = Texts.packs[lang]
		expect(`hudba {lang}: texty v Nastavení`, { pack.SETTINGS_MUSIC, pack.MUSIC_ON, pack.MUSIC_OFF }, row)
	end

	-- Vítězná písnička: jen po výhře, jednou (bez smyčky), zvuk win v SOUNDS zůstane prázdný.
	local main = fs.readFile("src/client/Main.client.luau")
	expect("hudba: vítězná písnička jen po výhře", string.find(main, "if payload.won then%s*%-%-[^\n]*\n%s*musicState.victory = true") ~= nil, true)
	expect("hudba: zvuk win prázdný, nehrají dvě věci naráz", (Config.SOUNDS :: any).win.id, "")
	expect("hudba: vítězná písnička bez smyčky", string.find(fs.readFile("src/client/Music.luau"), 'player.Looping = key ~= "win"', 1, true) ~= nil, true)

	-- Zdroje: hudba jen přes AudioPlayer v Music.luau, žádný Sound. Server o hudbě nic neví.
	local source = fs.readFile("src/client/Music.luau")
	expect("hudba zdroje: AudioPlayer, Wire, AudioDeviceOutput", {
		string.find(source, 'Instance.new("AudioPlayer")', 1, true) ~= nil,
		string.find(source, 'Instance.new("Wire")', 1, true) ~= nil,
		string.find(source, 'Instance.new("AudioDeviceOutput")', 1, true) ~= nil,
		string.find(source, 'Instance.new("Sound")', 1, true) == nil,
	}, { true, true, true, true })
	local server = {}
	for _, file in fs.readDir("src/server") do
		local text = fs.readFile(`src/server/{file}`)
		if string.find(text, "MusicPlan", 1, true) or string.find(text, "Config.MUSIC", 1, true) or string.find(text, "AudioPlayer", 1, true) then
			table.insert(server, file)
		end
	end
	expect("hudba zdroje: server hudbu neřídí", server, {})
end
