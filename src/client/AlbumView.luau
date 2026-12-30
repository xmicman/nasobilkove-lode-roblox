--!strict
-- Album mimo stůl: tlačítko Album s počtem mincí vlevo nahoře a okno s 42 kartami, objevy,
-- denním úkolem, splněnými dny a výhrami. Jen ukazuje souhrn ze serveru (Remotes.Progress),
-- nic nemění. U stolu se neukazuje (řídí Main.client přes setVisible).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local Texts = require(script.Parent.Texts)

local DEEP = Color3.fromHex("07445a")
local PANEL = Color3.fromHex("0b2f3f")
local SLAB = Color3.fromHex("fff6e6")
local INK = Color3.fromHex("0b2f3f")
local WHITE = Color3.new(1, 1, 1)
local LOCKED = Color3.fromHex("33505c")
local GOLD = Color3.fromHex("ffd23f")
local GOLD_DARK = Color3.fromHex("c9971c")
local LOCKED_TEXT = Color3.fromHex("8fa7b1")
local FONT_BIG = Enum.Font.FredokaOne
local FONT_TEXT = Enum.Font.GothamBold

-- Barva karty podle vzácnosti; vzácnost se ukáže jen u získané karty.
local RARITY_COLORS: { [string]: Color3 } = {
	bezna = Color3.fromHex("bfe6ff"),
	neobvykla = Color3.fromHex("7ed957"),
	epicka = Color3.fromHex("b48cff"),
	legendarni = Color3.fromHex("ffd23f"),
}
local RARITY_ORDER = { "bezna", "neobvykla", "epicka", "legendarni" }
local FIND_ORDER = { "zrcadlo", "ctverec", "trojice", "prouzek", "soused", "dvojity_zasah" }

local BUTTON_W, BUTTON_H = 120, 48
local CLOSE_SIZE = 48
local MAX_W, MAX_H = 820, 520
local COLUMNS = 7

type FindRow = { frame: Frame, name: TextLabel, text: TextLabel }

type Fields = {
	gui: ScreenGui,
	button: TextButton,
	coins: TextLabel,
	coinsPill: Frame,
	window: Frame,
	header: TextLabel,
	cardsBox: Frame,
	cards: { [number]: TextLabel },
	legend: Frame,
	side: Frame,
	findRows: { [string]: FindRow },
	daily: TextLabel,
	stats: TextLabel,
	summary: any,
	shown: boolean,
	connections: { RBXScriptConnection },
}

local AlbumView = {}
AlbumView.__index = AlbumView

export type AlbumView = typeof(setmetatable({} :: Fields, AlbumView))

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function sizeLimit(parent: Instance, max: number, min: number?)
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = min or 8
	c.Parent = parent
end

local function label(parent: Instance, name: string, font: Enum.Font, color: Color3, max: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextColor3 = color
	l.TextScaled = true
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	sizeLimit(l, max)
	return l
end

local function button(parent: Instance, name: string, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.Font = FONT_BIG
	b.TextScaled = true
	b.BackgroundColor3 = SLAB
	b.TextColor3 = INK
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 14)
	sizeLimit(b, 24)
	return b
end

function AlbumView.new(): AlbumView
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeAlbum"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 7
	gui.Enabled = false

	-- Tlačítko a mince pod horní lištou Robloxu.
	local albumButton = button(gui, "Album", Texts.ALBUM)
	albumButton.Size = UDim2.fromOffset(BUTTON_W, BUTTON_H)
	albumButton.Position = UDim2.fromOffset(12, 10)

	-- Mince: tmavá pilulka jako ostatní panely, zlatá mince a číslo.
	local pill = Instance.new("Frame")
	pill.Name = "Mince"
	pill.BackgroundColor3 = PANEL
	pill.BackgroundTransparency = 0.15
	pill.Position = UDim2.fromOffset(12 + BUTTON_W + 10, 10)
	pill.Size = UDim2.fromOffset(130, BUTTON_H)
	pill.Parent = gui
	corner(pill, BUTTON_H // 2)
	local coin = Instance.new("Frame")
	coin.Name = "Mince"
	coin.AnchorPoint = Vector2.new(0, 0.5)
	coin.Position = UDim2.new(0, 8, 0.5, 0)
	coin.Size = UDim2.fromOffset(32, 32)
	coin.BackgroundColor3 = GOLD
	coin.Parent = pill
	corner(coin, 16)
	local rim = Instance.new("UIStroke")
	rim.Color = GOLD_DARK
	rim.Thickness = 2
	rim.Parent = coin
	local inner = Instance.new("Frame")
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.Size = UDim2.fromScale(0.55, 0.55)
	inner.BackgroundTransparency = 1
	inner.Parent = coin
	corner(inner, 9)
	local innerRim = Instance.new("UIStroke")
	innerRim.Color = GOLD_DARK
	innerRim.Thickness = 2
	innerRim.Parent = inner
	local coins = label(pill, "Pocet", FONT_BIG, GOLD, 26)
	coins.TextScaled = false
	coins.TextSize = 26
	coins.TextWrapped = false
	coins.Position = UDim2.fromOffset(48, 0)
	coins.Size = UDim2.new(1, -56, 1, 0)

	-- Okno alba přes střed obrazovky.
	local window = Instance.new("Frame")
	window.Name = "Okno"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.BackgroundColor3 = PANEL
	window.BackgroundTransparency = 0.05
	window.Visible = false
	window.Parent = gui
	corner(window, 18)

	local header = label(window, "Nadpis", FONT_BIG, WHITE, 28)
	local close = button(window, "Zavrit", Texts.CLOSE)

	local cardsBox = Instance.new("Frame")
	cardsBox.Name = "Karty"
	cardsBox.BackgroundTransparency = 1
	cardsBox.Parent = window
	local cards: { [number]: TextLabel } = {}
	for i, n in MathUtils.tableNumbers() do
		local c = Instance.new("TextLabel")
		c.Name = `Karta{n}`
		c.Text = tostring(n)
		c.Font = FONT_BIG
		c.TextScaled = true
		c.BackgroundColor3 = LOCKED
		c.TextColor3 = LOCKED_TEXT
		c.LayoutOrder = i
		c.Parent = cardsBox
		corner(c, 8)
		sizeLimit(c, 26)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0.15, 0), UDim.new(0.15, 0)
		pad.Parent = c
		cards[n] = c
	end

	-- Vysvětlivka barev vzácnosti pod kartami.
	local legend = Instance.new("Frame")
	legend.Name = "Vzacnost"
	legend.BackgroundTransparency = 1
	legend.Parent = window
	local legendList = Instance.new("UIListLayout")
	legendList.FillDirection = Enum.FillDirection.Horizontal
	legendList.Padding = UDim.new(0, 6)
	legendList.Parent = legend
	for i, rarity in RARITY_ORDER do
		local tag = Instance.new("TextLabel")
		tag.Name = rarity
		tag.LayoutOrder = i
		tag.Size = UDim2.fromScale(0.24, 1)
		tag.BackgroundColor3 = RARITY_COLORS[rarity]
		tag.Font = FONT_TEXT
		tag.TextColor3 = INK
		tag.TextScaled = true
		tag.Text = Texts.RARITY[rarity]
		tag.Parent = legend
		corner(tag, 6)
		sizeLimit(tag, 16)
	end

	-- Objevy, denní úkol, dny a výhry.
	local side = Instance.new("Frame")
	side.Name = "Objevy"
	side.BackgroundTransparency = 1
	side.Parent = window
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = side
	local findRows: { [string]: FindRow } = {}
	for i, find in FIND_ORDER do
		local row = Instance.new("Frame")
		row.Name = find
		row.LayoutOrder = i
		row.BackgroundColor3 = DEEP
		row.Size = UDim2.new(1, 0, 0.1, 0)
		row.Parent = side
		corner(row, 8)
		local name = label(row, "Nazev", FONT_BIG, WHITE, 18)
		name.Position = UDim2.fromScale(0.03, 0.05)
		name.Size = UDim2.fromScale(0.94, 0.45)
		local text = label(row, "Popis", FONT_TEXT, LOCKED_TEXT, 14)
		text.Position = UDim2.fromScale(0.03, 0.5)
		text.Size = UDim2.fromScale(0.94, 0.45)
		findRows[find] = { frame = row, name = name, text = text }
	end
	local daily = label(side, "DenniUkol", FONT_TEXT, WHITE, 18)
	daily.LayoutOrder = 10
	daily.Size = UDim2.new(1, 0, 0.2, 0)
	local stats = label(side, "Statistika", FONT_TEXT, WHITE, 18)
	stats.LayoutOrder = 11
	stats.Size = UDim2.new(1, 0, 0.09, 0)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local self: Fields = {
		gui = gui,
		button = albumButton,
		coins = coins,
		coinsPill = pill,
		window = window,
		header = header,
		cardsBox = cardsBox,
		cards = cards,
		legend = legend,
		side = side,
		findRows = findRows,
		daily = daily,
		stats = stats,
		summary = nil,
		shown = false,
		connections = {},
	}
	local view = setmetatable(self, AlbumView)
	table.insert(
		view.connections,
		albumButton.Activated:Connect(function()
			view:setOpen(not view.window.Visible)
		end)
	)
	table.insert(
		view.connections,
		close.Activated:Connect(function()
			view:setOpen(false)
		end)
	)
	local camera = Workspace.CurrentCamera
	table.insert(
		view.connections,
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			view:_layout(close)
		end)
	)
	view:_layout(close)
	view:_render()
	return view
end

-- Rozložení podle obrazovky: na šířku karty vlevo a objevy vpravo, na výšku pod sebou.
-- Všechno se vejde bez posouvání.
function AlbumView._layout(self: AlbumView, close: TextButton)
	local viewport = Workspace.CurrentCamera.ViewportSize
	local w = math.min(MAX_W, viewport.X * 0.96)
	local h = math.min(MAX_H, viewport.Y * 0.92)
	self.window.Size = UDim2.fromOffset(w, h)
	local pad = 10
	local headerH = math.max(CLOSE_SIZE, 44)
	self.header.Position = UDim2.fromOffset(pad + 4, pad)
	self.header.Size = UDim2.fromOffset(w - CLOSE_SIZE * 2.6 - pad * 3, headerH)
	close.Size = UDim2.fromOffset(CLOSE_SIZE * 2.4, CLOSE_SIZE)
	close.Position = UDim2.fromOffset(w - CLOSE_SIZE * 2.4 - pad, pad)

	local top = pad + headerH + 8
	local wide = w >= h
	local legendH = 22
	local cardsW, cardsH, sideX, sideY, sideW, sideH
	if wide then
		cardsW = math.floor((w - pad * 3) * 0.58)
		cardsH = h - top - pad - legendH - 6
		sideX, sideY = pad * 2 + cardsW, top
		sideW, sideH = w - sideX - pad, h - top - pad
	else
		cardsW = w - pad * 2
		cardsH = math.floor((h - top) * 0.45)
		sideX, sideY = pad, top + cardsH + legendH + 12
		sideW, sideH = w - pad * 2, h - sideY - pad
	end
	local rows = math.ceil(42 / COLUMNS)
	local gap = 4
	local cellW = math.floor((cardsW - gap * (COLUMNS - 1)) / COLUMNS)
	local cellH = math.floor((cardsH - gap * (rows - 1)) / rows)
	self.cardsBox.Position = UDim2.fromOffset(pad, top)
	self.cardsBox.Size = UDim2.fromOffset(cardsW, cardsH)
	for i, n in MathUtils.tableNumbers() do
		local col = (i - 1) % COLUMNS
		local row = (i - 1) // COLUMNS
		local c = self.cards[n]
		c.Size = UDim2.fromOffset(cellW, cellH)
		c.Position = UDim2.fromOffset(col * (cellW + gap), row * (cellH + gap))
	end
	self.legend.Position = UDim2.fromOffset(pad, top + cardsH + 6)
	self.legend.Size = UDim2.fromOffset(cardsW, legendH)
	self.side.Position = UDim2.fromOffset(sideX, sideY)
	self.side.Size = UDim2.fromOffset(sideW, sideH)
end

function AlbumView._render(self: AlbumView)
	local s = self.summary
	local coins = if s then s.coins else 0
	self.coins.Text = tostring(coins)
	-- Pilulka roste s počtem číslic.
	self.coinsPill.Size = UDim2.fromOffset(48 + math.max(self.coins.TextBounds.X, 14 * #tostring(coins)) + 16, BUTTON_H)
	self.header.Text = `{Texts.ALBUM} · {Texts.coins(coins)}`
	local owned: { [number]: boolean } = {}
	for _, n in (if s then s.cards else {}) do
		owned[n] = true
	end
	for n, c in self.cards do
		if owned[n] then
			c.BackgroundColor3 = RARITY_COLORS[MathUtils.rarity(n)]
			c.TextColor3 = INK
		else
			c.BackgroundColor3 = LOCKED
			c.TextColor3 = LOCKED_TEXT
		end
	end
	local found: { [string]: boolean } = {}
	for _, f in (if s then s.finds else {}) do
		found[f] = true
	end
	for find, row in self.findRows do
		if found[find] then
			row.name.Text = Texts.FIND_NAMES[find]
			row.text.Text = Texts.FIND_DESCRIPTIONS[find]
			row.text.TextColor3 = WHITE
		else
			row.name.Text = Texts.UNKNOWN_FIND
			row.text.Text = ""
		end
	end
	if s then
		self.daily.Text = Texts.daily(s.dailyRow, s.dailyCount, s.dailyNeeded, s.dailyDone)
		self.stats.Text = `{Texts.days(s.completedDays)} · {Texts.wins(s.wins)}`
	else
		self.daily.Text = ""
		self.stats.Text = ""
	end
end

-- Nový souhrn ze serveru.
function AlbumView.setSummary(self: AlbumView, summary: any)
	if type(summary) ~= "table" then
		return
	end
	self.summary = summary
	self:_render()
end

-- Tlačítko Album jen mimo stůl. Skrytí zavře i okno.
function AlbumView.setVisible(self: AlbumView, visible: boolean)
	self.shown = visible
	self.gui.Enabled = visible
	if not visible then
		self.window.Visible = false
	end
end

function AlbumView.setOpen(self: AlbumView, open: boolean)
	self.window.Visible = open and self.shown
end

return AlbumView
