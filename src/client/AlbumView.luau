--!strict
-- Album mimo stůl: tlačítko Album s mincemi k utrácení vlevo nahoře a okno se dvěma záložkami.
-- Album: 42 karet, objevy, denní úkol, splněné dny a výhry. Barvy moře: nabídka s náhledem,
-- nákup s potvrzením a volba barvy. Ukazuje souhrn ze serveru (Remotes.Progress); nákup a volbu
-- jen pošle (onColor), rozhodne server. U stolu se neukazuje (řídí Main.client přes setVisible).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local Config = require(Shared:WaitForChild("Config"))
local SeaTheme = require(Shared:WaitForChild("SeaTheme"))
local FindBadges = require(Shared:WaitForChild("FindBadges"))
local BadgeView = require(script.Parent.BadgeView)
local ColorShop = require(script.Parent.ColorShop)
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
local FONT_BIG = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
local FONT_TEXT = Font.fromEnum(Enum.Font.GothamBold)

-- Barva karty podle vzácnosti; vzácnost se ukáže jen u získané karty.
local RARITY_COLORS: { [string]: Color3 } = {
	bezna = Color3.fromHex("bfe6ff"),
	neobvykla = Color3.fromHex("7ed957"),
	epicka = Color3.fromHex("b48cff"),
	legendarni = Color3.fromHex("ffd23f"),
}
local RARITY_ORDER = { "bezna", "neobvykla", "epicka", "legendarni" }
local FIND_ORDER = FindBadges.ORDER
local BADGE_MIN = 28 -- odznak v albu aspoň tak velký, i na telefonu

local BUTTON_W, BUTTON_H = 120, 48
local CLOSE_SIZE = 48
local MAX_W, MAX_H = 820, 520
local COLUMNS = 7
local TAB_W = 150
-- Náhled barvy: 3 × 3 políčka (voda, voda se dvěma kruhy, zásah, potopená loď).
local PREVIEW = { "water", "miss", "water", "hit", "hit", "water", "water", "sunk", "miss" }

type FindRow = { frame: Frame, name: TextLabel, text: TextLabel, badge: Frame }
type ColorCard = {
	id: string,
	frame: Frame,
	name: TextLabel,
	preview: Frame,
	price: TextLabel,
	button: TextButton,
	note: TextLabel,
}

type Fields = {
	gui: ScreenGui,
	button: TextButton,
	coins: TextLabel,
	coinsPill: Frame,
	settingsSlot: Frame, -- místo pro tlačítko Nastavení vpravo od mincí (vkládá ho SettingsView)
	window: Frame,
	tabAlbum: TextButton,
	tabColors: TextButton,
	tab: string, -- "album", nebo "colors"
	colorsBox: Frame,
	colorCards: { ColorCard },
	confirm: Frame,
	confirmText: TextLabel,
	pending: string?, -- barva, na kterou se hra ptá před nákupem
	onColor: (action: string, id: string) -> (),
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

local function label(parent: Instance, name: string, font: Font, color: Color3, max: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.FontFace = font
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
	b.FontFace = FONT_BIG
	b.TextScaled = true
	b.BackgroundColor3 = SLAB
	b.TextColor3 = INK
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 14)
	sizeLimit(b, 24)
	return b
end

function AlbumView.new(onColor: (action: string, id: string) -> ()): AlbumView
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

	-- Místo pro Nastavení vpravo od mincí.
	local settingsSlot = Instance.new("Frame")
	settingsSlot.Name = "NastaveniMisto"
	settingsSlot.BackgroundTransparency = 1
	settingsSlot.Position = UDim2.fromOffset(12 + BUTTON_W + 10 + 130 + 10, 10)
	settingsSlot.Size = UDim2.fromOffset(170, BUTTON_H)
	settingsSlot.Parent = gui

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

	-- Záložky Album a Barvy moře místo nadpisu.
	local tabAlbum = button(window, "ZalozkaAlbum", Texts.ALBUM)
	local tabColors = button(window, "ZalozkaBarvy", Texts.TAB_COLORS)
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
		c.FontFace = FONT_BIG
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
	legendList.SortOrder = Enum.SortOrder.LayoutOrder
	legendList.Parent = legend
	for i, rarity in RARITY_ORDER do
		local tag = Instance.new("TextLabel")
		tag.Name = rarity
		tag.LayoutOrder = i
		tag.Size = UDim2.fromScale(0.24, 1)
		tag.BackgroundColor3 = RARITY_COLORS[rarity]
		tag.FontFace = FONT_TEXT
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
		-- Odznak vlevo, velikost a odsazení textu nastaví _layout podle výšky řádku.
		local badge = Instance.new("Frame")
		badge.Name = "OdznakBox"
		badge.BackgroundTransparency = 1
		badge.AnchorPoint = Vector2.new(0, 0.5)
		badge.Position = UDim2.new(0, 6, 0.5, 0)
		badge.Parent = row
		BadgeView.draw(badge, FindBadges.LOCKED)
		local name = label(row, "Nazev", FONT_BIG, WHITE, 18)
		name.Position = UDim2.fromScale(0.03, 0.05)
		name.Size = UDim2.fromScale(0.94, 0.45)
		local text = label(row, "Popis", FONT_TEXT, LOCKED_TEXT, 14)
		text.Position = UDim2.fromScale(0.03, 0.5)
		text.Size = UDim2.fromScale(0.94, 0.45)
		findRows[find] = { frame = row, name = name, text = text, badge = badge }
	end
	local daily = label(side, "DenniUkol", FONT_TEXT, WHITE, 18)
	daily.LayoutOrder = 10
	daily.Size = UDim2.new(1, 0, 0.2, 0)
	local stats = label(side, "Statistika", FONT_TEXT, WHITE, 18)
	stats.LayoutOrder = 11
	stats.Size = UDim2.new(1, 0, 0.09, 0)

	-- Barvy moře: karta s názvem, náhledem, cenou, tlačítkem a tím, kolik mincí chybí.
	local colorsBox = Instance.new("Frame")
	colorsBox.Name = "Barvy"
	colorsBox.BackgroundTransparency = 1
	colorsBox.Visible = false
	colorsBox.Parent = window
	local colorCards: { ColorCard } = {}
	for i, card in ColorShop.cards(nil) do
		local frame = Instance.new("Frame")
		frame.Name = card.id
		frame.LayoutOrder = i
		frame.BackgroundColor3 = DEEP
		frame.Parent = colorsBox
		corner(frame, 12)
		local name = label(frame, "Nazev", FONT_BIG, WHITE, 20)
		name.TextXAlignment = Enum.TextXAlignment.Center
		local preview = Instance.new("Frame")
		preview.Name = "Nahled"
		preview.BackgroundTransparency = 1
		preview.Parent = frame
		local theme: any = SeaTheme.colors[card.id] or SeaTheme.more
		for j, kind in PREVIEW do
			local cell = Instance.new("Frame")
			cell.Name = `Policko{j}`
			cell.BorderSizePixel = 0
			cell.BackgroundColor3 = Color3.fromHex(theme[kind])
			cell.Position = UDim2.fromScale(((j - 1) % 3) / 3, ((j - 1) // 3) / 3)
			cell.Size = UDim2.new(1 / 3, -3, 1 / 3, -3)
			cell.Parent = preview
			corner(cell, 4)
			local edge = Instance.new("UIStroke")
			edge.Color = Color3.fromHex(theme.line)
			edge.Transparency = theme.lineTransparency
			edge.Parent = cell
			if kind == "miss" then
				-- Voda: dva kruhy jako na mřížce.
				for k, scale in { 0.7, 0.35 } do
					local ring = Instance.new("Frame")
					ring.Name = `Kruh{k}`
					ring.AnchorPoint = Vector2.new(0.5, 0.5)
					ring.Position = UDim2.fromScale(0.5, 0.5)
					ring.Size = UDim2.fromScale(scale, scale)
					ring.BackgroundTransparency = 1
					ring.Parent = cell
					corner(ring, 100)
					local line = Instance.new("UIStroke")
					line.Color = Color3.fromHex(theme.missRing)
					line.Thickness = 1.5
					line.Parent = ring
				end
			end
		end
		local price = label(frame, "Cena", FONT_TEXT, GOLD, 18)
		price.TextXAlignment = Enum.TextXAlignment.Center
		local action = button(frame, "Tlacitko", card.buttonText)
		local note = label(frame, "Chybi", FONT_TEXT, LOCKED_TEXT, 15)
		note.TextXAlignment = Enum.TextXAlignment.Center
		table.insert(colorCards, {
			id = card.id,
			frame = frame,
			name = name,
			preview = preview,
			price = price,
			button = action,
			note = note,
		})
	end

	-- Otázka před nákupem přes celé okno.
	local confirm = Instance.new("Frame")
	confirm.Name = "Potvrzeni"
	confirm.Size = UDim2.fromScale(1, 1)
	confirm.BackgroundColor3 = Color3.new(0, 0, 0)
	confirm.BackgroundTransparency = 0.35
	confirm.Visible = false
	confirm.ZIndex = 10
	confirm.Parent = window
	corner(confirm, 18)
	local dialog = Instance.new("Frame")
	dialog.Name = "Otazka"
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.Size = UDim2.fromOffset(340, 170)
	dialog.BackgroundColor3 = PANEL
	dialog.ZIndex = 11
	dialog.Parent = confirm
	corner(dialog, 16)
	local dialogStroke = Instance.new("UIStroke")
	dialogStroke.Color = GOLD
	dialogStroke.Thickness = 2
	dialogStroke.Parent = dialog
	local confirmText = label(dialog, "Text", FONT_BIG, WHITE, 24)
	confirmText.TextXAlignment = Enum.TextXAlignment.Center
	confirmText.Position = UDim2.fromOffset(14, 12)
	confirmText.Size = UDim2.new(1, -28, 0, 80)
	confirmText.ZIndex = 12
	local yes = button(dialog, "Koupit", Texts.BUY)
	yes.Position = UDim2.new(0, 14, 1, -62)
	yes.Size = UDim2.new(0.5, -21, 0, 48)
	yes.BackgroundColor3 = GOLD
	yes.ZIndex = 12
	local no = button(dialog, "Zpet", Texts.BACK)
	no.Position = UDim2.new(0.5, 7, 1, -62)
	no.Size = UDim2.new(0.5, -21, 0, 48)
	no.ZIndex = 12

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local self: Fields = {
		gui = gui,
		button = albumButton,
		coins = coins,
		coinsPill = pill,
		settingsSlot = settingsSlot,
		window = window,
		tabAlbum = tabAlbum,
		tabColors = tabColors,
		tab = "album",
		colorsBox = colorsBox,
		colorCards = colorCards,
		confirm = confirm,
		confirmText = confirmText,
		pending = nil,
		onColor = onColor,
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
	local function connect(signal: RBXScriptSignal, fn: () -> ())
		table.insert(view.connections, signal:Connect(fn))
	end
	connect(tabAlbum.Activated, function()
		view:_setTab("album")
	end)
	connect(tabColors.Activated, function()
		view:_setTab("colors")
	end)
	for _, card in colorCards do
		connect(card.button.Activated, function()
			view:_tapColor(card.id)
		end)
	end
	connect(yes.Activated, function()
		local id = view.pending
		view:_setPending(nil)
		if id then
			view.onColor("buy", id)
		end
	end)
	connect(no.Activated, function()
		view:_setPending(nil)
	end)
	local camera = Workspace.CurrentCamera
	table.insert(
		view.connections,
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			view:_layout(close)
		end)
	)
	view:_layout(close)
	view:_setTab("album")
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
	-- Záložky vedle sebe, na úzkém okně se zúží.
	local tabW = math.min(TAB_W, math.floor((w - CLOSE_SIZE * 2.4 - pad * 4) / 2))
	self.tabAlbum.Position = UDim2.fromOffset(pad, pad)
	self.tabAlbum.Size = UDim2.fromOffset(tabW, headerH)
	self.tabColors.Position = UDim2.fromOffset(pad * 2 + tabW, pad)
	self.tabColors.Size = UDim2.fromOffset(tabW, headerH)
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
	-- Odznak objevu: čtverec podle výšky řádku (0,1 výšky sloupce), aspoň BADGE_MIN.
	local badgeSize = math.max(BADGE_MIN, math.floor(sideH * 0.1 * 0.82))
	for _, row in self.findRows do
		row.badge.Size = UDim2.fromOffset(badgeSize, badgeSize)
		local left = badgeSize + 14
		row.name.Position = UDim2.new(0, left, 0.05, 0)
		row.name.Size = UDim2.new(1, -left - 6, 0.45, 0)
		row.text.Position = UDim2.new(0, left, 0.5, 0)
		row.text.Size = UDim2.new(1, -left - 6, 0.45, 0)
	end

	-- Barvy: na šířku 4 vedle sebe, na výšku 2 × 2.
	local boxW, boxH = w - pad * 2, h - top - pad
	self.colorsBox.Position = UDim2.fromOffset(pad, top)
	self.colorsBox.Size = UDim2.fromOffset(boxW, boxH)
	local perRow = if wide then 4 else 2
	local rowsN = math.ceil(#self.colorCards / perRow)
	local cardW = math.floor((boxW - gap * 2 * (perRow - 1)) / perRow)
	local cardH = math.floor((boxH - gap * 2 * (rowsN - 1)) / rowsN)
	local inner = 8
	local buttonH = 44
	local nameH, priceH, noteH = 26, 22, 20
	local previewSize = math.max(30, math.min(cardW - inner * 2, cardH - inner * 6 - nameH - priceH - buttonH - noteH))
	-- Obsah karty svisle na střed, ať pod tlačítkem nezůstane prázdné místo.
	local contentH = inner * 4 + nameH + previewSize + priceH + buttonH + 2 + noteH
	local startY = math.max(inner, math.floor((cardH - contentH) / 2) + inner)
	for i, card in self.colorCards do
		local col = (i - 1) % perRow
		local row = (i - 1) // perRow
		card.frame.Position = UDim2.fromOffset(col * (cardW + gap * 2), row * (cardH + gap * 2))
		card.frame.Size = UDim2.fromOffset(cardW, cardH)
		local y = startY
		card.name.Position = UDim2.fromOffset(inner, y)
		card.name.Size = UDim2.fromOffset(cardW - inner * 2, nameH)
		y += nameH + inner
		card.preview.Position = UDim2.fromOffset(math.floor((cardW - previewSize) / 2), y)
		card.preview.Size = UDim2.fromOffset(previewSize, previewSize)
		y += previewSize + inner
		card.price.Position = UDim2.fromOffset(inner, y)
		card.price.Size = UDim2.fromOffset(cardW - inner * 2, priceH)
		y += priceH + inner
		card.button.Position = UDim2.fromOffset(inner, y)
		card.button.Size = UDim2.fromOffset(cardW - inner * 2, buttonH)
		y += buttonH + 2
		card.note.Position = UDim2.fromOffset(inner, y)
		card.note.Size = UDim2.fromOffset(cardW - inner * 2, noteH)
	end
end

-- Přepne záložku. Otázka na nákup se zavře.
function AlbumView._setTab(self: AlbumView, tab: string)
	self.tab = tab
	self:_setPending(nil)
	local album = tab == "album"
	self.cardsBox.Visible = album
	self.legend.Visible = album
	self.side.Visible = album
	self.colorsBox.Visible = not album
	for _, pair in { { self.tabAlbum, album }, { self.tabColors, not album } } :: { any } do
		local b: TextButton, active: boolean = pair[1], pair[2]
		b.BackgroundColor3 = if active then SLAB else DEEP
		b.TextColor3 = if active then INK else WHITE
	end
end

function AlbumView._setPending(self: AlbumView, id: string?)
	self.pending = id
	self.confirm.Visible = id ~= nil
	if id then
		for _, card in ColorShop.cards(self.summary) do
			if card.id == id then
				self.confirmText.Text = ColorShop.confirmText(card)
			end
		end
	end
end

-- Klepnutí na tlačítko barvy: Koupit se nejdřív zeptá, Použít rovnou pošle volbu.
function AlbumView._tapColor(self: AlbumView, id: string)
	for _, card in ColorShop.cards(self.summary) do
		if card.id == id and card.enabled then
			if card.action == "buy" then
				self:_setPending(id)
			elseif card.action == "use" then
				self.onColor("choose", id)
			end
		end
	end
end

function AlbumView._render(self: AlbumView)
	local s = self.summary
	local coins = if s then s.coins else 0
	self.coins.Text = tostring(coins)
	-- Pilulka roste s počtem číslic.
	self.coinsPill.Size = UDim2.fromOffset(48 + math.max(self.coins.TextBounds.X, 14 * #tostring(coins)) + 16, BUTTON_H)
	-- Nastavení hned vpravo od pilulky.
	local pill = self.coinsPill
	self.settingsSlot.Position = UDim2.fromOffset(pill.Position.X.Offset + pill.Size.X.Offset + 10, pill.Position.Y.Offset)
	for i, card in ColorShop.cards(s) do
		local view = self.colorCards[i]
		view.name.Text = card.name
		view.price.Text = card.priceText
		view.button.Text = card.buttonText
		view.button.Active = card.enabled
		view.button.AutoButtonColor = card.enabled
		view.button.BackgroundColor3 = if card.action == "using" then GOLD elseif card.enabled then SLAB else LOCKED
		view.button.TextColor3 = if card.enabled or card.action == "using" then INK else LOCKED_TEXT
		view.note.Text = card.note
	end
	-- Po nákupu (nebo když mince už nestačí) otázka zmizí.
	local pending = self.pending
	if pending then
		for _, card in ColorShop.cards(s) do
			if card.id == pending and not (card.action == "buy" and card.enabled) then
				self:_setPending(nil)
			end
		end
	end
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
		BadgeView.set(row.badge, FindBadges.badge(find, found[find] == true))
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
		self:_setPending(nil)
	end
end

function AlbumView.setOpen(self: AlbumView, open: boolean)
	self.window.Visible = open and self.shown
	if not self.window.Visible then
		self:_setPending(nil)
	end
end

return AlbumView
