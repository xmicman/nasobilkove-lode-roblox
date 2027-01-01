--!strict
-- Teplé barvy zátoky (vzhled-sveta): paleta z Config.WORLD_COLORS, WorldPalette.plan na skutečném
-- modelu zátoky a pojistka, že moře na stole zůstane nejvýraznější.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local SeaTheme = require("../src/shared/SeaTheme")
local WorldPalette = require("../src/shared/WorldPalette")

type Expect = (string, any, any) -> ()

local function hex(c: WorldPalette.RGB): string
	return string.format("%02x%02x%02x", math.round(c.r * 255), math.round(c.g * 255), math.round(c.b * 255))
end

return function(expect: Expect)
	local max: number = Config.WORLD_MAX_SATURATION
	local _, table_s, table_v = WorldPalette.hsv(WorldPalette.fromHex(SeaTheme.forLevel(1, nil).water))

	-- Paleta: sytost pod stropem, teplé dřevo a písek, voda kolem ostrůvků méně sytá a tmavší než moře na stole.
	local over, cold = {}, {}
	for key, value in Config.WORLD_COLORS do
		local h, s = WorldPalette.hsv(WorldPalette.fromHex(value))
		if s > max then
			table.insert(over, `{key} {value} {s}`)
		end
		if (key == "sand" or key == "wood" or key == "trunk") and (h < 20 or h > 50) then
			table.insert(cold, `{key} {value} {h}`)
		end
	end
	table.sort(over)
	table.sort(cold)
	expect("svět: sytost palety nanejvýš strop", { max <= 0.65, over }, { true, {} })
	expect("svět: písek, dřevo a kmen teplé (odstín 20° až 50°)", cold, {})
	local _, water_s, water_v = WorldPalette.hsv(WorldPalette.fromHex(Config.WORLD_COLORS.water))
	expect("svět: moře na stole sytější a jasnější než voda kolem ostrůvků", { table_s > water_s, table_v > water_v, table_s > max }, { true, true, true })
	expect("svět: moře na stole je modré moře", { SeaTheme.forLevel(1, nil).water }, { "1fc3d2" })

	-- Skutečný model zátoky: které díly se přebarví a jak.
	local model = serde.decode("json", fs.readFile("assets/models/zatoka.model.json"))
	local parts: { WorldPalette.Part } = {}
	local names: { string } = {}
	local function collect(node: any, group: string)
		for _, child in node.children or {} do
			local props = child.properties or {}
			if props.Color and child.className == "Part" then
				local c = props.Color
				table.insert(parts, { group = group, material = props.Material or "Plastic", color = { r = c[1], g = c[2], b = c[3] } })
				table.insert(names, `{group}/{child.name}`)
			end
			collect(child, group)
		end
	end
	for _, top in model.children do
		if table.find(WorldPalette.GROUPS, top.name) then
			collect(top, top.name)
		end
	end
	local plan = WorldPalette.plan(parts)

	-- Kolik dílů každého druhu se přebarví, a že cizí díly zůstanou.
	local counts: { [string]: number } = {}
	for i in plan do
		local kind = WorldPalette.kind(parts[i]) :: string
		local key = `{parts[i].group}/{kind}`
		counts[key] = (counts[key] or 0) + 1
	end
	expect("svět: přebarvené díly podle skupiny a druhu", counts, {
		["More/water"] = 4,
		["Ostrov/sand"] = 6,
		["Obzor/sand"] = 3,
		["Obzor/foliage"] = 3,
		["Paluba/wood"] = 34,
		["Strom/trunk"] = 12,
		["Koruna/foliage"] = 21,
		["Drobnosti/foliage"] = 24,
	})
	local kept = {}
	for i, name in names do
		if plan[i] == nil and (string.find(name, "^More/") or string.find(name, "^Drobnosti/Dil3[5-9]") or string.find(name, "^Drobnosti/Dil4[0-3]")) then
			table.insert(kept, name)
		end
	end
	table.sort(kept)
	expect("svět: pěna a červené dřevo beze změny", kept, {
		"Drobnosti/Dil35", "Drobnosti/Dil36", "Drobnosti/Dil37", "Drobnosti/Dil38", "Drobnosti/Dil39",
		"Drobnosti/Dil40", "Drobnosti/Dil41", "Drobnosti/Dil42", "Drobnosti/Dil43",
		"More/Dil5", "More/Dil6", "More/Dil7",
	})

	-- Nejsvětlejší díl druhu dostane barvu z palety, ostatní tmavší ve stejném pořadí jasu.
	local wrong, tooVivid, order = {}, {}, {}
	local brightest: { [string]: number } = {}
	for i in plan do
		local _, _, v = WorldPalette.hsv(parts[i].color)
		local key = `{parts[i].group}/{WorldPalette.kind(parts[i])}`
		brightest[key] = math.max(brightest[key] or 0, v)
	end
	for i, color in plan do
		local kind = WorldPalette.kind(parts[i]) :: string
		local _, s, v = WorldPalette.hsv(color)
		local _, _, before = WorldPalette.hsv(parts[i].color)
		if before == brightest[`{parts[i].group}/{kind}`] and hex(color) ~= Config.WORLD_COLORS[kind] then
			table.insert(wrong, `{names[i]}: {hex(color)}`)
		end
		if s > max + 0.005 then
			table.insert(tooVivid, names[i])
		end
		for j, other in plan do
			if parts[j].group == parts[i].group and WorldPalette.kind(parts[j]) == kind then
				local _, _, beforeJ = WorldPalette.hsv(parts[j].color)
				local _, _, afterJ = WorldPalette.hsv(other)
				if before < beforeJ - 0.001 and v >= afterJ then
					table.insert(order, `{names[i]} a {names[j]}`)
				end
			end
		end
	end
	expect("svět: nejsvětlejší díl má barvu z palety", wrong, {})
	expect("svět: žádný díl nad stropem sytosti", tooVivid, {})
	expect("svět: pořadí jasu ve skupině zůstane", order, {})

	-- Zdroj: SeaTheme paletu nepoužívá a přebarvení jen mění Color, nic nepřidává.
	local env = fs.readFile("src/server/EnvironmentService.luau")
	local recolor = string.match(env, "%-%- Teplé barvy.-\n\n") or ""
	expect("svět: SeaTheme bez palety okolí", string.find(fs.readFile("src/shared/SeaTheme.luau"), "WORLD_", 1, true), nil)
	expect("svět: přebarvení jen mění Color", {
		recolor ~= "",
		string.find(recolor, "Instance.new", 1, true),
		string.find(recolor, "%.Color = ") ~= nil,
		select(2, string.gsub(recolor, "%.%a+ = ", "")),
	}, { true, nil, true, 1 })
	for _, word in { "PointLight", "SpotLight", "ParticleEmitter", "Texture", "Decal" } do
		expect(`svět: EnvironmentService bez {word}`, string.find(env, word, 1, true), nil)
	end
end
