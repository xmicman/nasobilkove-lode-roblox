--!strict
-- Obrázek na tlačítku Otočit: kruhová šipka a loď, kterou položí příští klepnutí, v její délce
-- a ve směru, v jakém bude ležet na obrazovce. Kreslený z prvků rozhraní, bez nahraných obrázků.
-- Vodorovná loď (stejný řádek) leží na ploché mřížce i na 3D stole od obou židlí naležato,
-- proto obrázek nepotřebuje znát pohled ani židli.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local ArrowHead = require(script.Parent.ArrowHead)
local Texts = require(script.Parent.Texts)
local UiTheme = require(script.Parent.UiTheme)

-- Barvy lodě jako na ploché mřížce (BoardFlat SHIP a PURPLE).
local HULL = Color3.fromHex("5b2a86")
local DECK = Color3.fromHex("b48cff")
local ARROW = UiTheme.COLORS.text -- bílá šipka na modrém tlačítku
local CAPTION_MIN_WIDTH = 150 -- název „Otočit“ jen na dost širokém tlačítku
local CAPTION_WIDTH = 0.36 -- díl šířky tlačítka pro název
local DISABLED = 0.6 -- průhlednost obrázku na neaktivním tlačítku
local ARROW_TIP = { 0.6, 0.19 } -- špička hrotu: kousek za horním koncem kruhu (kruh 0,62 uprostřed)
local ARROW_BAR = 0.2 -- délka čárky hrotu

type Fields = {
	root: Frame,
	arrow: Frame,
	ship: CanvasGroup, -- otáčí se celý; u Frame by Rotation dílky neotočila
	caption: TextLabel,
	pieces: { Frame },
	length: number,
	vertical: boolean,
	enabled: boolean,
	tween: Tween?,
}

local ShipIcon = {}
ShipIcon.__index = ShipIcon

export type ShipIcon = typeof(setmetatable({} :: Fields, ShipIcon))

local function square(parent: Instance, name: string, order: number): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 1)
	f.LayoutOrder = order
	f.Parent = parent
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.DominantAxis = Enum.DominantAxis.Height
	ratio.Parent = f
	return f
end

-- Kruhová šipka: kruh z obrysu s mezerou vpravo nahoře a hrot ze dvou čárek na konci mezery.
local function drawArrow(box: Frame)
	local ring = Instance.new("Frame")
	ring.Name = "Kruh"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.62, 0.62)
	ring.BackgroundTransparency = 1
	ring.Parent = box
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = ring
	local stroke = Instance.new("UIStroke")
	stroke.Color = ARROW
	stroke.Thickness = 3
	stroke.Parent = ring
	-- Mezera: přechod průhlednosti na obrysu, odříznutý roh vpravo nahoře.
	local gap = Instance.new("UIGradient")
	gap.Rotation = -45
	gap.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.72, 0),
		NumberSequenceKeypoint.new(0.73, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gap.Parent = stroke
	-- Hrot „>“ na horním konci kruhu, míří doprava (otáčení po směru hodinových ručiček).
	for i, spec in ArrowHead.bars(ARROW_TIP[1], ARROW_TIP[2], ARROW_BAR) do
		local bar = Instance.new("Frame")
		bar.Name = "Hrot" .. i
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(spec.x, spec.y)
		bar.Size = UDim2.fromScale(ARROW_BAR, 0.07)
		bar.Rotation = spec.rotation
		bar.BackgroundColor3 = ARROW
		bar.BorderSizePixel = 0
		bar.Parent = box
	end
end

function ShipIcon.new(button: GuiButton): ShipIcon
	local root = Instance.new("Frame")
	root.Name = "Obrazek"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = button
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = root

	local arrow = square(root, "Sipka", 1)
	drawArrow(arrow)
	-- UIListLayout ignoruje Rotation svých přímých dětí, proto se otáčí loď uvnitř vlastního místa.
	local spot = square(root, "LodMisto", 2)
	local ship = Instance.new("CanvasGroup")
	ship.Name = "Lod"
	ship.BackgroundTransparency = 1
	ship.AnchorPoint = Vector2.new(0.5, 0.5)
	ship.Position = UDim2.fromScale(0.5, 0.5)
	ship.Size = UDim2.fromScale(1, 1)
	ship.Parent = spot

	local caption = Instance.new("TextLabel")
	caption.Name = "Nazev"
	caption.LayoutOrder = 3
	caption.BackgroundTransparency = 1
	caption.Size = UDim2.new(CAPTION_WIDTH, 0, 0.7, 0)
	caption.FontFace = UiTheme.FONT
	caption.Text = Texts.ROTATE
	caption.TextColor3 = UiTheme.COLORS.text
	caption.TextScaled = true
	caption.TextXAlignment = Enum.TextXAlignment.Left
	caption.Visible = false
	caption.Parent = root
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 24
	limit.MinTextSize = 10
	limit.Parent = caption
	UiTheme.outline(caption)

	local self = setmetatable({
		root = root,
		arrow = arrow,
		ship = ship,
		caption = caption,
		pieces = {},
		length = 0,
		vertical = false,
		enabled = true,
		tween = nil,
	}, ShipIcon)
	button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self:_fit(button.AbsoluteSize.X)
	end)
	self:_fit(button.AbsoluteSize.X)
	return self
end

-- Po změně jazyka.
function ShipIcon.relabel(self: ShipIcon)
	self.caption.Text = Texts.ROTATE
end

function ShipIcon._fit(self: ShipIcon, width: number)
	self.caption.Visible = width >= CAPTION_MIN_WIDTH
end

-- Dílky lodě naležato uprostřed čtverce; svislou loď udělá otočení celého čtverce o 90°.
function ShipIcon._build(self: ShipIcon, length: number)
	for _, piece in self.pieces do
		piece:Destroy()
	end
	self.pieces = {}
	local size = 0.92 / math.max(length, 2)
	for i = 1, length do
		local piece = Instance.new("Frame")
		piece.Name = "Dil" .. i
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.Position = UDim2.fromScale(0.5 + (i - (length + 1) / 2) * size, 0.5)
		piece.Size = UDim2.fromScale(size * 0.9, size * 0.9)
		piece.BackgroundColor3 = HULL
		piece.BorderSizePixel = 0
		piece.Parent = self.ship
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.25, 0)
		round.Parent = piece
		local stroke = Instance.new("UIStroke")
		stroke.Color = DECK
		stroke.Thickness = 2
		stroke.Parent = piece
		table.insert(self.pieces, piece)
	end
	self:_paint()
end

function ShipIcon._paint(self: ShipIcon)
	local t = if self.enabled then 0 else DISABLED
	for _, piece in self.pieces do
		piece.BackgroundTransparency = t
		local stroke = piece:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Transparency = t
		end
	end
	for _, item in self.arrow:GetDescendants() do
		if item:IsA("Frame") and item.Name ~= "Kruh" then
			item.BackgroundTransparency = t
		elseif item:IsA("UIStroke") then
			item.Transparency = t
		end
	end
	self.caption.TextTransparency = t
end

-- length nil: všechny lodě leží, obrázek nechá poslední délku. animate: plynulé otočení.
function ShipIcon.set(self: ShipIcon, length: number?, vertical: boolean, animate: boolean)
	if length and length ~= self.length then
		self.length = length
		self:_build(length)
	end
	if vertical == self.vertical then
		return
	end
	self.vertical = vertical
	if self.tween then
		self.tween:Cancel()
		self.tween = nil
	end
	local goal = if vertical then 90 else 0
	if animate then
		local tween = TweenService:Create(
			self.ship,
			TweenInfo.new(Config.ROTATE_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Rotation = goal }
		)
		self.tween = tween
		tween:Play()
	else
		self.ship.Rotation = goal
	end
end

function ShipIcon.setEnabled(self: ShipIcon, on: boolean)
	if on ~= self.enabled then
		self.enabled = on
		self:_paint()
	end
end

return ShipIcon
