--!strict
-- Tlačítko Nastavení (ozubené kolo z prvků rozhraní a popisek) a okno s volbami Efekty a Zobrazení.
-- Tlačítko se vkládá do místa, které připraví BoardFlat (u stolu) nebo AlbumView (mimo stůl).
-- Okno nepropustí klepnutí do hry, klepnutí mimo okno ho zavře. Zvuk tu není, řídí ho nabídka Robloxu.
local Players = game:GetService("Players")

local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Texts = require(script.Parent.Texts)

local PANEL = Color3.fromHex("0b2f3f")
local SLAB = Color3.fromHex("fff6e6")
local INK = Color3.fromHex("0b2f3f")
local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromHex("ffd23f")
local FONT_BIG = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
local FONT_TEXT = Enum.Font.GothamBold

-- Rozměry okna v bodech (vzhled, ne herní pravidla).
local WINDOW_W = 380 -- největší šířka okna
local MARGIN = 12 -- okraj okna od kraje obrazovky
local PAD = 14 -- vnitřní okraj okna
local HEADER_H = 44 -- nadpis a křížek (dotyková plocha aspoň 44)
local ROW_H = 52 -- řádek volby (tlačítka aspoň 44)
local LIMIT_H = 40 -- řádek s odpočtem nebo upozorněním na tah
local GAP = 8
local BLEED = 200 -- pozadí přesahuje do bezpečné oblasti (výřez telefonu)

export type Callbacks = {
	onEffects: (fewer: boolean) -> (),
	onView: (standard: boolean) -> (), -- true: 3D stůl, false: Mřížka
	onOpen: (open: boolean) -> (),
}

type Choice = { row: Frame, a: TextButton, b: TextButton }

type Fields = {
	gui: ScreenGui,
	button: TextButton,
	backdrop: TextButton,
	window: TextButton,
	effects: Choice,
	view: Choice,
	limit: TextLabel,
	fewer: boolean,
	standard: boolean,
	touch: boolean,
	limitText: string?,
	callbacks: Callbacks,
}

local SettingsView = {}
SettingsView.__index = SettingsView

export type SettingsView = typeof(setmetatable({} :: Fields, SettingsView))

local function corner(parent: Instance, r: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = r
	c.Parent = parent
end

local function sizeLimit(parent: Instance, max: number, min: number)
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = min
	c.Parent = parent
end

local function textButton(parent: Instance, name: string, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.BackgroundColor3 = SLAB
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	b.FontFace = FONT_BIG
	b.TextColor3 = INK
	b.TextScaled = true
	b.Text = text
	corner(b, UDim.new(0, 12))
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = b
	sizeLimit(b, 22, 10)
	b.Parent = parent
	return b
end

-- Ozubené kolo: tělo, čtyři příčky (osm zubů) a otvor uprostřed v barvě tlačítka.
local function gear(parent: Instance): Frame
	local box = Instance.new("Frame")
	box.Name = "Kolo"
	box.BackgroundTransparency = 1
	box.Parent = parent
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.DominantAxis = Enum.DominantAxis.Height
	aspect.Parent = box
	for i = 0, 3 do
		local tooth = Instance.new("Frame")
		tooth.AnchorPoint = Vector2.new(0.5, 0.5)
		tooth.Position = UDim2.fromScale(0.5, 0.5)
		tooth.Size = UDim2.fromScale(0.2, 0.98)
		tooth.Rotation = i * 45
		tooth.BackgroundColor3 = INK
		tooth.BorderSizePixel = 0
		tooth.Parent = box
		corner(tooth, UDim.new(0.2, 0))
	end
	local body = Instance.new("Frame")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(0.74, 0.74)
	body.BackgroundColor3 = INK
	body.BorderSizePixel = 0
	body.Parent = box
	corner(body, UDim.new(0.5, 0))
	local hole = Instance.new("Frame")
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.Position = UDim2.fromScale(0.5, 0.5)
	hole.Size = UDim2.fromScale(0.34, 0.34)
	hole.BackgroundColor3 = SLAB
	hole.BorderSizePixel = 0
	hole.ZIndex = 2
	hole.Parent = box
	corner(hole, UDim.new(0.5, 0))
	return box
end

-- Řádek volby: popisek vlevo, dvě tlačítka vpravo, zvolené zlaté.
local function choice(parent: Instance, name: string, title: string, a: string, b: string): Choice
	local row = Instance.new("Frame")
	row.Name = name
	row.BackgroundTransparency = 1
	row.Parent = parent
	local label = Instance.new("TextLabel")
	label.Name = "Popisek"
	label.BackgroundTransparency = 1
	label.Font = FONT_TEXT
	label.TextColor3 = WHITE
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = title
	label.Position = UDim2.fromScale(0, 0.15)
	label.Size = UDim2.fromScale(0.36, 0.7)
	sizeLimit(label, 22, 10)
	label.Parent = row
	local first = textButton(row, "A", a)
	first.Position = UDim2.fromScale(0.38, 0)
	first.Size = UDim2.new(0.31, -GAP / 2, 1, 0)
	local second = textButton(row, "B", b)
	second.Position = UDim2.new(0.69, GAP / 2, 0, 0)
	second.Size = UDim2.new(0.31, -GAP / 2, 1, 0)
	return { row = row, a = first, b = second }
end

local function mark(c: Choice, second: boolean)
	c.a.BackgroundColor3 = if second then SLAB else GOLD
	c.b.BackgroundColor3 = if second then GOLD else SLAB
	c.a.BackgroundTransparency = if second then 0.35 else 0
	c.b.BackgroundTransparency = if second then 0 else 0.35
end

function SettingsView.new(callbacks: Callbacks): SettingsView
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeNastaveni"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20 -- nad panelem, nápisem konce partie i albem
	gui.Enabled = true

	-- Tlačítko: kolo vlevo, popisek vpravo. Vkládá se do místa v BoardFlat nebo AlbumView.
	local button = Instance.new("TextButton")
	button.Name = "Nastaveni"
	button.BackgroundColor3 = SLAB
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	button.Size = UDim2.fromScale(1, 1)
	corner(button, UDim.new(0, 14))
	local icon = gear(button)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 8, 0.5, 0)
	icon.Size = UDim2.new(1, 0, 1, -14)
	local caption = Instance.new("TextLabel")
	caption.Name = "Popisek"
	caption.BackgroundTransparency = 1
	caption.FontFace = FONT_BIG
	caption.TextColor3 = INK
	caption.TextScaled = true
	caption.Text = Texts.SETTINGS
	caption.AnchorPoint = Vector2.new(1, 0.5)
	caption.Position = UDim2.new(1, -8, 0.5, 0)
	caption.Size = UDim2.new(1, -50, 0.62, 0)
	sizeLimit(caption, 22, 10)
	caption.Parent = button

	-- Pozadí přes celou obrazovku: pohltí klepnutí, aby nešla do hry, a zavře okno.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Pozadi"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.55
	backdrop.BorderSizePixel = 0
	backdrop.Position = UDim2.fromOffset(-BLEED, -BLEED)
	backdrop.Size = UDim2.new(1, 2 * BLEED, 1, 2 * BLEED)
	backdrop.Visible = false
	backdrop.Parent = gui

	local window = Instance.new("TextButton")
	-- TextButton, aby klepnutí do okna mimo tlačítka nepropadlo na pozadí a okno nezavřelo.
	window.Name = "Okno"
	window.AutoButtonColor = false
	window.Text = ""
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.BackgroundColor3 = PANEL
	window.BackgroundTransparency = 0.03
	window.BorderSizePixel = 0
	window.Visible = false
	window.Parent = gui
	corner(window, UDim.new(0, 18))

	local title = Instance.new("TextLabel")
	title.Name = "Nadpis"
	title.BackgroundTransparency = 1
	title.FontFace = FONT_BIG
	title.TextColor3 = WHITE
	title.TextScaled = true
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = Texts.SETTINGS
	title.Position = UDim2.fromOffset(PAD, PAD + 6)
	title.Size = UDim2.new(1, -2 * PAD - HEADER_H - GAP, 0, HEADER_H - 12)
	sizeLimit(title, 26, 12)
	title.Parent = window

	local close = textButton(window, "Zavrit", "×")
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -PAD, 0, PAD)
	close.Size = UDim2.fromOffset(HEADER_H, HEADER_H)
	-- Křížek přes skoro celé tlačítko: znak × je v písmu malý.
	local closePad = close:FindFirstChildOfClass("UIPadding") :: UIPadding
	closePad.PaddingTop, closePad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 2)
	closePad.PaddingLeft, closePad.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
	local closeLimit = close:FindFirstChildOfClass("UITextSizeConstraint") :: UITextSizeConstraint
	closeLimit.MaxTextSize = 44

	local effects = choice(window, "Efekty", Texts.SETTINGS_EFFECTS, Texts.EFFECTS_ALL, Texts.EFFECTS_FEWER)
	local view = choice(window, "Zobrazeni", Texts.SETTINGS_VIEW, Texts.VIEW_GRID, Texts.VIEW_3D)

	local limit = Instance.new("TextLabel")
	limit.Name = "Limit"
	limit.BackgroundTransparency = 1
	limit.Font = FONT_TEXT
	limit.TextColor3 = GOLD
	limit.TextScaled = true
	limit.TextWrapped = true
	limit.Text = ""
	sizeLimit(limit, 20, 10)
	limit.Parent = window

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local self: Fields = {
		gui = gui,
		button = button,
		backdrop = backdrop,
		window = window,
		effects = effects,
		view = view,
		limit = limit,
		fewer = false,
		standard = false,
		touch = false,
		limitText = nil,
		callbacks = callbacks,
	}
	local settingsView = setmetatable(self, SettingsView)

	button.Activated:Connect(function()
		settingsView:setOpen(not window.Visible)
	end)
	backdrop.Activated:Connect(function()
		settingsView:setOpen(false)
	end)
	close.Activated:Connect(function()
		settingsView:setOpen(false)
	end)
	effects.a.Activated:Connect(function()
		if settingsView.fewer then
			callbacks.onEffects(false)
		end
	end)
	effects.b.Activated:Connect(function()
		if not settingsView.fewer then
			callbacks.onEffects(true)
		end
	end)
	view.a.Activated:Connect(function()
		if settingsView.standard then
			callbacks.onView(false)
		end
	end)
	view.b.Activated:Connect(function()
		if not settingsView.standard then
			callbacks.onView(true)
		end
	end)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		settingsView:_layout()
	end)
	settingsView:_render()
	settingsView:_layout()
	return settingsView
end

-- Rozvržení okna podle obrazovky: vejde se na telefon 667 × 331 na šířku i na výšku.
function SettingsView._layout(self: SettingsView)
	local abs = self.gui.AbsoluteSize
	if abs.X <= 0 or abs.Y <= 0 then
		return
	end
	local hasLimit = self.limitText ~= nil and self.limitText ~= ""
	local w = math.min(WINDOW_W, abs.X - 2 * MARGIN)
	local y = PAD + HEADER_H + GAP
	self.effects.row.Position = UDim2.fromOffset(PAD, y)
	self.effects.row.Size = UDim2.new(1, -2 * PAD, 0, ROW_H)
	y += ROW_H + GAP
	self.view.row.Visible = self.touch
	if self.touch then
		self.view.row.Position = UDim2.fromOffset(PAD, y)
		self.view.row.Size = UDim2.new(1, -2 * PAD, 0, ROW_H)
		y += ROW_H + GAP
	end
	self.limit.Visible = hasLimit
	if hasLimit then
		self.limit.Position = UDim2.fromOffset(PAD, y)
		self.limit.Size = UDim2.new(1, -2 * PAD, 0, LIMIT_H)
		y += LIMIT_H + GAP
	end
	local h = math.min(y - GAP + PAD, abs.Y - 2 * MARGIN)
	self.window.Size = UDim2.fromOffset(w, h)
end

function SettingsView._render(self: SettingsView)
	mark(self.effects, self.fewer)
	mark(self.view, self.standard)
	self.limit.Text = self.limitText or ""
end

-- Kam vložit tlačítko (místo v BoardFlat nebo AlbumView). nil: tlačítko schovat.
function SettingsView.setSlot(self: SettingsView, slot: Instance?)
	self.button.Parent = slot
	self.button.Visible = slot ~= nil
end

function SettingsView.setValues(self: SettingsView, fewer: boolean, standard: boolean)
	self.fewer = fewer
	self.standard = standard
	self:_render()
end

-- Dotykové zařízení: ukázat volbu Zobrazení.
function SettingsView.setTouch(self: SettingsView, touch: boolean)
	if self.touch ~= touch then
		self.touch = touch
		self:_layout()
	end
end

-- Odpočet rozmísťování nebo upozornění na tah, ať okno zakryje cokoli. nil: nic.
function SettingsView.setLimit(self: SettingsView, text: string?)
	if self.limitText ~= text then
		local relayout = (self.limitText == nil or self.limitText == "") ~= (text == nil or text == "")
		self.limitText = text
		self:_render()
		if relayout then
			self:_layout()
		end
	end
end

function SettingsView.isOpen(self: SettingsView): boolean
	return self.window.Visible
end

function SettingsView.setOpen(self: SettingsView, open: boolean)
	if self.window.Visible == open then
		return
	end
	self.window.Visible = open
	self.backdrop.Visible = open
	self:_layout()
	self.callbacks.onOpen(open)
end

return SettingsView
