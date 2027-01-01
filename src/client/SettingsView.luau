--!strict
-- Tlačítko Nastavení (šedý čtverec s ozubeným kolem, bez nápisu) a okno s volbami Jazyk, Efekty a Zobrazení.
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
local ROW_H = 52 -- řádek volby
local ROW_MIN = 40 -- nejnižší řádek, když se okno nevejde na výšku (telefon na šířku)
local LIMIT_H = 40 -- řádek s odpočtem nebo upozorněním na tah
local GAP_MIN = 6 -- mezera mezi řádky, když se okno s řádky ROW_MIN jinak nevejde (telefon na šířku)
local GAP = 12 -- mezi volbami je místo pro bílý rámeček vybrané
local BLEED = 200 -- pozadí přesahuje do bezpečné oblasti (výřez telefonu)

export type Callbacks = {
	onEffects: (fewer: boolean) -> (),
	onView: (standard: boolean) -> (), -- true: 3D stůl, false: Mřížka
	onLanguage: (code: string) -> (), -- „cs“ nebo „en“
	onMusic: (on: boolean) -> (), -- hudba zapnutá, nebo vypnutá
	onTutorial: () -> (), -- Ukázat, jak se hraje: tutoriál znovu od začátku (tutorial)
	onOpen: (open: boolean) -> (),
}

type Choice = { row: Frame, a: TextButton, b: TextButton }

type Fields = {
	gui: ScreenGui,
	button: TextButton,
	backdrop: TextButton,
	window: TextButton,
	language: Choice,
	effects: Choice,
	music: Choice,
	view: Choice,
	title: TextLabel,
	tutorial: TextButton,
	limit: TextLabel,
	fewer: boolean,
	standard: boolean,
	musicOn: boolean,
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
	gui.AutoLocalize = false -- texty překládá hra sama (Texts), ne Roblox

	-- Tlačítko: šedý čtverec jen s ozubeným kolem (zavedená ikona, název je v nadpisu okna).
	-- Vkládá se do místa v BoardFlat nebo AlbumView, obě ho dávají vpravo nahoru (HudLayout).
	local button = UiTheme.button(nil, "Nastaveni", "", "idle", 22)
	button.Size = UDim2.fromScale(1, 1)
	local wheel = gear(button)
	wheel.AnchorPoint = Vector2.new(0.5, 0.5)
	wheel.Position = UDim2.fromScale(0.5, 0.5)
	wheel.Size = UDim2.fromScale(0.62, 0.62)
	UiTheme.caption(button).Visible = false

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
	local title = UiTheme.title(window, Texts.SETTINGS)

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

	-- Ukázat, jak se hraje: v záhlaví vlevo od křížku.
	local tutorial = textButton(window, "Tutorial", Texts.TUT_AGAIN, "helper")
	tutorial.AnchorPoint = Vector2.new(1, 0)
	-- O kousek níž než křížek, ať se nedotkne nadpisu přes horní okraj; spodní hrana sedí s křížkem.
	tutorial.Position = UDim2.new(1, -PAD - HEADER_H - 8, 0, PAD + 6)
	tutorial.Size = UDim2.new(0.55, -HEADER_H, 0, HEADER_H - 6)

	-- Názvy jazyků jsou v obou jazycích stejné, každý ve svém jazyce.
	local language = choice(window, "Jazyk", Texts.SETTINGS_LANGUAGE, Texts.LANGUAGE_NAMES.cs, Texts.LANGUAGE_NAMES.en)
	local effects = choice(window, "Efekty", Texts.SETTINGS_EFFECTS, Texts.EFFECTS_ALL, Texts.EFFECTS_FEWER)
	local music = choice(window, "Hudba", Texts.SETTINGS_MUSIC, Texts.MUSIC_ON, Texts.MUSIC_OFF)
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
		language = language,
		effects = effects,
		music = music,
		view = view,
		title = title,
		tutorial = tutorial,
		limit = limit,
		fewer = false,
		standard = false,
		musicOn = true,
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
	tutorial.Activated:Connect(function()
		callbacks.onTutorial()
	end)
	language.a.Activated:Connect(function()
		if Texts.language() ~= "cs" then
			callbacks.onLanguage("cs")
		end
	end)
	language.b.Activated:Connect(function()
		if Texts.language() ~= "en" then
			callbacks.onLanguage("en")
		end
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
	music.a.Activated:Connect(function()
		if not settingsView.musicOn then
			callbacks.onMusic(true)
		end
	end)
	music.b.Activated:Connect(function()
		if settingsView.musicOn then
			callbacks.onMusic(false)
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
	local rows = { self.language, self.effects, self.music }
	if self.touch then
		table.insert(rows, self.view)
	end
	self.view.row.Visible = self.touch
	-- Řádky se sníží, když se okno nevejde (telefon na šířku), ale ne pod ROW_MIN.
	-- Když ani to nestačí, zúží se mezery mezi řádky na GAP_MIN.
	local lines = #rows + (if hasLimit then 1 else 0)
	local function fixedFor(gap: number): number
		return PAD + HEADER_H + gap + lines * gap + (if hasLimit then LIMIT_H else 0) - gap + PAD
	end
	local room = abs.Y - 2 * MARGIN
	local gap = GAP
	if room - fixedFor(GAP) < #rows * ROW_MIN then
		gap = math.clamp(math.floor((room - #rows * ROW_MIN - PAD - HEADER_H - (if hasLimit then LIMIT_H else 0) - PAD) / lines), GAP_MIN, GAP)
	end
	local rowH = math.clamp(math.floor((room - fixedFor(gap)) / #rows), ROW_MIN, ROW_H)
	local y = PAD + HEADER_H + gap
	for _, c in rows do
		c.row.Position = UDim2.fromOffset(PAD, y)
		c.row.Size = UDim2.new(1, -2 * PAD, 0, rowH)
		y += rowH + gap
	end
	self.limit.Visible = hasLimit
	if hasLimit then
		self.limit.Position = UDim2.fromOffset(PAD, y)
		self.limit.Size = UDim2.new(1, -2 * PAD, 0, LIMIT_H)
		y += LIMIT_H + gap
	end
	local h = math.min(y - gap + PAD, room)
	self.window.Size = UDim2.fromOffset(w, h)
end

function SettingsView._render(self: SettingsView)
	mark(self.language, Texts.language() == "en", "main")
	mark(self.effects, self.fewer, "main")
	mark(self.music, not self.musicOn, "main")
	mark(self.view, self.standard, "helper")
	self.limit.Text = self.limitText or ""
end

-- Po změně jazyka: všechny popisky znovu.
function SettingsView.relabel(self: SettingsView)
	self.title.Text = Texts.SETTINGS
	UiTheme.setText(self.tutorial, Texts.TUT_AGAIN)
	local function set(c: Choice, title: string, a: string, b: string)
		(c.row:FindFirstChild("Popisek") :: TextLabel).Text = title
		UiTheme.setText(c.a, a)
		UiTheme.setText(c.b, b)
	end
	set(self.language, Texts.SETTINGS_LANGUAGE, Texts.LANGUAGE_NAMES.cs, Texts.LANGUAGE_NAMES.en)
	set(self.effects, Texts.SETTINGS_EFFECTS, Texts.EFFECTS_ALL, Texts.EFFECTS_FEWER)
	set(self.music, Texts.SETTINGS_MUSIC, Texts.MUSIC_ON, Texts.MUSIC_OFF)
	set(self.view, Texts.SETTINGS_VIEW, Texts.VIEW_GRID, Texts.VIEW_3D)
	self:_render()
end

-- Kam vložit tlačítko (místo v BoardFlat nebo AlbumView). nil: tlačítko schovat.
function SettingsView.setSlot(self: SettingsView, slot: Instance?)
	self.button.Parent = slot
	self.button.Visible = slot ~= nil
end

function SettingsView.setValues(self: SettingsView, fewer: boolean, standard: boolean, musicOn: boolean)
	self.fewer = fewer
	self.standard = standard
	self.musicOn = musicOn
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
