--!strict
-- Teplé barvy zátoky (vzhled-sveta). Bez Roblox API, testuje se v Lune.
-- Server dá seznam dílů (skupina modelu, materiál, barva) a dostane nové barvy. Každý díl dostane
-- odstín a sytost z Config.WORLD_COLORS, jas zůstane v poměru k nejsvětlejšímu dílu stejného druhu
-- ve skupině, takže prkna ani listí nejsou jednolité. Díly, které do palety nepatří (pěna, kameny,
-- lampiony), zůstanou beze změny.
local Config = require("./Config")

export type RGB = { r: number, g: number, b: number } -- 0 až 1
export type Part = { group: string, material: string, color: RGB }

local WorldPalette = {}

-- Skupiny modelu zátoky, které se přebarvují. Ostatní (lampiony, maják, mraky) mají vlastní barvy.
WorldPalette.GROUPS = { "More", "Ostrov", "Obzor", "Paluba", "Strom", "Koruna", "Drobnosti" }

local MIN_SATURATION = 0.3 -- pod tím je díl šedý nebo bílý (pěna, kámen), nepřebarví se

function WorldPalette.hsv(c: RGB): (number, number, number)
	local max, min = math.max(c.r, c.g, c.b), math.min(c.r, c.g, c.b)
	local d = max - min
	local h = 0
	if d > 0 then
		if max == c.r then
			h = ((c.g - c.b) / d) % 6
		elseif max == c.g then
			h = (c.b - c.r) / d + 2
		else
			h = (c.r - c.g) / d + 4
		end
	end
	return h * 60, if max > 0 then d / max else 0, max
end

local function fromHsv(h: number, s: number, v: number): RGB
	local c = v * s
	local x = c * (1 - math.abs((h / 60) % 2 - 1))
	local m = v - c
	local r, g, b
	if h < 60 then
		r, g, b = c, x, 0
	elseif h < 120 then
		r, g, b = x, c, 0
	elseif h < 180 then
		r, g, b = 0, c, x
	elseif h < 240 then
		r, g, b = 0, x, c
	elseif h < 300 then
		r, g, b = x, 0, c
	else
		r, g, b = c, 0, x
	end
	return { r = r + m, g = g + m, b = b + m }
end

function WorldPalette.fromHex(hex: string): RGB
	return {
		r = tonumber(string.sub(hex, 1, 2), 16) :: number / 255,
		g = tonumber(string.sub(hex, 3, 4), 16) :: number / 255,
		b = tonumber(string.sub(hex, 5, 6), 16) :: number / 255,
	}
end

-- Druh dílu podle skupiny, materiálu a barvy: klíč do Config.WORLD_COLORS, nebo nil (nemění se).
function WorldPalette.kind(part: Part): string?
	local h, s = WorldPalette.hsv(part.color)
	if s < MIN_SATURATION and part.material ~= "Sand" and part.material ~= "Wood" then
		return nil
	end
	local group = part.group
	if group == "More" then
		return if h >= 160 and h <= 220 then "water" else nil
	elseif group == "Ostrov" then
		return "sand"
	elseif group == "Paluba" then
		return "wood"
	elseif group == "Strom" then
		return "trunk"
	elseif group == "Koruna" then
		return "foliage"
	elseif group == "Obzor" or group == "Drobnosti" then
		if part.material == "Sand" then
			return "sand"
		elseif s >= MIN_SATURATION and h >= 80 and h <= 160 then
			return "foliage"
		end
	end
	return nil
end

-- Nové barvy dílů ve stejném pořadí. nil = díl se nemění.
function WorldPalette.plan(parts: { Part }): { [number]: RGB }
	local brightest: { [string]: number } = {}
	local kinds: { [number]: string } = {}
	for i, part in parts do
		local kind = WorldPalette.kind(part)
		if kind then
			kinds[i] = kind
			local key = part.group .. "/" .. kind
			local _, _, v = WorldPalette.hsv(part.color)
			brightest[key] = math.max(brightest[key] or 0, v)
		end
	end
	local out: { [number]: RGB } = {}
	for i, kind in kinds do
		local part = parts[i]
		local _, _, v = WorldPalette.hsv(part.color)
		local top = brightest[part.group .. "/" .. kind]
		local h, s, tv = WorldPalette.hsv(WorldPalette.fromHex(Config.WORLD_COLORS[kind]))
		out[i] = fromHsv(h, s, tv * (if top > 0 then v / top else 1))
	end
	return out
end

return WorldPalette
