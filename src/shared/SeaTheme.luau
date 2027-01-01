--!strict
-- Barvy moře pro 3D stůl i plochou mřížku na telefonu. Barva políčka znamená jen jeho stav.
-- Lehký a střední stůl mají živé moře, těžký stůl radar. Bez Roblox API, testuje se v Lune.
-- Barvy jsou hex bez mřížky ("07405c"), klient je převede přes Color3.fromHex.

export type Theme = {
	id: string, -- "more", "radar", nebo barva moře za mince ("bonbony", "koral", "perlet")
	water: string, -- střed hladiny
	waterEdge: string, -- okraj hladiny
	line: string, -- linky mřížky
	lineTransparency: number,
	edge: string, -- pruh s čísly na okraji
	edgeText: string,
	text: string, -- čísla na hladině
	textStroke: string,
	miss: string, -- voda: tmavé políčko se dvěma kruhy
	missRing: string,
	hit: string, -- zásah
	sunk: string, -- potopená loď
	goal: string, -- zamířené políčko
	goalText: string,
	run: string, -- mezisoučty
	runText: string,
	blockText: string, -- křížek, kam loď nesmí
	blockStroke: string, -- obrys křížku
	shipOutline: string?, -- svítivý obrys lodí, jen radar
	-- Lehký stůl: zesvětlení vody podle dosahu čísla a obrys políček, kde může loď pokračovat.
	glow: string,
	glowTransparency: { number }, -- průhlednost zesvětlení pro stupeň 1, 2 a 3 (0 = bez zesvětlení)
	glowText: string, -- číslo na zesvětlení, když je čitelnější než text (SeaTheme.label)
	glowStroke: string,
	follow: string,
}

local MORE: Theme = table.freeze({
	id = "more",
	water = "1fc3d2",
	waterEdge = "0a7fa6",
	line = "ffffff",
	lineTransparency = 0.5,
	edge = "06384f",
	edgeText = "ffffff",
	text = "ffffff",
	textStroke = "06384f",
	miss = "07405c",
	missRing = "ffffff",
	hit = "e02a2a",
	sunk = "6d1024",
	goal = "ffd23f",
	goalText = "0b2f3f",
	run = "fff6e6",
	runText = "0b2f3f",
	blockText = "b3261e",
	blockStroke = "ffffff",
	shipOutline = nil,
	glow = "ffffff",
	glowTransparency = table.freeze({ 0.82, 0.68, 0.52 }),
	glowText = "0b2f3f",
	glowStroke = "ffffff",
	follow = "ffffff",
})

-- Barvy moře za mince: živé moře s jinou vodou, linkami a okrajem. Zásah, potopená loď,
-- cíl a mezisoučty zůstávají jako u modrého moře, aby se stav všude četl stejně.
local function variant(id: string, colors: { [string]: string }): Theme
	local t = table.clone(MORE) :: any
	t.id = id
	for k, v in colors do
		t[k] = v
	end
	return table.freeze(t) :: Theme
end

local BONBONY = variant("bonbony", {
	water = "f29ad0",
	waterEdge = "c95a9e",
	edge = "5c1a4f",
	textStroke = "5c1a4f",
	miss = "4a1446",
})

local KORAL = variant("koral", {
	water = "5fd6b8",
	waterEdge = "2a9d86",
	edge = "a63a26",
	textStroke = "0b4a40",
	miss = "0b4a40",
})

-- Perleť je světlá: tmavá čísla s bílým obrysem.
local PERLET = variant("perlet", {
	water = "b9c6d8",
	waterEdge = "8796b0",
	edge = "38425c",
	text = "1e2a40",
	textStroke = "ffffff",
	miss = "3a4660",
})

local RADAR: Theme = table.freeze({
	id = "radar",
	water = "06303c",
	waterEdge = "04222c",
	line = "46f0e6",
	lineTransparency = 0.45,
	edge = "02141b",
	edgeText = "6ff7ec",
	text = "b8fff8",
	textStroke = "02141b",
	miss = "0a2f3b",
	missRing = "46f0e6",
	hit = "e02a2a",
	sunk = "6d1024",
	goal = "ffd23f",
	goalText = "0b2f3f",
	run = "fff6e6",
	runText = "0b2f3f",
	blockText = "ff8a7a",
	blockStroke = "06303c",
	shipOutline = "d64bff",
	glow = "46f0e6",
	glowTransparency = table.freeze({ 0.82, 0.68, 0.52 }),
	glowText = "02141b",
	glowStroke = "b8fff8",
	follow = "ffffff",
})

local SeaTheme = {
	more = MORE,
	radar = RADAR,
	-- Podoby živého moře podle barvy za mince (id z Config.SEA_COLORS).
	colors = table.freeze({ modre = MORE, bonbony = BONBONY, koral = KORAL, perlet = PERLET }),
	-- Klíče s barvou, které musí mít obě podoby (shipOutline je nepovinný).
	COLOR_KEYS = table.freeze({
		"water",
		"waterEdge",
		"line",
		"edge",
		"edgeText",
		"text",
		"textStroke",
		"miss",
		"missRing",
		"hit",
		"sunk",
		"goal",
		"goalText",
		"run",
		"runText",
		"blockText",
		"blockStroke",
		"glow",
		"glowText",
		"glowStroke",
		"follow",
	}),
}

-- Podoba moře podle obtížnosti stolu: 3 radar, jinak živé moře v barvě, kterou si hráč
-- zvolil (color z Config.SEA_COLORS). Neznámá barva dá modré moře.
function SeaTheme.forLevel(level: any, color: any): Theme
	if level == 3 then
		return RADAR
	end
	return if type(color) == "string" and SeaTheme.colors[color] then SeaTheme.colors[color] else MORE
end

-- Relativní jas barvy podle WCAG 2.
local function luminance(hex: string): number
	local function channel(i: number): number
		local c = (tonumber(string.sub(hex, i, i + 1), 16) :: number) / 255
		return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * channel(1) + 0.7152 * channel(3) + 0.0722 * channel(5)
end

-- Kontrast dvou barev podle WCAG 2 (1 až 21).
function SeaTheme.contrast(a: string, b: string): number
	local la, lb = luminance(a), luminance(b)
	local hi, lo = math.max(la, lb), math.min(la, lb)
	return (hi + 0.05) / (lo + 0.05)
end

-- Barva a přes ni barva b s podílem share (0 = jen a, 1 = jen b).
function SeaTheme.blend(a: string, b: string, share: number): string
	local out = ""
	for i = 1, 5, 2 do
		local x = tonumber(string.sub(a, i, i + 1), 16) :: number
		local y = tonumber(string.sub(b, i, i + 1), 16) :: number
		out ..= string.format("%02x", math.round(x + (y - x) * share))
	end
	return out
end

-- Barva políčka vody se zesvětlením stupně level (0 = bez zesvětlení).
function SeaTheme.glowColor(theme: Theme, level: number): string
	local t = theme.glowTransparency[level]
	return if t then SeaTheme.blend(theme.water, theme.glow, 1 - t) else theme.water
end

-- Číslo na vodě: písmo a obrys. Bez zesvětlení vždy text a textStroke, na zesvětlení
-- ta dvojice, jejíž písmo má proti políčku vyšší kontrast (bílé číslo na bílém zesvětlení splývá).
function SeaTheme.label(theme: Theme, level: number): (string, string)
	if not theme.glowTransparency[level] then
		return theme.text, theme.textStroke
	end
	local bg = SeaTheme.glowColor(theme, level)
	if SeaTheme.contrast(theme.glowText, bg) > SeaTheme.contrast(theme.text, bg) then
		return theme.glowText, theme.glowStroke
	end
	return theme.text, theme.textStroke
end

-- Platná barva: přesně šest hexadecimálních znaků.
function SeaTheme.isColor(value: any): boolean
	return type(value) == "string" and string.match(value, "^%x%x%x%x%x%x$") ~= nil
end

return table.freeze(SeaTheme)
