--!strict
-- Testy barev moře. Spouští je tests/run.luau.
local Config = require("../src/shared/Config")
local SeaTheme = require("../src/shared/SeaTheme")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local scenarios = serde.decode("json", fs.readFile("tests/scenare.json"))

-- Dvojice text a jeho výplň nebo obrys, které musí být čitelné (kontrast aspoň 4,5).
local READABLE = {
	{ "text", "textStroke" },
	{ "edgeText", "edge" },
	{ "goalText", "goal" },
	{ "runText", "run" },
	{ "blockText", "blockStroke" },
	{ "missRing", "miss" },
}

return function(expect: (string, any, any) -> ())
	local all: { any } = { SeaTheme.more, SeaTheme.radar }
	for _, c in Config.SEA_COLORS do
		local theme = SeaTheme.colors[c.id]
		expect(`barva {c.id} má podobu moře`, theme ~= nil, true)
		if theme and theme ~= SeaTheme.more then
			table.insert(all, theme)
		end
	end
	for _, theme in all do
		local missing = {}
		for _, k in SeaTheme.COLOR_KEYS do
			if not SeaTheme.isColor(theme[k]) then
				table.insert(missing, k)
			end
		end
		expect(`{theme.id}: všechny barvy platné`, missing, {})
		local g = theme.glowTransparency
		expect(
			`{theme.id}: zesvětlení ve třech stupních`,
			#g == 3 and g[1] > g[2] and g[2] > g[3] and g[3] > 0 and g[1] < 1,
			true
		)
		expect(`{theme.id}: průhlednost linek`, type(theme.lineTransparency) == "number" and theme.lineTransparency >= 0 and theme.lineTransparency < 1, true)
		for _, pair in READABLE do
			local c = SeaTheme.contrast(theme[pair[1]], theme[pair[2]])
			expect(`{theme.id}: kontrast {pair[1]} na {pair[2]} ({string.format("%.1f", c)})`, c >= 4.5, true)
		end
	end
	-- Barvy za mince: stavy výstřelů proti vodě aspoň tak čitelné jako na modrém moři.
	for _, c in Config.SEA_COLORS do
		local theme: any = SeaTheme.colors[c.id]
		if theme and theme ~= SeaTheme.more then
			for _, k in { "miss", "hit", "sunk" } do
				local base = SeaTheme.contrast(SeaTheme.more.water, (SeaTheme.more :: any)[k])
				local got = SeaTheme.contrast(theme.water, theme[k])
				expect(`{c.id}: {k} proti vodě ({string.format("%.2f", got)} ≥ {string.format("%.2f", base)})`, got >= base, true)
			end
			expect(`{c.id}: bez obrysu lodí`, theme.shipOutline, nil)
			expect(`{c.id} na lehkém stole`, SeaTheme.forLevel(1, c.id).id, c.id)
			expect(`{c.id} na těžkém stole je radar`, SeaTheme.forLevel(3, c.id).id, "radar")
		end
	end
	expect("neznámá barva je modré moře", SeaTheme.forLevel(2, "zlato").id, "more")
	expect("modré moře", SeaTheme.forLevel(2, "modre").id, "more")
	expect("radar má obrys lodí", SeaTheme.isColor(SeaTheme.radar.shipOutline), true)
	expect("živé moře je bez obrysu", SeaTheme.more.shipOutline, nil)
	expect("lehký stůl", SeaTheme.forLevel(1).id, "more")
	expect("střední stůl", SeaTheme.forLevel(2).id, "more")
	expect("těžký stůl", SeaTheme.forLevel(3).id, "radar")
	expect("neznámý stůl", SeaTheme.forLevel(7).id, "more")
	expect("bez stolu", SeaTheme.forLevel(nil).id, "more")
	-- Čitelná čísla na zesvětlení (citelna-cisla): na stupních 1 až 3 kontrast čísla proti políčku.
	local sc = scenarios.citelna_cisla
	for _, theme in all do
		for level = 1, 3 do
			local text = SeaTheme.label(theme, level)
			local c = SeaTheme.contrast(text, SeaTheme.glowColor(theme, level))
			expect(`{theme.id}: číslo na zesvětlení {level} ({string.format("%.1f", c)})`, c >= sc.kontrast_min, true)
		end
		expect(`{theme.id}: bez zesvětlení beze změny`, { SeaTheme.label(theme, 0) }, { theme.text, theme.textStroke })
	end
	for _, case in sc.pripady do
		local theme = SeaTheme.forLevel(1, case.more)
		local text = SeaTheme.label(theme, case.stupen)
		local dark = SeaTheme.contrast(text, "000000") < SeaTheme.contrast(text, "ffffff")
		expect(`čísla: {case.nazev}`, dark, case.tmave)
	end
	expect("čísla: zabírají aspoň 70 % výšky políčka", Config.CELL_TEXT.height >= sc.vyska_min, true)
	expect("čísla: na stupni 3 se vejdou do políčka", Config.CELL_TEXT.height + 3 * Config.CELL_TEXT.grow <= 1, true)
	expect("čísla: deska vyplní volnou plochu", Config.CAMERA_FILL, sc.fill)
	expect("míchání barev", SeaTheme.blend("000000", "ffffff", 0.5), "808080")
	expect("kontrast bílé a černé", math.floor(SeaTheme.contrast("ffffff", "000000")), 21)
	expect("neplatná barva", SeaTheme.isColor("#fff"), false)
end
