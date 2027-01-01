--!strict
-- Plochá mřížka na telefonu a panel s příkladem, místem pro zprávu, ovládáním a tlačítkem Odejít.
-- Jen vykresluje stav z BoardModel. Všechny objekty vzniknou v new(), render() mění jen vlastnosti.
--
-- Mřížka má 11 × 11 buněk: první řádek jsou čísla sloupců, první sloupec čísla řádků.
-- Buňky a pruhy jsou umístěné v poměru (1/11), takže při otočení telefonu se mění jen velikost desky.
-- Režim mřížky: "enemy" moře soupeře (míření), "own" vlastní moře (rozmístění), "hidden" schovaná (je vidět 3D stůl).
--
-- Panel má tři části pod sebou: příklady, info (zpráva nebo nápověda) a akce (klávesnice, tlačítka).
-- Info a akce plní MatchPanel. Na počítači jsou akce vpravo dole, na telefonu pod info.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardModel = require(script.Parent.BoardModel)
local Texts = require(script.Parent.Texts)
local UiTheme = require(script.Parent.UiTheme)
local HudLayout = require(script.Parent.HudLayout)
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local SeaTheme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SeaTheme"))

-- Barvy moře a lodí (barvy rozhraní jsou v UiTheme).
local INK = Color3.fromHex("0b2f3f") -- čísla na okraji desky, než je přebarví SeaTheme
local SUN = Color3.fromHex("ffd23f")
local WHITE = Color3.new(1, 1, 1)
-- Barvy moře jsou v SeaTheme, stejné jako na 3D stole. Vlastní loď je na 3D stole model,
-- tady vyplněný čtverec v barvě lodí.
local SHIP = Color3.fromHex("5b2a86")
local PREVIEW_TRANSPARENCY = 0.45 -- náhled lodě před položením
-- Poslední výstřely jako ve výpisu: hráč žlutě, soupeř fialově.
local PURPLE = Color3.fromHex("b48cff")
local CONFIRM_WIDTH = 340 -- otázka na odchod: největší šířka
local CONFIRM_HEIGHT = 170

local FONT_BIG = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
local FONT_NUM = Enum.Font.GothamBlack

-- Rozměry rozvržení v bodech (vzhled, ne herní pravidla).
local TILE_SCALE = 0.86 -- políčko v buňce, zbytek je mezera; klepnutí do mezery patří buňce
local LINE_PX = 1 -- tloušťka linek mřížky v bodech
local MIN_PANEL_SIDE = 300 -- telefon na šířku: nejmenší šířka panelu vpravo (klávesnice 7 kláves po 40 bodech)
local MIN_INFO = 48 -- nejmenší výška info na telefonu
local DESKTOP_MARGIN = 16
local DESKTOP_PANEL_WIDTH = 340
local DESKTOP_ACTIONS_WIDTH = 380
local GAP = 6
local BACKDROP_BLEED = 200 -- telefon: o kolik pozadí přesahuje okraj ScreenGui do bezpečné oblasti
local TEXT = Config.CELL_TEXT
local TEXT_MAX = TEXT.flatMax -- největší písmo čísla v políčku, se zesvětlením roste
local TEXT_GROW = TEXT.flatGrow -- o kolik bodů roste písmo s každým stupněm zesvětlení

export type Mode = "enemy" | "own" | "hidden"

export type Callbacks = {
	onTap: (row: number, col: number) -> (),
	onFlip: (flip: boolean) -> (),
	onLeave: () -> (),
}

type Cell = {
	button: TextButton,
	halo: Frame, -- obrys políčka u posledního výstřelu
	haloStroke: UIStroke,
	tile: Frame, -- zaoblený čtverec s výplní podle stavu
	stroke: UIStroke, -- obrys čtverce (vlastní loď na radaru)
	rings: { UIStroke }, -- dva kruhy na vodě
	shade: Frame, -- ztlumení mimo zamířený obdélník a u křížků
	label: TextLabel,
	labelSize: UITextSizeConstraint,
	glow: Frame, -- lehký stůl: zesvětlení vody podle dosahu čísla
	follow: UIStroke, -- lehký stůl: obrys, kde může loď pokračovat
	preview: Frame, -- průhledná loď před položením (náhled)
	signature: string, -- poslední vzhled, mění se jen rozdíly
}

type Fields = {
	gui: ScreenGui,
	board: Frame,
	grid: Frame,
	water: Frame, -- hladina pod políčky
	waterGradient: UIGradient,
	lines: { Frame },
	theme: SeaTheme.Theme,
	rowBand: Frame,
	colBand: Frame,
	rect: Frame, -- lehký stůl: obrys obdélníku od rohu k zamířenému políčku
	rectStroke: UIStroke,
	rowLabels: { TextLabel },
	colLabels: { TextLabel },
	cells: { { Cell } },
	panel: Frame,
	eqBox: Frame,
	eqButtons: { TextButton },
	eqConstraints: { UITextSizeConstraint },
	info: Frame, -- místo pro zprávu a nápovědu (plní MatchPanel)
	actions: Frame, -- místo pro ovládání (plní MatchPanel)
	actionsHeight: number,
	infoHeight: number, -- potřebná výška info (na telefonu nejvýš zbytek panelu)
	infoMax: number, -- největší výška info na počítači (zpráva a dva výstřely)
	free: { x0: number, y0: number, x1: number, y1: number }, -- volná plocha v bodech ScreenGui
	onFreeChanged: (() -> ())?,
	lastFree: { x0: number, y0: number, x1: number, y1: number }?, -- volná plocha se změnila (otočení telefonu): kamera znovu zarámuje desku
	leave: TextButton,
	settingsSlot: Frame, -- místo pro tlačítko Nastavení (vkládá ho SettingsView)
	backdrop: Frame, -- telefon: pevné pozadí pod panelem, ať pod ním neprosvítá stůl
	confirm: Frame, -- otázka „Opravdu odejít?“ přes celou obrazovku
	leaveConfirm: boolean, -- true během rozmísťování a souboje
	isPhone: boolean,
	mode: Mode,
	fresh: { enemy: { [string]: boolean }, own: { [string]: boolean } },
	freshSigs: { enemy: string, own: string },
	eqCount: number,
	eqReserve: number, -- telefon na výšku: na kolik příkladů panel drží místo (2 při souboji, jinak 0)
	eqHeight: number,
	connections: { RBXScriptConnection },
}

local BoardFlat = {}
BoardFlat.__index = BoardFlat

export type BoardFlat = typeof(setmetatable({} :: Fields, BoardFlat))

local function corner(parent: GuiObject, radius: UDim): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
	return c
end

local function sizeLimit(parent: GuiObject, max: number, min: number?): UITextSizeConstraint
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = min or 8
	c.Parent = parent
	return c
end

local function edgeLabel(parent: Frame, name: string, text: string, gridRow: number, gridCol: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale((gridCol + 0.5) / 11, (gridRow + 0.5) / 11)
	label.Size = UDim2.fromScale(0.75 / 11, 0.75 / 11)
	label.BackgroundTransparency = 1
	label.FontFace = FONT_BIG
	label.Text = text
	label.TextColor3 = INK
	label.TextScaled = true
	label.ZIndex = 3
	sizeLimit(label, 24)
	label.Parent = parent
	return label
end

local function band(parent: Frame, name: string): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = SUN
	f.BackgroundTransparency = 0.7 -- čísla na pruhu zůstanou čitelná, směr ukazuje žlutý okraj
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 1
	corner(f, UDim.new(0.3, 0))
	local edge = Instance.new("UIStroke")
	edge.Color = SUN
	edge.Thickness = 2
	edge.Parent = f
	f.Parent = parent
	return f
end

-- Barvy, které nezávisí na stavu políček: okraj, hladina, linky a čísla na okraji.
local function paintStatic(self: any)
	local t: SeaTheme.Theme = self.theme
	self.board.BackgroundColor3 = Color3.fromHex(t.edge)
	self.waterGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex(t.waterEdge)),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex(t.water)),
		ColorSequenceKeypoint.new(1, Color3.fromHex(t.waterEdge)),
	})
	for _, line in self.lines do
		line.BackgroundColor3 = Color3.fromHex(t.line)
		line.BackgroundTransparency = t.lineTransparency
	end
	for _, list in { self.rowLabels, self.colLabels } do
		for _, label in list do
			label.TextColor3 = Color3.fromHex(t.edgeText)
		end
	end
	self.rectStroke.Color = Color3.fromHex(t.goal)
	for _, line in self.cells do
		for _, cell in line do
			cell.signature = ""
		end
	end
end

function BoardFlat.new(callbacks: Callbacks): BoardFlat
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "BoardFlat"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- Pozadí panelu přesahuje bezpečnou oblast až k okraji displeje (BACKDROP_BLEED), proto se neořezává.
	gui.ClipToDeviceSafeArea = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 5

	-- Deska: okraj s čísly v barvě moře (SeaTheme.edge).
	local theme = SeaTheme.more
	local board = Instance.new("Frame")
	board.Name = "Board"
	board.BackgroundColor3 = Color3.fromHex(theme.edge)
	board.BorderSizePixel = 0
	board.Visible = false
	corner(board, UDim.new(0, 16))
	local shadow = Instance.new("UIStroke")
	shadow.Color = UiTheme.COLORS.outline
	shadow.Thickness = 2
	shadow.Transparency = 0.4
	shadow.Parent = board
	board.Parent = gui

	local grid = Instance.new("Frame")
	grid.Name = "Grid"
	grid.AnchorPoint = Vector2.new(0.5, 0.5)
	grid.Position = UDim2.fromScale(0.5, 0.5)
	grid.BackgroundTransparency = 1
	grid.Parent = board

	-- Hladina pod políčky s pomalu se posouvajícím přechodem, jako na 3D stole.
	local water = Instance.new("Frame")
	water.Name = "Water"
	water.Position = UDim2.fromScale(1 / 11, 1 / 11)
	water.Size = UDim2.fromScale(10 / 11, 10 / 11)
	water.BackgroundColor3 = WHITE
	water.BorderSizePixel = 0
	water.ZIndex = 0
	corner(water, UDim.new(0, 6))
	local waterGradient = Instance.new("UIGradient")
	waterGradient.Rotation = 35
	waterGradient.Offset = Vector2.new(-0.12, -0.12)
	waterGradient.Parent = water
	water.Parent = grid
	TweenService:Create(
		waterGradient,
		TweenInfo.new(Config.SEA_DRIFT_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Offset = Vector2.new(0.12, 0.12) }
	):Play()

	-- Linky mřížky.
	local lines: { Frame } = {}
	for i = 0, 10 do
		local v = Instance.new("Frame")
		v.Name = "LineV" .. i
		v.AnchorPoint = Vector2.new(0.5, 0)
		v.Position = UDim2.fromScale((1 + i) / 11, 1 / 11)
		v.Size = UDim2.new(0, LINE_PX, 10 / 11, 0)
		v.BorderSizePixel = 0
		v.ZIndex = 1
		v.Parent = grid
		table.insert(lines, v)
		local h = Instance.new("Frame")
		h.Name = "LineH" .. i
		h.AnchorPoint = Vector2.new(0, 0.5)
		h.Position = UDim2.fromScale(1 / 11, (1 + i) / 11)
		h.Size = UDim2.new(10 / 11, 0, 0, LINE_PX)
		h.BorderSizePixel = 0
		h.ZIndex = 1
		h.Parent = grid
		table.insert(lines, h)
	end

	-- Pruhy leží pod políčky, od čísla na okraji k zamířenému políčku.
	local rowBand = band(grid, "RowBand")
	local colBand = band(grid, "ColBand")
	local rect = Instance.new("Frame")
	rect.Name = "Rect"
	rect.BackgroundTransparency = 1
	rect.BorderSizePixel = 0
	rect.Visible = false
	rect.ZIndex = 6
	local rectStroke = Instance.new("UIStroke")
	rectStroke.Thickness = 2
	rectStroke.Parent = rect
	rect.Parent = grid

	local size = 10
	local rowLabels: { TextLabel } = {}
	local colLabels: { TextLabel } = {}
	for i = 1, size do
		colLabels[i] = edgeLabel(grid, "Col" .. i, tostring(i), 0, i)
		rowLabels[i] = edgeLabel(grid, "Row" .. i, tostring(i), i, 0)
	end

	local self: Fields = {
		gui = gui,
		board = board,
		grid = grid,
		water = water,
		waterGradient = waterGradient,
		lines = lines,
		theme = theme,
		rowBand = rowBand,
		colBand = colBand,
		rect = rect,
		rectStroke = rectStroke,
		rowLabels = rowLabels,
		colLabels = colLabels,
		cells = {},
		panel = nil :: any,
		eqBox = nil :: any,
		eqButtons = {},
		eqConstraints = {},
		info = nil :: any,
		actions = nil :: any,
		actionsHeight = 0,
		infoHeight = 72,
		infoMax = 72,
		free = { x0 = 0, y0 = 0, x1 = 1, y1 = 1 },
		lastFree = nil,
		onFreeChanged = nil,
		leave = nil :: any,
		settingsSlot = nil :: any,
		backdrop = nil :: any,
		confirm = nil :: any,
		leaveConfirm = false,
		isPhone = false,
		mode = "enemy",
		fresh = { enemy = {}, own = {} },
		freshSigs = { enemy = "", own = "" },
		eqCount = 0,
		eqReserve = 2,
		eqHeight = 56,
		connections = {},
	}

	for row = 1, size do
		local line: { Cell } = {}
		for col = 1, size do
			-- Tlačítko přes celou buňku bez mezer, aby klepnutí mezi kuličky padlo nejbližšímu políčku.
			local button = Instance.new("TextButton")
			button.Name = string.format("Cell_%d_%d", row, col)
			button.Position = UDim2.fromScale(col / 11, row / 11)
			button.Size = UDim2.fromScale(1 / 11, 1 / 11)
			button.BackgroundTransparency = 1
			button.AutoButtonColor = false
			button.Text = ""
			button.ZIndex = 2

			local halo = Instance.new("Frame")
			halo.Name = "Halo"
			halo.AnchorPoint = Vector2.new(0.5, 0.5)
			halo.Position = UDim2.fromScale(0.5, 0.5)
			halo.Size = UDim2.fromScale(Config.HALO_SIZE * TILE_SCALE, Config.HALO_SIZE * TILE_SCALE)
			-- Jen obrys: výplň by zakryla, jestli šlo o vodu, nebo o zásah.
			halo.BackgroundTransparency = 1
			halo.BorderSizePixel = 0
			halo.Visible = false
			halo.ZIndex = 5
			corner(halo, UDim.new(0.22, 0))
			local haloStroke = Instance.new("UIStroke")
			haloStroke.Color = SUN
			haloStroke.Thickness = 3
			haloStroke.Parent = halo
			halo.Parent = button

			local tile = Instance.new("Frame")
			tile.Name = "Tile"
			tile.AnchorPoint = Vector2.new(0.5, 0.5)
			tile.Position = UDim2.fromScale(0.5, 0.5)
			tile.Size = UDim2.fromScale(TILE_SCALE, TILE_SCALE)
			tile.BackgroundTransparency = 1
			tile.BorderSizePixel = 0
			tile.Active = false
			tile.ZIndex = 2
			corner(tile, UDim.new(0.18, 0))
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = 2
			stroke.Enabled = false
			stroke.Parent = tile
			tile.Parent = button

			-- Voda: dva kruhy v tmavém políčku.
			local rings: { UIStroke } = {}
			for i, scale in { 0.78, 0.42 } do
				local r = Instance.new("Frame")
				r.Name = "Ring" .. i
				r.AnchorPoint = Vector2.new(0.5, 0.5)
				r.Position = UDim2.fromScale(0.5, 0.5)
				r.Size = UDim2.fromScale(scale, scale)
				r.BackgroundTransparency = 1
				r.BorderSizePixel = 0
				r.ZIndex = 3
				corner(r, UDim.new(0.5, 0))
				local ring = Instance.new("UIStroke")
				ring.Thickness = 1.5
				ring.Enabled = false
				ring.Parent = r
				r.Parent = tile
				rings[i] = ring
			end

			local label = Instance.new("TextLabel")
			label.Name = "Text"
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.Size = UDim2.fromScale(0.86, TEXT.height)
			label.BackgroundTransparency = 1
			label.Font = FONT_NUM
			label.TextColor3 = WHITE
			label.TextScaled = true
			label.Text = ""
			label.Visible = false
			label.ZIndex = 4
			local labelSize = sizeLimit(label, TEXT_MAX, 6)
			label.Parent = tile

			local glow = Instance.new("Frame")
			glow.Name = "Glow"
			glow.Size = UDim2.fromScale(1, 1)
			glow.BorderSizePixel = 0
			glow.Visible = false
			glow.ZIndex = 3
			corner(glow, UDim.new(0.18, 0))
			glow.Parent = tile

			-- Obrys tam, kde může loď pokračovat, leží přes políčko jako obrys posledního výstřelu.
			local followFrame = Instance.new("Frame")
			followFrame.Name = "Follow"
			followFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			followFrame.Position = UDim2.fromScale(0.5, 0.5)
			followFrame.Size = UDim2.fromScale(TILE_SCALE, TILE_SCALE)
			followFrame.BackgroundTransparency = 1
			followFrame.BorderSizePixel = 0
			followFrame.ZIndex = 5
			corner(followFrame, UDim.new(0.22, 0))
			local follow = Instance.new("UIStroke")
			follow.Thickness = 3
			follow.Enabled = false
			follow.Parent = followFrame
			followFrame.Parent = button

			-- Náhled lodě: průhledný dílek nad políčkem, kam by klepnutí položilo loď.
			local preview = Instance.new("Frame")
			preview.Name = "Preview"
			preview.AnchorPoint = Vector2.new(0.5, 0.5)
			preview.Position = UDim2.fromScale(0.5, 0.5)
			preview.Size = UDim2.fromScale(TILE_SCALE, TILE_SCALE)
			preview.BorderSizePixel = 0
			preview.Visible = false
			preview.ZIndex = 6
			corner(preview, UDim.new(0.22, 0))
			preview.Parent = button

			local shade = Instance.new("Frame")
			shade.Name = "Shade"
			shade.Size = UDim2.fromScale(1, 1)
			shade.BorderSizePixel = 0
			shade.Visible = false
			shade.ZIndex = 4
			shade.Parent = button

			button.Parent = grid
			table.insert(
				self.connections,
				button.Activated:Connect(function()
					callbacks.onTap(row, col)
				end)
			)
			line[col] = {
				button = button,
				halo = halo,
				haloStroke = haloStroke,
				tile = tile,
				stroke = stroke,
				rings = rings,
				shade = shade,
				label = label,
				labelSize = labelSize,
				glow = glow,
				follow = follow,
				preview = preview,
				signature = "",
			}
		end
		self.cells[row] = line
	end
	paintStatic(self)

	-- Telefon: pevné pozadí pod panelem. 3D stůl pod ním by vypadal jako druhá mřížka.
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.BackgroundColor3 = UiTheme.COLORS.windowBottom
	backdrop.BorderSizePixel = 0
	backdrop.ZIndex = 0
	backdrop.Visible = false
	backdrop.Parent = gui
	self.backdrop = backdrop

	-- Panel s příkladem nebo výzvou.
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundTransparency = 1
	panel.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, GAP)
	list.Parent = panel
	self.panel = panel

	local eqBox = Instance.new("Frame")
	eqBox.Name = "Equations"
	eqBox.LayoutOrder = 1
	eqBox.Size = UDim2.new(1, 0, 0, 0)
	eqBox.BackgroundColor3 = UiTheme.COLORS.card
	eqBox.BorderSizePixel = 0
	eqBox.Visible = false
	corner(eqBox, UDim.new(0, 14))
	eqBox.Parent = panel
	self.eqBox = eqBox

	for i = 1, 2 do
		-- Příklad: ten, který svítí, žlutý s rámečkem, druhý šedý.
		local b = UiTheme.button(nil, "Equation" .. i, "", "idle", 40)
		b.Visible = false
		self.eqConstraints[i] = UiTheme.caption(b):FindFirstChild("Limit") :: UITextSizeConstraint
		b.Parent = eqBox
		self.eqButtons[i] = b
		local flip = i == 2
		table.insert(
			self.connections,
			b.Activated:Connect(function()
				-- Klepnutí na ten, který svítí, nic nemění.
				if b:GetAttribute("On") ~= true then
					callbacks.onFlip(flip)
				end
			end)
		)
	end

	-- Info: zpráva nebo nápověda. Akce: na telefonu v panelu, na počítači vpravo dole (viz _layout).
	local info = Instance.new("Frame")
	info.Name = "Info"
	info.LayoutOrder = 2
	info.BackgroundTransparency = 1
	info.Size = UDim2.new(1, 0, 0, MIN_INFO)
	info.Parent = panel
	self.info = info

	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 3
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.new(1, 0, 0, 0)
	actions.Parent = panel
	self.actions = actions

	local leave = UiTheme.button(nil, "Leave", Texts.LEAVE, "exit", 24)
	UiTheme.exitIcon(leave)
	leave.Parent = gui
	self.leave = leave

	-- Místo pro tlačítko Nastavení vpravo nahoře (HudLayout).
	local settingsSlot = Instance.new("Frame")
	settingsSlot.Name = "NastaveniMisto"
	settingsSlot.BackgroundTransparency = 1
	settingsSlot.Parent = gui
	self.settingsSlot = settingsSlot

	-- Otázka na odchod: ztmavená obrazovka, která pohltí klepnutí, a uprostřed okno se dvěma tlačítky.
	local confirm = Instance.new("TextButton")
	confirm.Name = "LeaveConfirm"
	confirm.Text = ""
	confirm.AutoButtonColor = false
	UiTheme.backdrop(confirm)
	confirm.Position = UDim2.fromOffset(-200, -200)
	confirm.Size = UDim2.new(1, 400, 1, 400)
	confirm.ZIndex = 20
	confirm.Visible = false
	confirm.Parent = gui
	self.confirm = confirm :: any

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(CONFIRM_WIDTH, CONFIRM_HEIGHT)
	box.ZIndex = 21
	corner(box, UDim.new(0, 18))
	UiTheme.window(box)
	local boxSize = Instance.new("UISizeConstraint")
	boxSize.MaxSize = Vector2.new(CONFIRM_WIDTH, CONFIRM_HEIGHT)
	boxSize.Parent = box
	box.Parent = confirm

	local question = UiTheme.label(box, "Question", 24, true)
	question.Position = UDim2.new(0, 16, 0, 14)
	question.Size = UDim2.new(1, -32, 0, 64)
	question.Text = Texts.LEAVE_CONFIRM
	question.ZIndex = 22

	local function confirmButton(name: string, text: string, kind: string, left: boolean): TextButton
		local b = UiTheme.button(nil, name, text, kind, 26)
		b.AnchorPoint = Vector2.new(if left then 0 else 1, 1)
		b.Position = UDim2.new(if left then 0 else 1, if left then 16 else -16, 1, -16)
		b.Size = UDim2.new(0.5, -24, 0, 60)
		UiTheme.setZIndex(b, 22)
		b.Parent = box
		return b
	end
	local yes = confirmButton("Yes", Texts.LEAVE_YES, "exit", true)
	local no = confirmButton("No", Texts.LEAVE_NO, "main", false)

	table.insert(
		self.connections,
		leave.Activated:Connect(function()
			if self.leaveConfirm then
				confirm.Visible = true
			else
				callbacks.onLeave()
			end
		end)
	)
	table.insert(
		self.connections,
		yes.Activated:Connect(function()
			confirm.Visible = false
			callbacks.onLeave()
		end)
	)
	table.insert(
		self.connections,
		no.Activated:Connect(function()
			confirm.Visible = false
		end)
	)

	local flat = setmetatable(self, BoardFlat)
	table.insert(
		self.connections,
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			flat:_layout()
		end)
	)
	table.insert(
		self.connections,
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
			flat:_layout()
		end)
	)

	gui.Parent = playerGui
	flat:_layout()
	return flat
end

-- Výška lišty Robloxu, která zasahuje do naší plochy shora (0, když lišta není).
function BoardFlat._topInset(self: BoardFlat): number
	-- TopbarInset se měří od horního okraje obrazovky, AbsolutePosition od místa pod lištou
	-- (u ScreenGui s DeviceSafeInsets je proto záporná). Obojí se převede na obrazovku.
	local inset = GuiService.TopbarInset
	local guiInset = GuiService:GetGuiInset()
	local screenTop = self.gui.AbsolutePosition.Y + guiInset.Y
	return math.max(0, inset.Max.Y - screenTop)
end

-- Pravý okraj volné části lišty Robloxu v bodech ScreenGui stolu (Nastavení leží v liště u něj).
function BoardFlat._barRight(self: BoardFlat): number
	local inset = GuiService.TopbarInset
	local left = self.gui.AbsolutePosition.X + GuiService:GetGuiInset().X
	return inset.Max.X - left
end

-- Výška, kterou si ovládání v části akce řekne (MatchPanel podle fáze partie).
function BoardFlat.setActionsHeight(self: BoardFlat, height: number)
	if self.actionsHeight ~= height then
		self.actionsHeight = height
		self:_layout()
	end
end

function BoardFlat.setInfoHeight(self: BoardFlat, height: number)
	if self.infoHeight ~= height then
		self.infoHeight = height
		self:_layout()
	end
end

function BoardFlat.setInfoMax(self: BoardFlat, height: number)
	self.infoMax = height
	self:_layout()
end

-- Část obrazovky, kterou nezakrývá panel, jako podíl 0..1. Do ní kamera zarámuje 3D desku.
function BoardFlat.freeRect(self: BoardFlat): { x0: number, y0: number, x1: number, y1: number }
	local camera = workspace.CurrentCamera
	local viewport = camera.ViewportSize
	local origin = self.gui.AbsolutePosition + GuiService:GetGuiInset()
	local f = self.free
	return {
		x0 = math.clamp((origin.X + f.x0) / viewport.X, 0, 1),
		y0 = math.clamp((origin.Y + f.y0) / viewport.Y, 0, 1),
		x1 = math.clamp((origin.X + f.x1) / viewport.X, 0, 1),
		y1 = math.clamp((origin.Y + f.y1) / viewport.Y, 0, 1),
	}
end

function BoardFlat.setMode(self: BoardFlat, mode: Mode)
	if self.mode ~= mode then
		self.mode = mode
		self:_layout()
	end
end

-- Šířka části akce v bodech (MatchPanel podle ní skládá klávesnici).
function BoardFlat.actionsWidth(self: BoardFlat): number
	return self.actions.AbsoluteSize.X
end

function BoardFlat._sizeEquations(self: BoardFlat)
	local n = self.eqCount
	local h = self.eqHeight
	for i, b in self.eqButtons do
		b.Position = UDim2.new(0, GAP, 0, GAP + (i - 1) * (h + GAP))
		b.Size = UDim2.new(1, -2 * GAP, 0, h)
		self.eqConstraints[i].MaxTextSize = math.floor(h * 0.6)
	end
	self.eqBox.Size = UDim2.new(1, 0, 0, if n > 0 then n * h + (n + 1) * GAP else 0)
end

-- Rozmístí desku, panel, akce a Odejít podle plochy ScreenGui (bezpečná oblast bez lišty Robloxu).
function BoardFlat._layout(self: BoardFlat)
	local abs = self.gui.AbsoluteSize
	local top = self:_topInset()
	local w, h = abs.X, abs.Y - top
	if w <= 0 or h <= 0 then
		return
	end
	local pad = Config.FLAT_PADDING
	local list = self.panel:FindFirstChildOfClass("UIListLayout")
	local actionsH = self.actionsHeight

	if self.isPhone then
		self.eqHeight = 36
		local eqSpace = if self.eqCount > 0 then self.eqCount * self.eqHeight + (self.eqCount + 1) * GAP + GAP else 0
		self.board.Visible = self.mode ~= "hidden"
		self.backdrop.Visible = true
		self.actions.Parent = self.panel
		self.actions.AnchorPoint = Vector2.zero
		self.actions.Size = UDim2.new(1, 0, 0, actionsH)
		local panelH
		if w >= h then
			-- Na šířku: mřížka vlevo přes celou výšku, panel vpravo. Při schované mřížce je vlevo vidět 3D stůl.
			-- Odejít a Nastavení v řádku nahoře nad panelem (HudLayout), mřížka i panel stejně velké.
			local r = HudLayout.phone({ w = w, h = h, top = top, pad = pad, minPanelSide = MIN_PANEL_SIDE, need = 0 })
			local side = r.board.w
			self.board.Position = UDim2.fromOffset(r.board.x, r.board.y)
			self.board.Size = UDim2.fromOffset(side, side)
			local x = r.panel.x
			panelH = r.panel.h
			-- U stolu je skok vypnutý a tlačítko Robloxu pro skok schované, panel jde přes celou šířku.
			self.panel.Position = UDim2.fromOffset(x, r.panel.y)
			self.panel.Size = UDim2.fromOffset(r.panel.w, panelH)
			-- Přesah přes bezpečnou oblast (výřez, spodní lišta iPhonu), kam ScreenGui nesahá.
			self.backdrop.Position = UDim2.fromOffset(x - pad, -BACKDROP_BLEED)
			self.backdrop.Size = UDim2.new(0, w - x + pad + BACKDROP_BLEED, 1, 2 * BACKDROP_BLEED)
			self:_placeRow(r.leave, r.settings)
			self.free = { x0 = 0, y0 = top, x1 = pad + side, y1 = top + h }
		else
			-- Na výšku: mřížka nahoře přes šířku, panel pod ní. Panel potřebuje místo na dva příklady, info a akce.
			-- Místo na příklady jen tam, kde se můžou ukázat, ať mřížka zbytečně nezmenší.
			local reserve = math.max(self.eqReserve, self.eqCount)
			local eqReserveH = if reserve > 0 then reserve * self.eqHeight + (reserve + 1) * GAP + GAP else 0
			local need = eqReserveH + MIN_INFO + GAP + actionsH
			-- Odejít a Nastavení v řádku nahoře nad mřížkou (HudLayout), mřížka i panel stejně velké.
			local r = HudLayout.phone({ w = w, h = h, top = top, pad = pad, minPanelSide = MIN_PANEL_SIDE, need = need })
			local side = r.board.w
			self.board.Position = UDim2.fromOffset(r.board.x, r.board.y)
			self.board.Size = UDim2.fromOffset(side, side)
			local y = r.panel.y
			panelH = r.panel.h
			self.panel.Position = UDim2.fromOffset(r.panel.x, y)
			self.panel.Size = UDim2.fromOffset(r.panel.w, panelH)
			-- Přesah přes bezpečnou oblast dole (lišta iPhonu), kam ScreenGui nesahá.
			self.backdrop.Position = UDim2.fromOffset(-BACKDROP_BLEED, y - pad / 2)
			self.backdrop.Size = UDim2.new(1, 2 * BACKDROP_BLEED, 0, top + h - y + pad / 2 + BACKDROP_BLEED)
			self:_placeRow(r.leave, r.settings)
			self.free = { x0 = 0, y0 = r.board.y, x1 = w, y1 = y - pad }
		end
		-- Mřížka uvnitř desky s okrajem FLAT_PADDING.
		self.grid.Size = UDim2.new(1, -2 * pad, 1, -2 * pad)
		-- Info jen tak vysoké, jak potřebuje zpráva, nejvýš do zbytku panelu. Panel drží dole u palce.
		local infoH = math.clamp(self.infoHeight, MIN_INFO, math.max(MIN_INFO, panelH - eqSpace - actionsH - GAP))
		self.info.Size = UDim2.new(1, 0, 0, infoH)
		if list then
			list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	else
		-- Počítač: příklad a info vlevo dole, akce vpravo dole, Odejít vlevo nahoře pod lištou.
		self.eqHeight = 56
		local eqSpace = if self.eqCount > 0 then self.eqCount * self.eqHeight + (self.eqCount + 1) * GAP + GAP else 0
		self.board.Visible = false
		self.backdrop.Visible = false
		local pw = math.min(DESKTOP_PANEL_WIDTH, w / 2 - DESKTOP_MARGIN)
		local ph = eqSpace + self.infoHeight
		self.panel.Position = UDim2.fromOffset(DESKTOP_MARGIN, top + h - DESKTOP_MARGIN - ph)
		self.panel.Size = UDim2.fromOffset(pw, ph)
		self.info.Size = UDim2.new(1, 0, 0, self.infoHeight)
		self.actions.Parent = self.gui
		self.actions.AnchorPoint = Vector2.new(1, 1)
		self.actions.Position = UDim2.fromOffset(w - DESKTOP_MARGIN, top + h - DESKTOP_MARGIN)
		self.actions.Size = UDim2.fromOffset(math.min(DESKTOP_ACTIONS_WIDTH, w / 2 - DESKTOP_MARGIN), actionsH)
		-- Odejít vlevo nahoře, Nastavení vpravo nahoře (HudLayout).
		local r = HudLayout.desktop(w, top, self:_barRight())
		self:_placeRow(r.leave, r.settings)
		-- Volno nad nejvyšším možným panelem (dva příklady, zpráva a dva výstřely), ať se kamera nehýbe při míření.
		local reserve = 2 * self.eqHeight + 4 * GAP + self.infoMax
		self.free = { x0 = 0, y0 = top + 58, x1 = w, y1 = top + h - DESKTOP_MARGIN - reserve - GAP }
		if list then
			list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	end
	self:_sizeEquations()
	-- Po otočení telefonu přijde nová velikost ScreenGui až po změně okna kamery.
	-- Kamera proto musí desku zarámovat znovu, jinak použije volnou plochu z minulé polohy.
	local f, last = self.free, self.lastFree
	if not last or last.x0 ~= f.x0 or last.y0 ~= f.y0 or last.x1 ~= f.x1 or last.y1 ~= f.y1 then
		self.lastFree = table.clone(f)
		if last and self.onFreeChanged then
			task.defer(self.onFreeChanged)
		end
	end
end

-- Odejít a Nastavení podle HudLayout (body v ScreenGui stolu).
function BoardFlat._placeRow(self: BoardFlat, leave: HudLayout.Rect, settings: HudLayout.Rect)
	self.leave.AnchorPoint = Vector2.zero
	self.leave.Position = UDim2.fromOffset(leave.x, leave.y)
	self.leave.Size = UDim2.fromOffset(leave.w, leave.h)
	self.settingsSlot.AnchorPoint = Vector2.zero
	self.settingsSlot.Position = UDim2.fromOffset(settings.x, settings.y)
	self.settingsSlot.Size = UDim2.fromOffset(settings.w, settings.h)
end

-- Odejít vlevo nahoře jen při rozmísťování a souboji. Před startem a po konci je v akcích (MatchPanel).
function BoardFlat.setLeaveCorner(self: BoardFlat, visible: boolean)
	self.leave.Visible = visible
end

-- Má se Odejít nejdřív zeptat? Otevřená otázka zůstane, i když partie mezitím skončí.
-- Po změně jazyka: Odejít a otázka na odchod.
function BoardFlat.relabel(self: BoardFlat)
	UiTheme.setText(self.leave, Texts.LEAVE)
	local box = (self.confirm :: any):FindFirstChild("Box")
	if box then
		(box:FindFirstChild("Question") :: TextLabel).Text = Texts.LEAVE_CONFIRM
		UiTheme.setText(box:FindFirstChild("Yes") :: GuiButton, Texts.LEAVE_YES)
		UiTheme.setText(box:FindFirstChild("No") :: GuiButton, Texts.LEAVE_NO)
	end
end

function BoardFlat.setLeaveConfirm(self: BoardFlat, needed: boolean)
	self.leaveConfirm = needed
end

-- Na kolik příkladů drží panel na výšku místo (2 při souboji, jinak 0). Na lehkém stole ho využije
-- delší zpráva s výpisem výstřelů.
function BoardFlat.setEquationReserve(self: BoardFlat, count: number)
	if self.eqReserve ~= count then
		self.eqReserve = count
		self:_layout()
	end
end

function BoardFlat.setPhone(self: BoardFlat, isPhone: boolean)
	self.isPhone = isPhone
	self:_layout()
end

-- Políčka posledního výstřelu hráče (moře soupeře) a soupeře (vlastní moře), klíče "řádek,sloupec".
-- Nová políčka po dopadu několikrát bliknou.
function BoardFlat.setFresh(self: BoardFlat, mine: { [string]: boolean }, foe: { [string]: boolean })
	for _, pair in { { "enemy", mine }, { "own", foe } } do
		local which, cells = pair[1] :: string, pair[2] :: { [string]: boolean }
		local list = {}
		for cell in cells do
			table.insert(list, cell)
		end
		table.sort(list)
		local signature = table.concat(list, ";")
		if (self.freshSigs :: any)[which] ~= signature then
			(self.freshSigs :: any)[which] = signature;
			(self.fresh :: any)[which] = cells
			for _, cell in list do
				local parts = string.split(cell, ",")
				local line = self.cells[tonumber(parts[1]) :: number]
				local c = line and line[tonumber(parts[2]) :: number]
				if c then
					-- Bliká a nakonec zůstane plně vidět (tween se vrací do výchozí hodnoty).
					c.haloStroke.Transparency = 0
					TweenService:Create(
						c.haloStroke,
						TweenInfo.new(Config.HALO_BLINK, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, Config.HALO_BLINKS - 1, true),
						{ Transparency = 0.9 }
					):Play()
				end
			end
		end
	end
end

local function showHalos(self: BoardFlat, cells: { [string]: boolean }, color: Color3)
	for row, line in self.cells do
		for col, cell in line do
			local on = cells[`{row},{col}`] == true
			cell.halo.Visible = on
			if on then
				cell.haloStroke.Color = color
			end
		end
	end
end

export type State = "water" | "miss" | "hit" | "sunk" | "goal" | "run" | "ship" | "block"

-- Vzhled políčka podle stavu, stejné stavy a barvy jako SeaSurface na 3D stole.
-- Mění se jen to, co se od minula liší.
-- glow a follow: lehký stůl, zesvětlení vody 0 až 3 a obrys, kde může loď pokračovat.
-- spot: tutoriál, stejný obrys na jakémkoli políčku.
local function look(self: BoardFlat, cell: Cell, state: State, text: string?, dim: boolean?, glowLevel: number?, follow: boolean?, spot: boolean?)
	local g = if state == "water" then glowLevel or 0 else 0
	local outlined = (state == "water" and follow == true) or spot == true
	local signature = `{state}|{text or ""}|{if dim then 1 else 0}|{g}|{if outlined then 1 else 0}`
	if cell.signature == signature then
		return
	end
	cell.signature = signature
	local t = self.theme
	local fill: Color3? = nil
	-- Na zesvětlení čitelnější barva čísla (bílé na bílém splývá).
	local plainText, plainStroke = SeaTheme.label(t, g)
	local textColor, strokeColor, strokeT = plainText, plainStroke, 0.35
	if state == "miss" then
		fill = Color3.fromHex(t.miss)
	elseif state == "hit" then
		fill, textColor, strokeColor, strokeT = Color3.fromHex(t.hit), "ffffff", t.sunk, 0.4
	elseif state == "sunk" then
		fill, textColor, strokeT = Color3.fromHex(t.sunk), "ffffff", 1
	elseif state == "goal" then
		fill, textColor, strokeT = Color3.fromHex(t.goal), t.goalText, 1
	elseif state == "run" then
		fill, textColor, strokeT = Color3.fromHex(t.run), t.runText, 1
	elseif state == "ship" then
		fill, textColor, strokeT = SHIP, "ffffff", 1
	elseif state == "block" then
		textColor, strokeColor, strokeT = t.blockText, t.blockStroke, 0
	end
	cell.tile.BackgroundTransparency = if fill then 0 else 1
	if fill then
		cell.tile.BackgroundColor3 = fill
	end
	-- Vlastní loď na radaru má svítivý obrys jako na 3D stole.
	local outline = if state == "ship" then t.shipOutline else nil
	cell.stroke.Enabled = outline ~= nil
	if outline then
		cell.stroke.Color = Color3.fromHex(outline)
	end
	for _, ring in cell.rings do
		ring.Enabled = state == "miss"
		ring.Color = Color3.fromHex(t.missRing)
	end
	-- Voda a potopená loď jsou bez čísla, stejně jako vrak na 3D stole.
	local shown = if state == "block" then "×" elseif state == "miss" or state == "sunk" then nil else text
	cell.label.Text = shown or ""
	cell.label.Visible = shown ~= nil
	cell.label.TextColor3 = Color3.fromHex(textColor)
	cell.label.TextStrokeColor3 = Color3.fromHex(strokeColor)
	cell.label.TextStrokeTransparency = strokeT
	-- Lehký stůl: světlejší voda a větší číslo podle dosahu, obrys tam, kde může loď pokračovat.
	cell.glow.Visible = g > 0
	if g > 0 then
		cell.glow.BackgroundColor3 = Color3.fromHex(t.glow)
		cell.glow.BackgroundTransparency = t.glowTransparency[g]
	end
	cell.label.Size = UDim2.fromScale(0.86, TEXT.height + TEXT.grow * g)
	cell.labelSize.MaxTextSize = TEXT_MAX + TEXT_GROW * g
	cell.follow.Enabled = outlined
	cell.follow.Color = Color3.fromHex(t.follow)
	local shade = dim == true or state == "block"
	cell.shade.Visible = shade
	-- Křížek leží nad ztlumením, aby byl čitelný. Jinak ztlumení zakryje celé políčko.
	cell.shade.ZIndex = if state == "block" then 1 else 4
	if shade then
		cell.shade.BackgroundColor3 = Color3.fromHex(t.edge)
		cell.shade.BackgroundTransparency = Config.DIM_TRANSPARENCY
	end
end

-- Podoba moře podle obtížnosti stolu (SeaTheme.forLevel).
function BoardFlat.setTheme(self: BoardFlat, theme: SeaTheme.Theme)
	if self.theme == theme then
		return
	end
	self.theme = theme
	paintStatic(self)
end

-- Lehký stůl: obrys obdélníku od rohu k zamířenému políčku. nil ho schová.
local function setRect(self: BoardFlat, ar: number?, ac: number?)
	if ar and ac then
		self.rect.Position = UDim2.fromScale(1 / 11, 1 / 11)
		self.rect.Size = UDim2.fromScale(ac / 11, ar / 11)
		self.rect.Visible = true
	else
		self.rect.Visible = false
	end
end

local function setBands(self: BoardFlat, ar: number?, ac: number?)
	-- Pruhy: řádek od čísla vlevo po políčko, sloupec od čísla nahoře po políčko.
	if ar and ac then
		self.rowBand.Position = UDim2.fromScale(0, ar / 11)
		self.rowBand.Size = UDim2.fromScale((ac + 1) / 11, 1 / 11)
		self.colBand.Position = UDim2.fromScale(ac / 11, 0)
		self.colBand.Size = UDim2.fromScale(1 / 11, (ar + 1) / 11)
		self.rowBand.Visible = true
		self.colBand.Visible = true
	else
		self.rowBand.Visible = false
		self.colBand.Visible = false
	end
	for i, label in self.rowLabels do
		label.TextTransparency = if ar and ar ~= i then 0.35 else 0
	end
	for i, label in self.colLabels do
		label.TextTransparency = if ac and ac ~= i then 0.35 else 0
	end
end

-- Moře soupeře s mířením. result nahradí „?“ v příkladech (jen známý výsledek, BoardModel.equationResult).
function BoardFlat.render(self: BoardFlat, state: BoardModel.State, result: string?)
	local ar, ac = state.row, state.col
	if self.mode == "enemy" then
		setBands(self, ar, ac)
		setRect(self, if state.tapToFire then ar else nil, ac)
		showHalos(self, self.fresh.enemy, SUN)
		for row, line in self.cells do
			for col, cell in line do
				local view = BoardModel.cell(state, row, col)
				local kind = view.kind
				local dim = kind == "dim"
				-- Míření má přednost před značkou výstřelu. Stejné číslo jako cíl vypadá jako cíl.
				if kind == "goal" or kind == "twin" then
					look(self, cell, "goal", view.text, nil, nil, nil, view.spot)
				elseif kind == "run" then
					look(self, cell, "run", view.text, nil, nil, nil, view.spot)
				else
					look(self, cell, view.mark or "water", view.text, dim, view.glow, view.follow, view.spot)
				end
			end
		end
	end

	-- Příklady: jeden nebo dva, ten „on“ žlutě.
	local equations = BoardModel.equations(state)
	for i, b in self.eqButtons do
		local eq = equations[i]
		if eq then
			b.Visible = true
			UiTheme.setText(b, Texts.equation(eq.a, eq.b, result))
			b:SetAttribute("On", eq.on)
			UiTheme.setKind(b, if eq.on then "coin" else "idle")
			UiTheme.setSelected(b, eq.on)
		else
			b.Visible = false
			b:SetAttribute("On", nil)
		end
	end
	self.eqBox.Visible = #equations > 0
	if self.eqCount ~= #equations then
		self.eqCount = #equations
		self:_layout()
	else
		self:_sizeEquations()
	end
end

-- Vlastní moře: lodě s hodnotami, křížky při rozmísťování a výstřely soupeře.
function BoardFlat.renderOwn(
	self: BoardFlat,
	ships: { [string]: boolean },
	blocked: { [string]: boolean },
	foeMarks: { [string]: BoardModel.Mark },
	faded: { [string]: boolean }? -- přetahovaná loď, ztlumená na původním místě
)
	if self.mode ~= "own" then
		return
	end
	setBands(self, nil, nil)
	setRect(self, nil, nil)
	showHalos(self, self.fresh.own, PURPLE)
	for row, line in self.cells do
		for col, cell in line do
			local view = BoardModel.ownCell(ships, blocked, foeMarks, row, col)
			local state: State = if view.mark
				then view.mark
				elseif view.ship then "ship"
				elseif view.blocked then "block"
				else "water"
			look(self, cell, state, view.text, faded ~= nil and faded[`{row},{col}`] == true)
		end
	end
end

-- Náhled lodě na vlastním moři: políčka a jestli tam loď smí (jinak červeně). nil skryje.
function BoardFlat.setPreview(self: BoardFlat, cells: { string }?, ok: boolean)
	local on: { [string]: boolean } = {}
	for _, cell in cells or {} do
		on[cell] = true
	end
	local color = if ok then SHIP else Color3.fromHex(self.theme.hit)
	for row, line in self.cells do
		for col, cell in line do
			local shown = on[`{row},{col}`] == true
			cell.preview.Visible = shown
			if shown then
				cell.preview.BackgroundColor3 = color
				cell.preview.BackgroundTransparency = PREVIEW_TRANSPARENCY
			end
		end
	end
end

-- Políčko vlastního moře pod bodem obrazovky (InputObject.Position), nebo nil.
-- Počítá z rozměrů mřížky, protože Activated políčka se při posunu prstu nespustí.
function BoardFlat.pickOwn(self: BoardFlat, position: Vector2): (number?, number?)
	if self.mode ~= "own" or not self.board.Visible then
		return nil, nil
	end
	local origin, size = self.grid.AbsolutePosition, self.grid.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return nil, nil
	end
	local col = math.floor((position.X - origin.X) / (size.X / 11))
	local row = math.floor((position.Y - origin.Y) / (size.Y / 11))
	if row < 1 or row > 10 or col < 1 or col > 10 then
		return nil, nil
	end
	return row, col
end

function BoardFlat.destroy(self: BoardFlat)
	for _, c in self.connections do
		c:Disconnect()
	end
	table.clear(self.connections)
	self.gui:Destroy()
end

return BoardFlat
