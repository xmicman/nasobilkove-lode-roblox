--!strict
-- Testy barev moře. Spouští je tests/run.luau.
local SeaTheme = require("../src/shared/SeaTheme")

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
	for _, theme in { SeaTheme.more, SeaTheme.radar } :: { any } do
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
	expect("radar má obrys lodí", SeaTheme.isColor(SeaTheme.radar.shipOutline), true)
	expect("živé moře je bez obrysu", SeaTheme.more.shipOutline, nil)
	expect("lehký stůl", SeaTheme.forLevel(1).id, "more")
	expect("střední stůl", SeaTheme.forLevel(2).id, "more")
	expect("těžký stůl", SeaTheme.forLevel(3).id, "radar")
	expect("neznámý stůl", SeaTheme.forLevel(7).id, "more")
	expect("bez stolu", SeaTheme.forLevel(nil).id, "more")
	expect("kontrast bílé a černé", math.floor(SeaTheme.contrast("ffffff", "000000")), 21)
	expect("neplatná barva", SeaTheme.isColor("#fff"), false)
end
