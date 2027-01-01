--!strict
-- Jeden styl tabulí v zátoce (tabule-v-zatoce): tabule obtížnosti, žebříček a cedulky u stolů.
-- Bez Roblox API, testuje se v Lune. Server (SignBoard) podle pieces staví díly, klient dosadí texty.
--
-- Souřadnice dílu jsou místní: x doprava, y nahoru od země (0 = paluba), z dopředu je záporné,
-- jako Front u Part (přední strana tabule míří na místní -Z). Barvy jsou hex bez mřížky.

local SignStyle = {}

local Config = require("./Config")

-- Barvy a rozměry jsou v Config.SIGNS, tady jen skládání dílů.
SignStyle.COLORS = Config.SIGNS.colors :: { [string]: string }
SignStyle.LEVEL_BARS = Config.SIGNS.levelBars :: { string }

export type Kind = "level" | "board" | "small"

export type KindSpec = {
	width: number, -- plocha
	height: number,
	lift: number, -- spodní hrana plochy nad zemí
	frame: number, -- tloušťka rámu
	bar: number, -- průměr horní lišty
	corner: number, -- hrana žluté kostky v rohu
	medal: number?, -- průměr medailonu, nil = bez medailonu
	legs: { number }, -- místní x noh (každá noha má patku)
	foot: number, -- hrana patky
	twoSided: boolean, -- text z obou stran (cedulka u stolu)
}

local small = Config.SIGNS.small
SignStyle.KINDS = {
	level = Config.SIGNS.level,
	board = Config.SIGNS.board,
	-- Cedulka: střed plochy ve výšce Config.LOBBY.signY nad krajem chodníku mezi stoly.
	small = {
		width = small.width,
		height = small.height,
		lift = Config.LOBBY.signY - small.height / 2,
		frame = small.frame,
		bar = small.bar,
		corner = small.corner,
		medal = nil,
		legs = small.legs,
		foot = small.foot,
		twoSided = true,
	},
} :: { [string]: KindSpec }

SignStyle.PIXELS = Config.SIGNS.pixels :: number
SignStyle.TITLE_SIZE = Config.SIGNS.titleSize :: number
SignStyle.SUBTITLE_SIZE = Config.SIGNS.subtitleSize :: number
SignStyle.MAX_DISTANCE = Config.SIGNS.maxDistance :: number

export type Piece = {
	name: string,
	size: { number }, -- x, y, z
	at: { number }, -- střed
	color: string, -- klíč do COLORS, "bar" = barva lišty podle stavu
	material: "Wood" | "SmoothPlastic",
	shape: "Block" | "Cylinder",
	facing: boolean?, -- válec osou dopředu (medailon), jinak osou doprava
	collide: boolean,
	roll: number?, -- natočení kolem místní osy Z ve stupních (hrot šipky)
}

-- Díly tabule daného druhu. Plocha „Plocha“ nese SurfaceGui s texty, „Medailon“ ikonu.
function SignStyle.pieces(kind: Kind): { Piece }
	local k = SignStyle.KINDS[kind]
	local w, h, l, f = k.width, k.height, k.lift, k.frame
	local top = l + h
	local out: { Piece } = {}
	local function add(name: string, size: { number }, at: { number }, color: string, material: any, shape: any?, facing: boolean?, collide: boolean?)
		table.insert(out, {
			name = name,
			size = size,
			at = at,
			color = color,
			material = material,
			shape = shape or "Block",
			facing = facing,
			collide = collide == true,
		})
	end
	add("Plocha", { w, h, 0.3 }, { 0, l + h / 2, 0 }, "face", "SmoothPlastic")
	-- Rám: boky a spodek, nahoře zaoblená lišta (válec přes celou šířku).
	for _, side in { -1, 1 } do
		add("Ram", { f, h + f, 0.5 }, { side * (w + f) / 2, l + (h - f) / 2, 0 }, "frame", "Wood")
	end
	add("Ram", { w + 2 * f, f, 0.5 }, { 0, l - f / 2, 0 }, "frame", "Wood")
	add("Lista", { w + 2 * f + 0.4, k.bar, k.bar }, { 0, top + k.bar / 2 - 0.1, 0 }, "bar", "SmoothPlastic", "Cylinder")
	-- Žluté rohy: dole v rozích rámu, nahoře na koncích lišty.
	for _, side in { -1, 1 } do
		add("Roh", { k.corner, k.corner, k.corner }, { side * (w / 2 + f / 2), l - f / 2, 0 }, "corner", "SmoothPlastic")
		add("Roh", { k.corner, k.corner, k.corner }, { side * (w / 2 + f + 0.2), top + k.bar / 2 - 0.1, 0 }, "corner", "SmoothPlastic")
	end
	-- Nohy za plochou a modré patky na zemi.
	for _, x in k.legs do
		local legTop = l - f
		add("Noha", { 0.5, legTop, 0.5 }, { x, legTop / 2, 0.35 }, "frame", "Wood")
		add("Patka", { k.foot, 0.4, k.foot }, { x, 0.2, 0.35 }, "foot", "SmoothPlastic", nil, nil, true)
	end
	-- Medailon: žlutý kotouč s tmavým okrajem, sedí na liště a nepřekrývá plochu.
	local medal = k.medal
	if medal then
		local y = top + k.bar + medal / 2 - 0.3
		add("MedailonOkraj", { 0.3, medal + 0.35, medal + 0.35 }, { 0, y, 0.05 }, "outline", "SmoothPlastic", "Cylinder", true)
		add("Medailon", { 0.3, medal, medal }, { 0, y, -0.2 }, "medal", "SmoothPlastic", "Cylinder", true)
	end
	return out
end

-- Šipka rozcestníku se spodní hranou lift: míří podél místní +X, začíná gap za osou sloupu.
-- Přední strana míří na místní -Z jako u tabulí. Barva "bar" = barva obtížnosti.
function SignStyle.arrowPieces(lift: number): { Piece }
	local a = Config.SIGNS.arrow
	local L, h, f, x0 = a.length, a.height, a.frame, a.gap
	local mid = x0 + L / 2
	local out: { Piece } = {}
	local function add(name: string, size: { number }, at: { number }, color: string, material: any, shape: any?, roll: number?)
		table.insert(out, {
			name = name,
			size = size,
			at = at,
			color = color,
			material = material,
			shape = shape or "Block",
			collide = false,
			roll = roll,
		})
	end
	add("Plocha", { L, h, 0.3 }, { mid, lift + h / 2, 0 }, "face", "SmoothPlastic")
	add("Ram", { L, f, 0.5 }, { mid, lift - f / 2, 0 }, "frame", "Wood")
	add("Ram", { f, h + f, 0.5 }, { x0 + f / 2, lift + (h - f) / 2, 0 }, "frame", "Wood")
	add("Lista", { L, a.bar, a.bar }, { mid, lift + h + a.bar / 2 - 0.1, 0 }, "bar", "SmoothPlastic", "Cylinder")
	-- Hrot: čtverec natočený o 45°, tenčí než plocha, takže zadní polovina se schová v ploše
	-- a za koncem plochy vyčnívá jen trojúhelník. Nápis nezakrývá.
	local diagonal = h + 2 * f + 0.4
	local side = diagonal / math.sqrt(2)
	add("Hrot", { side, side, 0.2 }, { x0 + L, lift + h / 2, 0 }, "bar", "SmoothPlastic", nil, 45)
	return out
end

-- Sloup rozcestníku s patkou a žlutou kostkou na vrcholu (osa sloupu v počátku).
function SignStyle.postPieces(): { Piece }
	local a = Config.SIGNS.arrow
	return {
		{ name = "Sloup", size = { a.post, a.top, a.post }, at = { 0, a.top / 2, 0 }, color = "frame", material = "Wood", shape = "Block", collide = true },
		{ name = "Patka", size = { a.foot, 0.4, a.foot }, at = { 0, 0.2, 0 }, color = "foot", material = "SmoothPlastic", shape = "Block", collide = true },
		{ name = "Cepice", size = { a.cap, a.cap, a.cap }, at = { 0, a.top + a.cap / 2, 0 }, color = "corner", material = "SmoothPlastic", shape = "Block", collide = false },
	}
end

-- Nejvyšší bod tabule nad zemí.
function SignStyle.height(kind: Kind): number
	local top = 0
	for _, p in SignStyle.pieces(kind) do
		top = math.max(top, p.at[2] + p.size[2] / 2)
	end
	return top
end

-- Kolik SurfaceGui tabule má: plocha (u cedulky z obou stran) a medailon.
function SignStyle.guiCount(kind: Kind): number
	local k = SignStyle.KINDS[kind]
	return (if k.twoSided then 2 else 1) + (if k.medal then 1 else 0)
end

return table.freeze(SignStyle)
