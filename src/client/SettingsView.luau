--!strict
-- Tlačítko Nastavení (ozubené kolo z prvků rozhraní a popisek) a okno s volbami Efekty a Zobrazení.
-- Tlačítko se vkládá do místa, které připraví BoardFlat (u stolu) nebo AlbumView (mimo stůl).
-- Okno nepropustí klepnutí do hry, klepnutí mimo okno ho zavře. Zvuk tu není, řídí ho nabídka Robloxu.
local Players = game:GetService("Players")

local Texts = require(script.Parent.Texts)
local UiTheme = require(script.Parent.UiTheme)

local C = UiTheme.COLORS

-- Rozměry okna v bodech (vzhled, ne herní pravidla).
local WINDOW_W = 380 -- největší šířka okna
local MARGIN = 12 -- okraj okna od kraje obrazovky
local PAD = 14 -- vnitřní okraj okna
local HEADER_H = 44 -- nadpis a křížek (dotyková plocha aspoň 44)
local ROW_H = 52 -- řádek volby (tlačítka aspoň 44)
local LIMIT_H = 40 -- řádek s odpočtem nebo upozorněním na tah
local GAP = 12 -- mezi volbami je místo pro bílý rámeček vybrané
local ICON_SIZE = 64 -- mimo stůl: velká ikona s popiskem pod ní
local ICON_SIZE_PHONE = 52
local ICON_CAPTION = 18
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
	icon: boolean, -- mimo stůl: velká ikona s popiskem pod ní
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

local function textButton(parent: Instance, name: string, text: string, kind: string): TextButton
	return UiTheme.button(parent, name, text, kind, 22)
end

-- Ozubené kolo: bílé tělo, čtyři příčky (osm zubů) a tmavý otvor uprostřed.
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
		tooth.BackgroundColor3 = C.gear
		tooth.BorderSizePixel = 0
		tooth.Parent = box
		corner(tooth, UDim.new(0.2, 0))
	end
	local body = Instance.new("Frame")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromScale(0.74, 0.74)
	body.BackgroundColor3 = C.gear
	body.BorderSizePixel = 0
	body.Parent = box
	corner(body, UDim.new(0.5, 0))
	local hole = Instance.new("Frame")
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.Position = UDim2.fromScale(0.5, 0.5)
	hole.Size = UDim2.fromScale(0.34, 0.34)
	hole.BackgroundColor3 = C.outline
	hole.BorderSizePixel = 0
	hole.ZIndex = 2
	hole.Parent = box
	corner(hole, UDim.new(0.5, 0))
	return box
end

-- Řádek volby: popisek vlevo, dvě tlačítka vpravo, zvolené zlaté.
local function choice(parent: Instance, name: string, title: string, a: string, b: string): Choice
	-- Skupina: tmavší zaoblený rámeček se žlutým názvem vlevo a dvěma volbami vpravo.
	local row = Instance.new("Frame")
	row.Name = name
	row.Parent = parent
	UiTheme.section(row)
	local label = UiTheme.label(row, "Popisek", 22)
	UiTheme.groupLabel(label)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = title
	label.Position = UDim2.new(0, 10, 0.2, 0)
	label.Size = UDim2.new(0.34, -10, 0.6, 0)
	local first = textButton(row, "A", a, "idle")
	first.Position = UDim2.new(0.36, 0, 0, 8)
	first.Size = UDim2.new(0.32, -GAP / 2 - 4, 1, -16)
	local second = textButton(row, "B", b, "idle")
	second.Position = UDim2.new(0.68, GAP / 2 - 4, 0, 8)
	second.Size = UDim2.new(0.32, -GAP / 2 - 4, 1, -16)
	return { row = row, a = first, b = second }
end

-- Vybraná volba má svou barvu a bílý rámeček, nevybraná je šedá.
local function mark(c: Choice, second: boolean, kind: string)
	UiTheme.setKind(c.a, if second then "idle" else kind)
	UiTheme.setKind(c.b, if second then kind else "idle")
	UiTheme.setSelected(c.a, not second)
	UiTheme.setSelected(c.b, second)
end

function SettingsView.new(callbacks: Callbacks): SettingsView
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeNastaveni"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20 -- nad panelem, nápisem konce partie i albem
	gui.Enabled = true

	-- Tlačítko: u stolu kolo vlevo a popisek vpravo, mimo stůl velká ikona s popiskem pod ní
	-- (setSlot s icon). Vkládá se do místa v BoardFlat nebo AlbumView.
	local button = UiTheme.button(nil, "Nastaveni", Texts.SETTINGS, "helper", 22)
	button.Size = UDim2.fromScale(1, 1)
	gear(button)

	-- Pozadí přes celou obrazovku: pohltí klepnutí, aby nešla do hry, a zavře okno.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Pozadi"
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	UiTheme.backdrop(backdrop, 0.55)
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
	window.Visible = false
	window.Parent = gui
	corner(window, UDim.new(0, 18))
	UiTheme.window(window)
	-- Velký nadpis přes horní okraj okna.
	UiTheme.title(window, Texts.SETTINGS)

	local close = textButton(window, "Zavrit", "×", "exit")
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -PAD, 0, PAD)
	close.Size = UDim2.fromOffset(HEADER_H, HEADER_H)
	-- Křížek přes skoro celé tlačítko: znak × je v písmu malý.
	local closeCaption = UiTheme.caption(close)
	local closePad = closeCaption:FindFirstChildOfClass("UIPadding") :: UIPadding
	closePad.PaddingTop, closePad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 2)
	closePad.PaddingLeft, closePad.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
	local closeLimit = closeCaption:FindFirstChildOfClass("UITextSizeConstraint") :: UITextSizeConstraint
	closeLimit.MaxTextSize = 40

	local effects = choice(window, "Efekty", Texts.SETTINGS_EFFECTS, Texts.EFFECTS_ALL, Texts.EFFECTS_FEWER)
	local view = choice(window, "Zobrazeni", Texts.SETTINGS_VIEW, Texts.VIEW_GRID, Texts.VIEW_3D)

	local limit = UiTheme.label(window, "Limit", 20, true)
	UiTheme.groupLabel(limit)
	limit.Text = ""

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
		icon = false,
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
	settingsView:_layoutButton()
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

-- Tlačítko u stolu: kolo vlevo, popisek vpravo. Mimo stůl: kolo uprostřed, popisek pod tlačítkem.
function SettingsView._layoutButton(self: SettingsView)
	local icon = self.button:FindFirstChild("Kolo") :: Frame
	local caption = UiTheme.caption(self.button)
	if self.icon then
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromScale(0.62, 0.62)
		caption.AnchorPoint = Vector2.new(0.5, 0)
		caption.Position = UDim2.new(0.5, 0, 1, 0)
		caption.Size = UDim2.new(1, 40, 0, ICON_CAPTION + 8)
	else
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 8, 0.5, 0)
		icon.Size = UDim2.new(1, 0, 1, -14)
		caption.AnchorPoint = Vector2.new(1, 0.5)
		caption.Position = UDim2.new(1, -4, 0.5, 0)
		caption.Size = UDim2.new(1, -46, 1, 0)
	end
end

-- Velikost ikony mimo stůl (na telefonu menší).
function SettingsView.iconSize(phone: boolean): number
	return if phone then ICON_SIZE_PHONE else ICON_SIZE
end

function SettingsView._render(self: SettingsView)
	mark(self.effects, self.fewer, "main")
	mark(self.view, self.standard, "helper")
	self.limit.Text = self.limitText or ""
end

-- Kam vložit tlačítko (místo v BoardFlat nebo AlbumView). nil: tlačítko schovat.
-- icon: mimo stůl velká ikona s popiskem pod ní.
function SettingsView.setSlot(self: SettingsView, slot: Instance?, icon: boolean?)
	self.button.Parent = slot
	self.button.Visible = slot ~= nil
	if (icon == true) ~= self.icon then
		self.icon = icon == true
		self:_layoutButton()
	end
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
