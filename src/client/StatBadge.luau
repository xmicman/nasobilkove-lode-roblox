--!strict
-- Štítek v albu (zadání ikony-dny-vyhry): ikona z tvarů, velké číslo a krátký popisek pod ním.
-- Druh days: modrý s kalendářem se zaškrtnutím. Druh wins: zlatý s pohárem. Styl jako pilulka s mincemi.
local UiTheme = require(script.Parent.UiTheme)

local C = UiTheme.COLORS
local WHITE = C.text
local OUTLINE = C.outline
local CHECK = C.check
local CALENDAR_TOP = C.calendarTop
local NUMBER_MIN, NUMBER_MAX = 16, 40 -- velké číslo
local CAPTION_MIN, CAPTION_MAX = 11, 18 -- popisek pod ním

local StatBadge = {}
StatBadge.__index = StatBadge

type Fields = { frame: Frame, number: TextLabel, caption: TextLabel }
export type StatBadge = typeof(setmetatable({} :: Fields, StatBadge))

local function corner(parent: Instance, r: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = r
	c.Parent = parent
end

local function stroke(parent: Instance, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = OUTLINE
	s.Thickness = thickness
	s.Parent = parent
end

local function part(parent: Instance, name: string, color: Color3, x: number, y: number, w: number, h: number): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.Parent = parent
	return f
end

-- Kalendář: bílý list s červeným pruhem nahoře, dva kroužky a zelená fajfka.
local function calendar(box: Frame)
	local sheet = part(box, "List", WHITE, 0.08, 0.14, 0.84, 0.8)
	corner(sheet, UDim.new(0.15, 0))
	stroke(sheet, 2)
	local top = part(sheet, "Pruh", CALENDAR_TOP, 0, 0, 1, 0.3)
	corner(top, UDim.new(0.3, 0))
	for i, x in { 0.24, 0.66 } do
		local ring = part(box, "Krouzek" .. i, WHITE, x, 0.04, 0.1, 0.2)
		corner(ring, UDim.new(0.5, 0))
		stroke(ring, 1.5)
	end
	-- Fajfka: krátké a dlouhé rameno, otočené obdélníky.
	local short = part(sheet, "FajfkaKratka", CHECK, 0.2, 0.56, 0.3, 0.14)
	short.Rotation = 45
	corner(short, UDim.new(0.5, 0))
	local long = part(sheet, "FajfkaDlouha", CHECK, 0.34, 0.5, 0.5, 0.14)
	long.Rotation = -50
	corner(long, UDim.new(0.5, 0))
end

-- Pohár: miska se zaobleným dnem, dvě ucha, nožka a podstavec.
local function trophy(box: Frame)
	local gold, edge = C.coin, C.coinEdge
	for i, x in { 0.06, 0.66 } do
		local ear = part(box, "Ucho" .. i, gold, x, 0.14, 0.28, 0.3)
		ear.BackgroundTransparency = 1
		corner(ear, UDim.new(0.5, 0))
		local s = Instance.new("UIStroke")
		s.Color = OUTLINE
		s.Thickness = 3
		s.Parent = ear
	end
	local cup = part(box, "Miska", gold, 0.2, 0.06, 0.6, 0.5)
	corner(cup, UDim.new(0.45, 0))
	stroke(cup, 2)
	local rim = part(cup, "Lem", edge, 0, 0, 1, 0.22)
	corner(rim, UDim.new(0.4, 0))
	local stem = part(box, "Nozka", edge, 0.44, 0.55, 0.12, 0.2)
	stroke(stem, 1.5)
	local base = part(box, "Podstavec", gold, 0.26, 0.74, 0.48, 0.18)
	corner(base, UDim.new(0.3, 0))
	stroke(base, 2)
end

local ICONS = { days = calendar, wins = trophy }
local KINDS = { days = "helper", wins = "coin" }

-- Štítek s LayoutOrder order v rodiči (řádek s UIListLayout na šířku).
function StatBadge.new(parent: Instance, kind: string, order: number): StatBadge
	local frame = Instance.new("Frame")
	frame.Name = if kind == "wins" then "Vyhry" else "Dny"
	frame.LayoutOrder = order
	frame.Size = UDim2.new(0.5, -3, 1, 0)
	frame.Parent = parent
	UiTheme.fill(frame, KINDS[kind] or "helper")
	corner(frame, UDim.new(0, 10))

	-- Ikona vlevo: čtverec přes 70 % výšky štítku.
	local icon = Instance.new("Frame")
	icon.Name = "Ikona"
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 6, 0.5, 0)
	icon.Size = UDim2.fromScale(0.7, 0.7)
	icon.Parent = frame
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.DominantAxis = Enum.DominantAxis.Height
	ratio.Parent = icon
	;(ICONS[kind] or calendar)(icon)

	-- Vpravo od ikony: velké číslo a pod ním popisek. Písmo pevně podle výšky štítku (jako pilulka
	-- s mincemi), TextScaled by krátké číslo zmenšil. Přepočte se při změně velikosti štítku.
	local number = UiTheme.label(frame, "Cislo", NUMBER_MAX)
	number.TextScaled = false
	number.TextWrapped = false
	number.TextXAlignment = Enum.TextXAlignment.Left
	number.TextYAlignment = Enum.TextYAlignment.Bottom
	local caption = UiTheme.label(frame, "Popisek", CAPTION_MAX, true)
	caption.TextScaled = false
	caption.TextWrapped = false
	caption.TextXAlignment = Enum.TextXAlignment.Left
	caption.TextYAlignment = Enum.TextYAlignment.Top
	local function place()
		local h = frame.AbsoluteSize.Y
		local left = math.floor(h * 0.7) + 14
		number.TextSize = math.clamp(math.floor(h * 0.5), NUMBER_MIN, NUMBER_MAX)
		caption.TextSize = math.clamp(math.floor(h * 0.22), CAPTION_MIN, CAPTION_MAX)
		number.Position = UDim2.new(0, left, 0, 0)
		number.Size = UDim2.new(1, -left - 6, 0.62, 0)
		caption.Position = UDim2.new(0, left, 0.62, 0)
		caption.Size = UDim2.new(1, -left - 6, 0.38, 0)
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()

	return setmetatable({ frame = frame, number = number, caption = caption } :: Fields, StatBadge)
end

-- Číslo už naformátované (Texts.formatNumber) a popisek (Texts.STAT_DAYS, Texts.STAT_WINS).
function StatBadge.set(self: StatBadge, number: string, caption: string)
	self.number.Text = number
	self.caption.Text = caption
end

return StatBadge
