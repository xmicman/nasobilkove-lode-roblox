--!strict
-- Odznak objevu nakreslený z prvků rozhraní: kulatá medaile a značka z obdélníků.
-- Bez obrázků, aby vypadal stejně v aplikaci, na telefonu i na webu. Data jsou ve FindBadges.
-- Vše je poměrové, takže stejný odznak jde do alba i do nápisu na konci partie.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FindBadges = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FindBadges"))
local UiTheme = require(script.Parent.UiTheme)

local INK = Color3.fromHex("0b2f3f")
local WHITE = Color3.new(1, 1, 1)
local LINE = 0.07 -- tloušťka čáry jako díl medaile

local BadgeView = {}

local function rgb(color: { number }): Color3
	return Color3.fromRGB(color[1], color[2], color[3])
end

local function round(item: GuiObject)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = item
end

-- Obdélník značky se středem v (x, y), rozměry jako díl medaile.
local function piece(parent: Instance, x: number, y: number, w: number, h: number, rotation: number?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.Rotation = rotation or 0
	f.BackgroundColor3 = INK
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

local function dot(parent: Instance, x: number, y: number, size: number)
	round(piece(parent, x, y, size, size))
end

local function ring(parent: Instance, x: number, y: number, size: number)
	local f = piece(parent, x, y, size, size)
	f.BackgroundTransparency = 1
	round(f)
	local stroke = Instance.new("UIStroke")
	stroke.Color = INK
	stroke.Thickness = 3
	stroke.Parent = f
	-- Střed zásahu.
	dot(parent, x, y, size * 0.35)
end

-- Úhlopříčka z levého horního rohu do pravého dolního, jako zrcadlo v mřížce.
local function diagonal(parent: Instance)
	piece(parent, 0.5, 0.5, 0.72, LINE, 45)
end

local MARKS: { [string]: (Frame) -> () } = {
	mirror = function(m: Frame)
		diagonal(m)
		piece(m, 0.34, 0.66, 0.2, 0.2)
		piece(m, 0.66, 0.34, 0.2, 0.2)
	end,
	square = function(m: Frame)
		diagonal(m)
		piece(m, 0.5, 0.5, 0.3, 0.3)
	end,
	three = function(m: Frame)
		dot(m, 0.27, 0.5, 0.17)
		dot(m, 0.5, 0.5, 0.17)
		dot(m, 0.73, 0.5, 0.17)
	end,
	stripe = function(m: Frame)
		piece(m, 0.5, 0.5, 0.16, 0.6)
	end,
	neighbour = function(m: Frame)
		piece(m, 0.36, 0.5, 0.26, 0.26)
		piece(m, 0.64, 0.5, 0.26, 0.26)
	end,
	double = function(m: Frame)
		ring(m, 0.32, 0.5, 0.3)
		ring(m, 0.68, 0.5, 0.3)
	end,
	unknown = function(m: Frame)
		local q = Instance.new("TextLabel")
		q.AnchorPoint = Vector2.new(0.5, 0.5)
		q.Position = UDim2.fromScale(0.5, 0.52)
		q.Size = UDim2.fromScale(0.7, 0.7)
		q.BackgroundTransparency = 1
		q.Font = Enum.Font.GothamBold
		q.Text = "?"
		q.TextColor3 = WHITE
		q.TextScaled = true
		q.Parent = m
	end,
}

-- Nakreslí odznak přes celý parent (čtvercový díky UIAspectRatioConstraint). Vrátí medaili.
function BadgeView.draw(parent: Instance, badge: FindBadges.Badge): Frame
	local medal = Instance.new("Frame")
	medal.Name = "Odznak"
	medal.AnchorPoint = Vector2.new(0.5, 0.5)
	medal.Position = UDim2.fromScale(0.5, 0.5)
	medal.Size = UDim2.fromScale(1, 1)
	medal.BackgroundColor3 = rgb(badge.color)
	medal.BorderSizePixel = 0
	medal:SetAttribute("Mark", badge.mark)
	round(medal)
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.Parent = medal
	-- Rámeček jako u tlačítek: tmavý obrys a světlá vnitřní linka.
	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.outline
	stroke.Thickness = 2
	stroke.Parent = medal
	local inner = Instance.new("Frame")
	inner.Name = "Linka"
	inner.BackgroundTransparency = 1
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.Size = UDim2.new(1, -4, 1, -4)
	inner.Parent = medal
	round(inner)
	local innerStroke = Instance.new("UIStroke")
	innerStroke.Color = rgb(badge.color):Lerp(WHITE, 0.55)
	innerStroke.Thickness = 1.5
	innerStroke.Parent = inner
	local draw = MARKS[badge.mark] or MARKS.unknown
	draw(medal)
	medal.Parent = parent
	return medal
end

-- Překreslí odznak v parent (smaže předchozí).
function BadgeView.set(parent: Instance, badge: FindBadges.Badge): Frame
	local old = parent:FindFirstChild("Odznak")
	if old then
		old:Destroy()
	end
	return BadgeView.draw(parent, badge)
end

return BadgeView
