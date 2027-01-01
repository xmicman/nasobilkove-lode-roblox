--!strict
-- Album mimo stůl: tlačítko Album s mincemi k utrácení vlevo nahoře a okno se dvěma záložkami.
-- Album: 42 karet, objevy, denní úkol, splněné dny a výhry. Barvy moře: nabídka s náhledem,
-- nákup s potvrzením a volba barvy. Ukazuje souhrn ze serveru (Remotes.Progress); nákup a volbu
-- jen pošle (onColor), rozhodne server. U stolu se neukazuje (řídí Main.client přes setVisible).
local GuiService = game:GetService("GuiService")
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
local CardDetail = require(script.Parent.CardDetail)
local UserInputService = game:GetService("UserInputService")
local Texts = require(script.Parent.Texts)
local HudLayout = require(script.Parent.HudLayout)
local UiTheme = require(script.Parent.UiTheme)
local StatBadge = require(script.Parent.StatBadge)

-- Barvy z UiTheme (zadání vzhled-ui).
local C = UiTheme.COLORS
local DEEP = C.section
local INK = C.outline -- tmavý text na světlé kartě
local WHITE = C.text
local LOCKED = C.locked
local GOLD = C.coin
local LOCKED_TEXT = C.lockedText
local FONT_BIG = UiTheme.FONT
local FONT_TEXT = UiTheme.FONT_TEXT

-- Barva karty podle vzácnosti; vzácnost se ukáže jen u získané karty.
local RARITY_COLORS = UiTheme.RARITY
local FIND_ORDER = FindBadges.ORDER
local BADGE_MIN = 28 -- odznak v albu aspoň tak velký, i na telefonu

local BUTTON_H = 48 -- pilulka s mincemi
local ICON, ICON_PHONE = 64, 52 -- ikona Album mimo stůl, popisek pod ní
local ICON_CAPTION = 22
local PHONE_HEIGHT = 500 -- nižší obrazovka (telefon) má menší ikony
local CLOSE_SIZE = 48
local MAX_W, MAX_H = 820, 520
local MAX_H_TALL = 800 -- na výšku je místa víc, karty pak mají aspoň TOUCH bodů
local COLUMNS = 7 -- karty na výšku (7 × 6)
local COLUMNS_WIDE = 9 -- karty na šířku (9 × 5)
local TOUCH = 44 -- dotyková plocha karty včetně mezery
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
	hits: { [number]: TextButton }, -- dotyková plocha karty včetně poloviny mezery
	intro: TextLabel,
	detail: CardDetail.CardDetail,
	side: Frame,
	findRows: { [string]: FindRow },
	daily: TextLabel,
	statDays: StatBadge.StatBadge,
	statWins: StatBadge.StatBadge,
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
	UiTheme.outline(l)
	return l
end

local function button(parent: Instance, name: string, text: string, kind: string): TextButton
	return UiTheme.button(parent, name, text, kind, 24)
end

-- Ikona otevřené knihy: dvě bílé stránky a tmavý hřbet.
local function book(parent: Instance)
	local box = Instance.new("Frame")
	box.Name = "Kniha"
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromScale(0.64, 0.5)
	box.Parent = parent
	for i, x in { 0, 0.52 } do
		local page = Instance.new("Frame")
		page.Name = "Strana" .. i
		page.Position = UDim2.fromScale(x, 0)
		page.Size = UDim2.fromScale(0.48, 1)
		page.BackgroundColor3 = C.gear
		page.BorderSizePixel = 0
		page.Parent = box
		corner(page, 3)
		local edge = Instance.new("UIStroke")
		edge.Color = C.outline
		edge.Thickness = 2
		edge.Parent = page
		for k = 1, 3 do
			local line = Instance.new("Frame")
			line.Name = "Radek" .. k
			line.Position = UDim2.fromScale(0.18, 0.2 + (k - 1) * 0.22)
			line.Size = UDim2.new(0.64, 0, 0, 2)
			line.BackgroundColor3 = C.outline
			line.BackgroundTransparency = 0.4
			line.BorderSizePixel = 0
			line.Parent = page
		end
	end
end

function AlbumView.new(onColor: (action: string, id: string) -> (), onOpen: (() -> ())?): AlbumView
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeAlbum"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 7
	gui.Enabled = false

	-- Mimo stůl pod horní lištou Robloxu: vlevo ikona Album a za ní mince, Nastavení vpravo (HudLayout).
	local albumButton = button(gui, "Album", Texts.ALBUM, "helper")
	albumButton.Position = UDim2.fromOffset(12, 6)
	book(albumButton)
	local albumCaption = UiTheme.caption(albumButton)
	albumCaption.AnchorPoint = Vector2.new(0.5, 0)
	albumCaption.Position = UDim2.new(0.5, 0, 1, 0)
	albumCaption.Size = UDim2.new(1, 40, 0, ICON_CAPTION + 4)

	-- Mince: žlutá pilulka (druh coin), mince a číslo.
	local pill = Instance.new("Frame")
	pill.Name = "Mince"
	pill.Size = UDim2.fromOffset(130, BUTTON_H)
	pill.Parent = gui
	UiTheme.fill(pill, "coin")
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
	rim.Color = C.outline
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
	innerRim.Color = C.coinEdge
	innerRim.Thickness = 2
	innerRim.Parent = inner
	local coins = label(pill, "Pocet", FONT_BIG, WHITE, 26)
	coins.TextScaled = false
	coins.TextSize = 26
	coins.TextWrapped = false
	coins.Position = UDim2.fromOffset(48, 0)
	coins.Size = UDim2.new(1, -56, 1, 0)
	UiTheme.outline(coins, 2)

	-- Místo pro Nastavení vpravo nahoře, stejně jako u stolu.
	local settingsSlot = Instance.new("Frame")
	settingsSlot.Name = "NastaveniMisto"
	settingsSlot.BackgroundTransparency = 1
	settingsSlot.Parent = gui

	-- Okno alba přes střed obrazovky.
	local window = Instance.new("Frame")
	window.Name = "Okno"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Visible = false
	window.Parent = gui
	corner(window, 18)
	UiTheme.window(window)

	-- Záložky Album a Barvy moře místo nadpisu.
	local tabAlbum = button(window, "ZalozkaAlbum", Texts.ALBUM, "helper")
	local tabColors = button(window, "ZalozkaBarvy", Texts.TAB_COLORS, "idle")
	local close = button(window, "Zavrit", Texts.CLOSE, "exit")

	local cardsBox = Instance.new("Frame")
	cardsBox.Name = "Karty"
	cardsBox.BackgroundTransparency = 1
	cardsBox.Parent = window
	local cards: { [number]: TextLabel } = {}
	local hits: { [number]: TextButton } = {}
	for i, n in MathUtils.tableNumbers() do
		-- Karta jde otevřít: průhledné tlačítko přes kartu i polovinu mezery kolem.
		local hit = Instance.new("TextButton")
		hit.Name = `Karta{n}`
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.Parent = cardsBox
		hits[n] = hit
		local c = Instance.new("TextLabel")
		c.Name = "Obraz"
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.Position = UDim2.fromScale(0.5, 0.5)
		c.Text = tostring(n)
		c.FontFace = FONT_BIG
		c.TextScaled = true
		c.BackgroundColor3 = LOCKED
		c.TextColor3 = LOCKED_TEXT
		c.LayoutOrder = i
		c.Parent = hit
		corner(c, 8)
		sizeLimit(c, 26)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0.15, 0), UDim.new(0.15, 0)
		pad.Parent = c
		cards[n] = c
	end

	-- Úvodní věta: jak kartu získat a kolik jich hráč má.
	local intro = label(window, "Uvod", FONT_TEXT, WHITE, 18)
	intro.TextScaled = true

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
		row.Size = UDim2.new(1, 0, 0.11, 0)
		row.Parent = side
		corner(row, 8)
		UiTheme.section(row)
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
	daily.Size = UDim2.new(1, 0, 0.13, 0)
	-- Splněné dny a výhry: dva štítky vedle sebe (ikona, číslo, popisek).
	local stats = Instance.new("Frame")
	stats.Name = "Statistika"
	stats.BackgroundTransparency = 1
	stats.LayoutOrder = 11
	stats.Size = UDim2.new(1, 0, 0.11, 0)
	stats.Parent = side
	local statsList = Instance.new("UIListLayout")
	statsList.FillDirection = Enum.FillDirection.Horizontal
	statsList.Padding = UDim.new(0, 6)
	statsList.SortOrder = Enum.SortOrder.LayoutOrder
	statsList.Parent = stats
	local statDays = StatBadge.new(stats, "days", 1)
	local statWins = StatBadge.new(stats, "wins", 2)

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
		frame.Parent = colorsBox
		corner(frame, 12)
		UiTheme.section(frame)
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
			cell.BackgroundColor3 = UiTheme.hex(theme[kind])
			cell.Position = UDim2.fromScale(((j - 1) % 3) / 3, ((j - 1) // 3) / 3)
			cell.Size = UDim2.new(1 / 3, -3, 1 / 3, -3)
			cell.Parent = preview
			corner(cell, 4)
			local edge = Instance.new("UIStroke")
			edge.Color = UiTheme.hex(theme.line)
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
					line.Color = UiTheme.hex(theme.missRing)
					line.Thickness = 1.5
					line.Parent = ring
				end
			end
		end
		local price = label(frame, "Cena", FONT_TEXT, GOLD, 18)
		price.TextXAlignment = Enum.TextXAlignment.Center
		local action = button(frame, "Tlacitko", card.buttonText, "main")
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
	UiTheme.backdrop(confirm, 0.35)
	confirm.Visible = false
	confirm.ZIndex = 10
	confirm.Parent = window
	corner(confirm, 18)
	local dialog = Instance.new("Frame")
	dialog.Name = "Otazka"
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.Size = UDim2.fromOffset(340, 170)
	dialog.ZIndex = 11
	dialog.Parent = confirm
	corner(dialog, 16)
	UiTheme.window(dialog)
	local confirmText = label(dialog, "Text", FONT_BIG, WHITE, 24)
	confirmText.TextXAlignment = Enum.TextXAlignment.Center
	confirmText.Position = UDim2.fromOffset(14, 12)
	confirmText.Size = UDim2.new(1, -28, 0, 80)
	confirmText.ZIndex = 12
	local yes = button(dialog, "Koupit", Texts.BUY, "main")
	yes.Position = UDim2.new(0, 14, 1, -62)
	yes.Size = UDim2.new(0.5, -21, 0, 48)
	UiTheme.setZIndex(yes, 12)
	local no = button(dialog, "Zpet", Texts.BACK, "idle")
	no.Position = UDim2.new(0.5, 7, 1, -62)
	no.Size = UDim2.new(0.5, -21, 0, 48)
	UiTheme.setZIndex(no, 12)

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
		hits = hits,
		intro = intro,
		detail = CardDetail.new(gui.DisplayOrder + 1, RARITY_COLORS),
		side = side,
		findRows = findRows,
		daily = daily,
		statDays = statDays,
		statWins = statWins,
		summary = nil,
		shown = false,
		connections = {},
	}
	local view = setmetatable(self, AlbumView)
	table.insert(
		view.connections,
		albumButton.Activated:Connect(function()
			view:setOpen(not view.window.Visible)
			if view.window.Visible and onOpen then
				onOpen()
			end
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
	for n, hit in hits do
		connect(hit.Activated, function()
			view:_openCard(n)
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
	table.insert(
		view.connections,
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			view:_layout(close)
			view:_layoutTop()
		end)
	)
	-- Nastavení je na počítači v řádku lišty Robloxu: při změně lišty se posune.
	table.insert(
		view.connections,
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
			view:_layoutTop()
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
	-- Plocha bez horní lišty Robloxu, ať se okno vejde celé.
	local area = self.gui.AbsoluteSize
	if area.Y < 1 then
		area = Workspace.CurrentCamera.ViewportSize
	end
	local w = math.min(MAX_W, area.X * 0.96)
	local h = math.min(if area.X >= area.Y then MAX_H else MAX_H_TALL, area.Y * 0.96)
	self.window.Size = UDim2.fromOffset(w, h)
	local pad = if h < 400 then 8 else 10
	local headerH = if h < 400 then 44 else CLOSE_SIZE
	-- Záložky vedle sebe, na úzkém okně se zúží.
	local tabW = math.min(TAB_W, math.floor((w - CLOSE_SIZE * 2.4 - pad * 4) / 2))
	self.tabAlbum.Position = UDim2.fromOffset(pad, pad)
	self.tabAlbum.Size = UDim2.fromOffset(tabW, headerH)
	self.tabColors.Position = UDim2.fromOffset(pad * 2 + tabW, pad)
	self.tabColors.Size = UDim2.fromOffset(tabW, headerH)
	close.Size = UDim2.fromOffset(CLOSE_SIZE * 2.4, headerH)
	close.Position = UDim2.fromOffset(w - CLOSE_SIZE * 2.4 - pad, pad)
	-- Volné místo v záhlaví mezi záložkami a Zavřít.

	local top = pad + headerH + (if h < 400 then 8 else 14)
	local wide = w >= h
	local introH = 22
	local introGap = if h < 400 then 8 else 12 -- mezera mezi úvodní větou a kartami
	local columns = if wide then COLUMNS_WIDE else COLUMNS
	local cardsW, cardsH, sideX, sideY, sideW, sideH
	if wide then
		-- Na šířku: úvodní věta a karty 9 × 5 vlevo, objevy vpravo.
		-- Sloupec karet aspoň tak široký, aby karta i s mezerou měla TOUCH bodů.
		local avail = w - pad * 3
		cardsW = math.max(math.floor(avail * 0.58), math.min(columns * TOUCH, math.floor(avail * 0.68)))
		cardsH = h - top - introH - introGap - pad
		sideX = pad * 2 + cardsW
		sideW = w - sideX - pad
		self.intro.Position = UDim2.fromOffset(pad, top)
		self.intro.Size = UDim2.fromOffset(cardsW, introH)
		sideY = top
		sideH = h - sideY - pad
	else
		-- Na výšku: úvodní věta, karty 7 × 6 a objevy pod sebou.
		cardsW = w - pad * 2
		local rowsTall = math.ceil(42 / COLUMNS)
		local avail = h - top - introH - introGap
		cardsH = math.max(math.floor(avail * 0.45), math.min(rowsTall * TOUCH, math.floor(avail * 0.55)))
		self.intro.Position = UDim2.fromOffset(pad, top)
		self.intro.Size = UDim2.fromOffset(cardsW, introH)
		sideX, sideY = pad, top + introH + introGap + cardsH + 12
		sideW, sideH = w - pad * 2, h - sideY - pad
	end
	local rows = math.ceil(42 / columns)
	local gap = 4
	-- Rozteč karet; dotyková plocha je celá rozteč (karta i polovina mezery z každé strany).
	local stepX = (cardsW + gap) / columns
	local stepY = (cardsH + gap) / rows
	self.cardsBox.Position = UDim2.fromOffset(pad - gap / 2, top + introH + introGap - gap / 2)
	self.cardsBox.Size = UDim2.fromOffset(cardsW + gap, cardsH + gap)
	for i, n in MathUtils.tableNumbers() do
		local col = (i - 1) % columns
		local row = (i - 1) // columns
		local hit = self.hits[n]
		hit.Position = UDim2.fromOffset(math.floor(col * stepX), math.floor(row * stepY))
		hit.Size = UDim2.fromOffset(math.floor(stepX), math.floor(stepY))
		self.cards[n].Size = UDim2.new(1, -gap, 1, -gap)
	end
	self.side.Position = UDim2.fromOffset(sideX, sideY)
	self.side.Size = UDim2.fromOffset(sideW, sideH)
	-- Odznak objevu: čtverec podle výšky řádku (0,11 výšky sloupce), aspoň BADGE_MIN.
	local badgeSize = math.max(BADGE_MIN, math.floor(sideH * 0.11 * 0.82))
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

-- Horní řada mimo stůl: vlevo ikona Album a za ní pilulka s mincemi, Nastavení vpravo nahoře
-- na stejném místě jako u stolu (HudLayout.offTable), na počítači v řádku lišty Robloxu.
function AlbumView._layoutTop(self: AlbumView)
	local area = self.gui.AbsoluteSize
	local size = if area.Y > 0 and area.Y < PHONE_HEIGHT then ICON_PHONE else ICON
	local top = 6
	self.button.Size = UDim2.fromOffset(size, size)
	self.button.Position = UDim2.fromOffset(12, top)
	self.coinsPill.Position = UDim2.fromOffset(12 + size + 14, top + math.floor((size - BUTTON_H) / 2))
	-- Telefon stejně jako v Main (dotyk a kratší strana pod PHONE_SHORT_SIDE).
	local phone = UserInputService.TouchEnabled and math.min(area.X, area.Y) < Config.PHONE_SHORT_SIDE
	-- Lišta v bodech obrazovky; ScreenGui alba začíná pod ní (GetGuiInset), proto se y přepočítá.
	local inset = GuiService.TopbarInset
	local guiInset = GuiService:GetGuiInset()
	local origin = self.gui.AbsolutePosition + guiInset
	local barTop = inset.Max.Y
	local r = HudLayout.offTable(area.X, area.Y, phone, Config.FLAT_PADDING, barTop, inset.Max.X - origin.X)
	local y = if phone then r.y else r.y + barTop - origin.Y
	self.settingsSlot.Position = UDim2.fromOffset(r.x, y)
	self.settingsSlot.Size = UDim2.fromOffset(r.w, r.h)
end

-- Přepne záložku. Otázka na nákup se zavře.
function AlbumView._setTab(self: AlbumView, tab: string)
	self.tab = tab
	self:_setPending(nil)
	local album = tab == "album"
	self.cardsBox.Visible = album
	self.intro.Visible = album
	self.side.Visible = album
	self.colorsBox.Visible = not album
	for _, pair in { { self.tabAlbum, album }, { self.tabColors, not album } } :: { any } do
		local b: TextButton, active: boolean = pair[1], pair[2]
		UiTheme.setKind(b, if active then "helper" else "idle")
		UiTheme.setSelected(b, active)
	end
end

-- Klepnutí na kartu otevře její detail.
function AlbumView._openCard(self: AlbumView, n: number)
	local owned = false
	for _, have in (if self.summary then self.summary.cards else {}) do
		if have == n then
			owned = true
		end
	end
	self.detail:show(n, owned)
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
	self:_layoutTop()
	for i, card in ColorShop.cards(s) do
		local view = self.colorCards[i]
		view.name.Text = card.name
		view.price.Text = card.priceText
		UiTheme.setText(view.button, card.buttonText)
		-- Používaná barva žlutá, koupit zeleně, použít modře, na nákup chybí mince šedě.
		UiTheme.setKind(view.button, if card.action == "using" then "coin" elseif card.action == "buy" then "main" else "helper")
		UiTheme.setEnabled(view.button, card.enabled or card.action == "using")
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
	local have = 0
	for _, n in (if s then s.cards else {}) do
		owned[n] = true
		have += 1
	end
	self.intro.Text = Texts.albumIntro(have, #MathUtils.tableNumbers())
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
		self.statDays:set(Texts.formatNumber(s.completedDays), Texts.STAT_DAYS)
		self.statWins:set(Texts.formatNumber(s.wins), Texts.STAT_WINS)
	else
		self.daily.Text = ""
		self.statDays:set("", Texts.STAT_DAYS)
		self.statWins:set("", Texts.STAT_WINS)
	end
end

-- Po změně jazyka: stálé popisky a vše, co skládá _render.
function AlbumView.relabel(self: AlbumView)
	UiTheme.setText(self.button, Texts.ALBUM)
	UiTheme.setText(self.tabAlbum, Texts.ALBUM)
	UiTheme.setText(self.tabColors, Texts.TAB_COLORS)
	UiTheme.setText(self.window:FindFirstChild("Zavrit") :: GuiButton, Texts.CLOSE)
	local dialog = self.confirm:FindFirstChild("Otazka", true)
	if dialog then
		UiTheme.setText(dialog:FindFirstChild("Koupit") :: GuiButton, Texts.BUY)
		UiTheme.setText(dialog:FindFirstChild("Zpet") :: GuiButton, Texts.BACK)
	end
	local pending = self.pending
	self:_render()
	if pending then
		self:_setPending(pending)
	end
	self.detail:relabel()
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
		self.detail:close()
	end
end

function AlbumView.setOpen(self: AlbumView, open: boolean)
	self.window.Visible = open and self.shown
	if not self.window.Visible then
		self:_setPending(nil)
		self.detail:close()
	end
end

return AlbumView
