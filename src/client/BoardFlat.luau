--!strict
-- Plochá mřížka moře soupeře na telefonu a panel s příkladem a tlačítkem Odejít.
-- Jen vykresluje stav z BoardModel. Všechny objekty vzniknou v new(), render() mění jen vlastnosti.
--
-- Mřížka má 11 × 11 buněk: první řádek jsou čísla sloupců, první sloupec čísla řádků.
-- Buňky a pruhy jsou umístěné v poměru (1/11), takže při otočení telefonu se mění jen velikost desky.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardModel = require(script.Parent.BoardModel)
local Texts = require(script.Parent.Texts)
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

-- Barvy z prototypu (reference/prototyp.html, :root).
local DEEP = Color3.fromHex("07445a")
local SLAB = Color3.fromHex("fff6e6")
local INK = Color3.fromHex("0b2f3f")
local SUN = Color3.fromHex("ffd23f")
local WHITE = Color3.new(1, 1, 1)
-- Barvy kuliček po sloupcích, jako COLORS v prototypu.
local BALL_COLORS = {
	Color3.fromHex("f58a6c"),
	Color3.fromHex("f2ad3a"),
	Color3.fromHex("c9b92e"),
	Color3.fromHex("4fb9a5"),
	Color3.fromHex("4aa3d8"),
	Color3.fromHex("9a86dd"),
}

local FONT_BIG = Enum.Font.FredokaOne
local FONT_NUM = Enum.Font.GothamBlack
local FONT_TEXT = Enum.Font.GothamBold

-- Rozměry rozvržení v bodech (vzhled, ne herní pravidla).
local BALL_SCALE = 0.86 -- kulička v buňce, zbytek je mezera; klepnutí do mezery patří buňce
local MIN_PANEL_SIDE = 180 -- telefon na šířku: nejmenší šířka panelu vpravo
local MIN_PANEL_TALL = 170 -- telefon na výšku: nejmenší výška panelu dole
local DESKTOP_MARGIN = 16
local DESKTOP_PANEL_WIDTH = 320
local GAP = 6

export type Callbacks = {
	onTap: (row: number, col: number) -> (),
	onFlip: (flip: boolean) -> (),
	onLeave: () -> (),
}

type Cell = {
	button: TextButton,
	ball: Frame,
	stroke: UIStroke,
	label: TextLabel,
	color: Color3,
}

type Fields = {
	gui: ScreenGui,
	board: Frame,
	grid: Frame,
	rowBand: Frame,
	colBand: Frame,
	rowLabels: { TextLabel },
	colLabels: { TextLabel },
	cells: { { Cell } },
	panel: Frame,
	eqBox: Frame,
	eqButtons: { TextButton },
	eqConstraints: { UITextSizeConstraint },
	prompt: TextLabel,
	leave: TextButton,
	isPhone: boolean,
	eqCount: number,
	eqHeight: number,
	connections: { RBXScriptConnection },
}

local BoardFlat = {}
BoardFlat.__index = BoardFlat

export type BoardFlat = typeof(setmetatable({} :: Fields, BoardFlat))

local function corner(parent: GuiObject, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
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
	label.Font = FONT_BIG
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
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 1
	corner(f, UDim.new(0.3, 0))
	f.Parent = parent
	return f
end

function BoardFlat.new(callbacks: Callbacks): BoardFlat
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "BoardFlat"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 5

	-- Deska (světlá podložka jako .board v prototypu).
	local board = Instance.new("Frame")
	board.Name = "Board"
	board.BackgroundColor3 = SLAB
	board.BorderSizePixel = 0
	board.Visible = false
	corner(board, UDim.new(0, 16))
	local shadow = Instance.new("UIStroke")
	shadow.Color = DEEP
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

	-- Pruhy leží pod políčky, od čísla na okraji k zamířenému políčku.
	local rowBand = band(grid, "RowBand")
	local colBand = band(grid, "ColBand")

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
		rowBand = rowBand,
		colBand = colBand,
		rowLabels = rowLabels,
		colLabels = colLabels,
		cells = {},
		panel = nil :: any,
		eqBox = nil :: any,
		eqButtons = {},
		eqConstraints = {},
		prompt = nil :: any,
		leave = nil :: any,
		isPhone = false,
		eqCount = 0,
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

			local color = BALL_COLORS[(col - 1) % #BALL_COLORS + 1]
			local ball = Instance.new("Frame")
			ball.Name = "Ball"
			ball.AnchorPoint = Vector2.new(0.5, 0.5)
			ball.Position = UDim2.fromScale(0.5, 0.5)
			ball.Size = UDim2.fromScale(BALL_SCALE, BALL_SCALE)
			ball.BackgroundColor3 = color
			ball.BorderSizePixel = 0
			ball.Active = false
			ball.ZIndex = 2
			corner(ball, UDim.new(0.5, 0))
			-- Vyboulení kuličky: nahoře světlejší, dole tmavší.
			local gradient = Instance.new("UIGradient")
			gradient.Rotation = 90
			gradient.Color = ColorSequence.new(WHITE, Color3.fromRGB(214, 214, 214))
			gradient.Parent = ball
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = INK
			stroke.Thickness = 2
			stroke.Enabled = false
			stroke.Parent = ball
			ball.Parent = button

			local label = Instance.new("TextLabel")
			label.Name = "Text"
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.Size = UDim2.fromScale(0.78, 0.6)
			label.BackgroundTransparency = 1
			label.Font = FONT_NUM
			label.TextColor3 = INK
			label.TextScaled = true
			label.Text = ""
			label.Visible = false
			label.ZIndex = 3
			sizeLimit(label, 18, 6)
			label.Parent = ball

			button.Parent = grid
			table.insert(
				self.connections,
				button.Activated:Connect(function()
					callbacks.onTap(row, col)
				end)
			)
			line[col] = { button = button, ball = ball, stroke = stroke, label = label, color = color }
		end
		self.cells[row] = line
	end

	-- Panel s příkladem nebo výzvou.
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundTransparency = 1
	panel.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = panel
	self.panel = panel

	local eqBox = Instance.new("Frame")
	eqBox.Name = "Equations"
	eqBox.LayoutOrder = 1
	eqBox.Size = UDim2.new(1, 0, 0, 0)
	eqBox.BackgroundColor3 = DEEP
	eqBox.BorderSizePixel = 0
	eqBox.Visible = false
	corner(eqBox, UDim.new(0, 14))
	eqBox.Parent = panel
	self.eqBox = eqBox

	for i = 1, 2 do
		local b = Instance.new("TextButton")
		b.Name = "Equation" .. i
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Font = FONT_BIG
		b.TextScaled = true
		b.Text = ""
		b.Visible = false
		corner(b, UDim.new(0, 12))
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.14, 0)
		pad.PaddingBottom = UDim.new(0.14, 0)
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.Parent = b
		self.eqConstraints[i] = sizeLimit(b, 40, 12)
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

	local prompt = Instance.new("TextLabel")
	prompt.Name = "Prompt"
	prompt.LayoutOrder = 2
	prompt.Size = UDim2.new(1, 0, 0, 56)
	prompt.BackgroundColor3 = DEEP
	prompt.BackgroundTransparency = 0.15
	prompt.BorderSizePixel = 0
	prompt.Font = FONT_TEXT
	prompt.TextColor3 = WHITE
	prompt.TextScaled = true
	prompt.TextWrapped = true
	prompt.Text = Texts.AIM_PROMPT_MOUSE
	corner(prompt, UDim.new(0, 14))
	local promptPad = Instance.new("UIPadding")
	promptPad.PaddingTop = UDim.new(0, 6)
	promptPad.PaddingBottom = UDim.new(0, 6)
	promptPad.PaddingLeft = UDim.new(0, 12)
	promptPad.PaddingRight = UDim.new(0, 12)
	promptPad.Parent = prompt
	sizeLimit(prompt, 22, 12)
	prompt.Parent = panel
	self.prompt = prompt

	local leave = Instance.new("TextButton")
	leave.Name = "Leave"
	leave.BackgroundColor3 = SLAB
	leave.BorderSizePixel = 0
	leave.AutoButtonColor = true
	leave.Font = FONT_BIG
	leave.TextColor3 = INK
	leave.TextScaled = true
	leave.Text = Texts.LEAVE
	corner(leave, UDim.new(0, 14))
	local leavePad = Instance.new("UIPadding")
	leavePad.PaddingTop = UDim.new(0, 8)
	leavePad.PaddingBottom = UDim.new(0, 8)
	leavePad.PaddingLeft = UDim.new(0, 12)
	leavePad.PaddingRight = UDim.new(0, 12)
	leavePad.Parent = leave
	sizeLimit(leave, 24, 12)
	leave.Parent = gui
	self.leave = leave
	table.insert(
		self.connections,
		leave.Activated:Connect(function()
			callbacks.onLeave()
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

-- Rozmístí desku, panel a Odejít podle plochy ScreenGui (bezpečná oblast bez lišty Robloxu).
function BoardFlat._layout(self: BoardFlat)
	local abs = self.gui.AbsoluteSize
	local top = self:_topInset()
	local w, h = abs.X, abs.Y - top
	if w <= 0 or h <= 0 then
		return
	end
	local pad = Config.FLAT_PADDING
	local list = self.panel:FindFirstChildOfClass("UIListLayout")

	if self.isPhone then
		self.board.Visible = true
		self.prompt.Text = Texts.AIM_PROMPT
		local leaveH = 44
		if w >= h then
			-- Na šířku: mřížka vlevo přes celou výšku, panel vpravo.
			local side = math.min(h - 2 * pad, w - MIN_PANEL_SIDE - 3 * pad)
			self.board.Position = UDim2.fromOffset(pad, top + pad)
			self.board.Size = UDim2.fromOffset(side, side)
			local x = pad + side + pad
			local pw = w - x - pad
			self.panel.Position = UDim2.fromOffset(x, top + pad)
			self.panel.Size = UDim2.fromOffset(pw, h - 3 * pad - leaveH)
			-- Odejít vlevo dole v panelu: vpravo dole je tlačítko Robloxu pro skok.
			self.leave.AnchorPoint = Vector2.new(0, 1)
			self.leave.Position = UDim2.fromOffset(x, top + h - pad)
			self.leave.Size = UDim2.fromOffset(math.min(pw, 160), leaveH)
		else
			-- Na výšku: mřížka nahoře přes šířku, panel pod ní.
			local side = math.min(w - 2 * pad, h - MIN_PANEL_TALL - 3 * pad)
			self.board.Position = UDim2.fromOffset((w - side) / 2, top + pad)
			self.board.Size = UDim2.fromOffset(side, side)
			local y = top + pad + side + pad
			self.panel.Position = UDim2.fromOffset(pad, y)
			self.panel.Size = UDim2.fromOffset(w - 2 * pad, top + h - y - 2 * pad - leaveH)
			-- Odejít vlevo dole: vpravo dole je tlačítko Robloxu pro skok.
			self.leave.AnchorPoint = Vector2.new(0, 1)
			self.leave.Position = UDim2.fromOffset(pad, top + h - pad)
			self.leave.Size = UDim2.fromOffset(math.min(w - 2 * pad, 160), leaveH)
		end
		-- Mřížka uvnitř desky s okrajem FLAT_PADDING.
		self.grid.Size = UDim2.new(1, -2 * pad, 1, -2 * pad)
		self.eqHeight = 44
		self.prompt.Size = UDim2.new(1, 0, 0, 52)
		if list then
			list.VerticalAlignment = Enum.VerticalAlignment.Top
		end
	else
		-- Počítač: jen panel vlevo dole, Odejít vlevo nahoře pod lištou.
		self.board.Visible = false
		self.prompt.Text = Texts.AIM_PROMPT_MOUSE
		local pw = math.min(DESKTOP_PANEL_WIDTH, w - 2 * DESKTOP_MARGIN)
		local ph = 2 * 56 + 3 * GAP
		self.panel.Position = UDim2.fromOffset(DESKTOP_MARGIN, top + h - DESKTOP_MARGIN - ph)
		self.panel.Size = UDim2.fromOffset(pw, ph)
		self.leave.AnchorPoint = Vector2.new(0, 0)
		self.leave.Position = UDim2.fromOffset(DESKTOP_MARGIN, top + 8)
		self.leave.Size = UDim2.fromOffset(150, 50)
		self.eqHeight = 56
		self.prompt.Size = UDim2.new(1, 0, 0, 64)
		if list then
			list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	end
	self:_sizeEquations()
end

function BoardFlat.setPhone(self: BoardFlat, isPhone: boolean)
	self.isPhone = isPhone
	self:_layout()
end

function BoardFlat.render(self: BoardFlat, state: BoardModel.State)
	local ar, ac = state.row, state.col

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
		label.TextTransparency = if ar and not BoardModel.rowLabelOn(state, i) then 0.35 else 0
	end
	for i, label in self.colLabels do
		label.TextTransparency = if ac and not BoardModel.colLabelOn(state, i) then 0.35 else 0
	end

	for row, line in self.cells do
		for col, cell in line do
			local view = BoardModel.cell(state, row, col)
			local kind = view.kind
			local ball, stroke, label = cell.ball, cell.stroke, cell.label
			if kind == "goal" then
				ball.BackgroundColor3 = SUN
				ball.BackgroundTransparency = 0
				stroke.Thickness = 3
				stroke.Enabled = true
			elseif kind == "run" then
				ball.BackgroundColor3 = WHITE
				ball.BackgroundTransparency = 0
				stroke.Thickness = 2
				stroke.Enabled = true
			elseif kind == "dim" then
				ball.BackgroundColor3 = cell.color
				ball.BackgroundTransparency = Config.DIM_TRANSPARENCY
				stroke.Enabled = false
			else
				ball.BackgroundColor3 = cell.color
				ball.BackgroundTransparency = 0
				stroke.Enabled = false
			end
			local text = if kind == "goal" or kind == "run" then view.text else nil
			label.Text = text or ""
			label.Visible = text ~= nil
		end
	end

	-- Příklady: jeden nebo dva, ten „on“ žlutě.
	local equations = BoardModel.equations(state)
	for i, b in self.eqButtons do
		local eq = equations[i]
		if eq then
			b.Visible = true
			b.Text = Texts.equation(eq.a, eq.b)
			b:SetAttribute("On", eq.on)
			b.BackgroundColor3 = if eq.on then SUN else WHITE
			b.BackgroundTransparency = if eq.on then 0 else 0.88
			b.TextColor3 = if eq.on then INK else WHITE
		else
			b.Visible = false
			b:SetAttribute("On", nil)
		end
	end
	self.eqCount = #equations
	self.eqBox.Visible = #equations > 0
	self.prompt.Visible = #equations == 0
	self:_sizeEquations()
end

function BoardFlat.destroy(self: BoardFlat)
	for _, c in self.connections do
		c:Disconnect()
	end
	table.clear(self.connections)
	self.gui:Destroy()
end

return BoardFlat
