--!strict
-- Hladina jedné desky 3D stolu: jeden tenký díl nad deskou a na něm SurfaceGui s mřížkou.
-- Kreslí jen to, co mu Board3D řekne, nic nerozhoduje. Vzniká jen na klientovi.
--
-- Díl pokrývá celou desku (PLATE_SIZE, tedy 12 kroků CELL_STEP). Uprostřed je mřížka 11 × 11:
-- čísla nahoře a vlevo a 10 × 10 moře. Okolo zbývá stejně široký rám, půl políčka.
-- Díl je natočený stejně jako popisky v Board3D (turn), takže hráč čte čísla správně
-- a v SurfaceGui platí logické souřadnice: řádek 0 a sloupec 0 jsou čísla na okraji,
-- políčko [řádek, sloupec] leží na pozici (sloupec, řádek) od rámu, a to pro obě strany stolu.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local SeaTheme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SeaTheme"))

local SIZE: number = Config.GRID_SIZE
local STEP: number = Config.CELL_STEP
local SPAN: number = Config.PLATE_SIZE -- strana hladiny ve studech
local CELLS = SPAN / STEP -- strana hladiny v políčkách (12)
local FRAME = (CELLS - SIZE - 1) / 2 -- rám kolem mřížky 11 × 11 v políčkách
local THICK = 0.004 -- tloušťka dílu hladiny, horní plocha zůstane pod dnem lodí (MARKER_LIFT)

local FONT_EDGE = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
local FONT_NUM = Enum.Font.GothamBlack
local WHITE = "ffffff"

local INSET = 0.07 -- mezera políčka od linek jako díl políčka
local LINE_PX = 2 -- tloušťka linek v bodech SurfaceGui
local RING_PX = 3 -- tloušťka kruhů na vodě
local HALO_PX = 5 -- tloušťka obrysu posledního výstřelu
local BAND_TRANSPARENCY = 0.7 -- výplň pruhu od čísla k zamířenému políčku, čísla na něm zůstanou čitelná
local BAND_PX = 3 -- žlutý okraj pruhu v bodech
local RADAR_RINGS = { 0.35, 0.65, 0.95 } -- kruhy radaru jako díl moře
local FOLLOW_PX = 5 -- lehký stůl: obrys políčka, kde může loď pokračovat
local RECT_PX = 3 -- lehký stůl: obrys obdélníku od rohu k zamířenému políčku
local TEXT = Config.CELL_TEXT
local TEXT_MAX = TEXT.surfaceMax -- největší písmo čísla na hladině, se zesvětlením roste
local TEXT_GROW = TEXT.surfaceGrow -- o kolik bodů roste písmo s každým stupněm zesvětlení

export type State = "water" | "miss" | "hit" | "sunk" | "goal" | "run" | "ship" | "block"
-- glow: lehký stůl, zesvětlení vody 0 až 3 podle dosahu čísla. follow: obrys, kde může loď pokračovat.
export type Look = { state: State, text: string?, dim: boolean?, glow: number?, follow: boolean?, spot: boolean? }

type CellUi = {
	tile: Frame, -- výplň políčka
	outer: Frame, -- vnější kruh vody
	inner: Frame, -- vnitřní kruh vody
	label: TextLabel,
	labelSize: UITextSizeConstraint,
	glow: Frame, -- zesvětlení vody
	follow: Frame, -- obrys, kde může loď pokračovat
	followStroke: UIStroke,
	shade: Frame, -- ztlumení
	halo: Frame,
	haloStroke: UIStroke,
}

type Fields = {
	part: Part,
	gui: SurfaceGui,
	theme: SeaTheme.Theme,
	edgeFrame: Frame,
	water: Frame,
	waterGradient: UIGradient,
	lines: { Frame },
	rings: { UIStroke },
	rowBand: Frame,
	colBand: Frame,
	rect: Frame, -- lehký stůl: obrys obdélníku od rohu k zamířenému políčku
	rectStroke: UIStroke,
	rowLabels: { TextLabel },
	colLabels: { TextLabel },
	cells: { { CellUi } },
	looks: { [string]: Look }, -- poslední vzhled políčka, klíč "řádek,sloupec"
	signatures: { [string]: string },
	bandRow: number?,
	bandCol: number?,
	freshSig: string,
	freshColor: Color3?,
	drift: Tween?,
}

local SeaSurface = {}
SeaSurface.__index = SeaSurface

export type SeaSurface = typeof(setmetatable({} :: Fields, SeaSurface))

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

local function at(row: number, col: number, width: number?, height: number?): (UDim2, UDim2)
	return UDim2.fromScale((FRAME + col) / CELLS, (FRAME + row) / CELLS),
		UDim2.fromScale((width or 1) / CELLS, (height or 1) / CELLS)
end

local function round(parent: GuiObject, scale: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scale, 0)
	c.Parent = parent
end

local function frame(parent: Instance, name: string, z: number): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundTransparency = 1
	f.ZIndex = z
	f.Parent = parent
	return f
end

local function maxText(label: TextLabel, max: number): UITextSizeConstraint
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = 6
	c.Parent = label
	return c
end

-- Kruh se svítivým obrysem uprostřed políčka.
local function ring(parent: Frame, name: string, scale: number): (Frame, UIStroke)
	local f = frame(parent, name, parent.ZIndex + 1)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(scale, scale)
	round(f, 0.5)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = RING_PX
	stroke.Parent = f
	return f, stroke
end

-- folder: kam patří díl, pivot: střed stolu na podlaze, board: deska 1 nebo 2,
-- turn: stejné otočení jako čísla v Board3D, aby hráč četl hladinu správně.
-- idle: jen ozdoba na prázdném stole (voda, linky, kruhy radaru a čísla na okrajích) bez políček,
-- aby se do zátoky vešlo moře na všech stolech i na telefonu. setCell pak nic nedělá.
function SeaSurface.new(
	folder: Instance,
	pivot: CFrame,
	board: number,
	turn: CFrame,
	theme: SeaTheme.Theme,
	idle: boolean?
): SeaSurface
	-- Střed desky leží na indexu 5: čísla mají index 0, moře 1 až 10 (u strany 2 obráceně).
	local middle = Vector3.new(Config.BOARD_LEFT + 5 * STEP, Config.PLATE_TOP, Config.BOARD_TOP[board] + 5 * STEP)
	local center = pivot * CFrame.new(middle) * turn
	local part = Instance.new("Part")
	part.Name = "Hladina"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(SPAN, THICK, SPAN)
	part.CFrame = center * CFrame.new(0, Config.SEA_LIFT + THICK / 2, 0)

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Hladina"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = Config.SEA_PIXELS
	gui.LightInfluence = Config.SEA_LIGHT
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ClipsDescendants = true
	gui.Parent = part

	local edgeFrame = frame(gui, "Okraj", 1)
	edgeFrame.Size = UDim2.fromScale(1, 1)
	edgeFrame.BackgroundTransparency = 0

	local water = frame(gui, "Voda", 2)
	water.Position, water.Size = at(1, 1, SIZE, SIZE)
	water.BackgroundTransparency = 0
	water.BackgroundColor3 = Color3.new(1, 1, 1)
	local waterGradient = Instance.new("UIGradient")
	waterGradient.Rotation = 35
	waterGradient.Parent = water

	-- Kruhy radaru (jen těžký stůl), pod linkami.
	local rings: { UIStroke } = {}
	for i, scale in RADAR_RINGS do
		local f = frame(water, "Radar" .. i, 3)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(scale, scale)
		round(f, 0.5)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = LINE_PX
		stroke.Parent = f
		rings[i] = stroke
	end

	-- Linky mřížky: 11 svislých a 11 vodorovných.
	local lines: { Frame } = {}
	for i = 0, SIZE do
		local v = frame(gui, "Svisla" .. i, 4)
		v.AnchorPoint = Vector2.new(0.5, 0)
		v.Position = UDim2.fromScale((FRAME + 1 + i) / CELLS, (FRAME + 1) / CELLS)
		v.Size = UDim2.new(0, LINE_PX, SIZE / CELLS, 0)
		table.insert(lines, v)
		local h = frame(gui, "Vodorovna" .. i, 4)
		h.AnchorPoint = Vector2.new(0, 0.5)
		h.Position = UDim2.fromScale((FRAME + 1) / CELLS, (FRAME + 1 + i) / CELLS)
		h.Size = UDim2.new(SIZE / CELLS, 0, 0, LINE_PX)
		table.insert(lines, h)
	end

	local rowBand = frame(gui, "PruhRadek", 5)
	local colBand = frame(gui, "PruhSloupec", 5)
	for _, b in { rowBand, colBand } do
		round(b, 0.15)
		local edge = Instance.new("UIStroke")
		edge.Thickness = BAND_PX
		edge.Parent = b
		b.Visible = false
	end
	local rect = frame(gui, "Obdelnik", 7)
	rect.Visible = false
	round(rect, 0.02)
	local rectStroke = Instance.new("UIStroke")
	rectStroke.Thickness = RECT_PX
	rectStroke.Parent = rect

	local function edgeLabel(name: string, text: string, row: number, col: number): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Position, label.Size = at(row, col)
		label.BackgroundTransparency = 1
		label.BorderSizePixel = 0
		label.FontFace = FONT_EDGE
		label.Text = text
		label.TextScaled = true
		label.ZIndex = 6
		round(label, 0.2)
		maxText(label, 34)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.14, 0)
		pad.PaddingBottom = UDim.new(0.14, 0)
		pad.Parent = label
		label.Parent = gui
		return label
	end
	local rowLabels: { TextLabel } = {}
	local colLabels: { TextLabel } = {}
	for n = 1, SIZE do
		rowLabels[n] = edgeLabel("Radek" .. n, tostring(n), n, 0)
		colLabels[n] = edgeLabel("Sloupec" .. n, tostring(n), 0, n)
	end

	local cells: { { CellUi } } = {}
	for row = 1, if idle then 0 else SIZE do
		local line: { CellUi } = {}
		for col = 1, SIZE do
			local slot = frame(gui, `Pole_{row}_{col}`, 6)
			slot.Position, slot.Size = at(row, col)

			local tile = frame(slot, "Vypln", 6)
			tile.AnchorPoint = Vector2.new(0.5, 0.5)
			tile.Position = UDim2.fromScale(0.5, 0.5)
			tile.Size = UDim2.fromScale(1 - 2 * INSET, 1 - 2 * INSET)
			round(tile, 0.18)

			local outer, outerStroke = ring(tile, "Kruh", 0.78)
			local inner, innerStroke = ring(tile, "KruhMaly", 0.42)
			outer:SetAttribute("Ring", true)
			inner:SetAttribute("Ring", true)
			outerStroke.Name = "Obrys"
			innerStroke.Name = "Obrys"

			local glow = frame(tile, "Zesvetleni", 7)
			glow.Size = UDim2.fromScale(1, 1)
			round(glow, 0.18)

			local label = Instance.new("TextLabel")
			label.Name = "Cislo"
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.Size = UDim2.fromScale(0.86, TEXT.height)
			label.BackgroundTransparency = 1
			label.Font = FONT_NUM
			label.TextScaled = true
			label.Text = ""
			label.ZIndex = 8
			local labelSize = maxText(label, TEXT_MAX)
			label.Parent = tile

			local shade = frame(slot, "Ztlumeni", 9)
			shade.Size = UDim2.fromScale(1, 1)
			shade.Visible = false

			local halo = frame(slot, "Obrys", 10)
			halo.AnchorPoint = Vector2.new(0.5, 0.5)
			halo.Position = UDim2.fromScale(0.5, 0.5)
			halo.Size = UDim2.fromScale(Config.HALO_SIZE - 2 * INSET, Config.HALO_SIZE - 2 * INSET)
			halo.Visible = false
			round(halo, 0.22)
			local haloStroke = Instance.new("UIStroke")
			haloStroke.Thickness = HALO_PX
			haloStroke.Parent = halo

			local follow = frame(slot, "Pokracovani", 10)
			follow.AnchorPoint = Vector2.new(0.5, 0.5)
			follow.Position = UDim2.fromScale(0.5, 0.5)
			follow.Size = UDim2.fromScale(1 - 2 * INSET, 1 - 2 * INSET)
			follow.Visible = false
			round(follow, 0.22)
			local followStroke = Instance.new("UIStroke")
			followStroke.Thickness = FOLLOW_PX
			followStroke.Parent = follow

			line[col] = {
				tile = tile,
				outer = outer,
				inner = inner,
				label = label,
				labelSize = labelSize,
				glow = glow,
				follow = follow,
				followStroke = followStroke,
				shade = shade,
				halo = halo,
				haloStroke = haloStroke,
			}
		end
		cells[row] = line
	end

	local self: Fields = {
		part = part,
		gui = gui,
		theme = theme,
		edgeFrame = edgeFrame,
		water = water,
		waterGradient = waterGradient,
		lines = lines,
		rings = rings,
		rowBand = rowBand,
		colBand = colBand,
		rect = rect,
		rectStroke = rectStroke,
		rowLabels = rowLabels,
		colLabels = colLabels,
		cells = cells,
		looks = {},
		signatures = {},
		bandRow = nil,
		bandCol = nil,
		freshSig = "",
		freshColor = nil,
		drift = nil,
	}
	local sea = setmetatable(self, SeaSurface)
	sea:_paintStatic()
	for row = 1, if idle then 0 else SIZE do
		for col = 1, SIZE do
			sea:setCell(row, col, { state = "water" })
		end
	end

	-- Pomalý pohyb hladiny: posun přechodu tam a zpátky.
	waterGradient.Offset = Vector2.new(-0.12, -0.12)
	local drift = TweenService:Create(
		waterGradient,
		TweenInfo.new(Config.SEA_DRIFT_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Offset = Vector2.new(0.12, 0.12) }
	)
	drift:Play()
	sea.drift = drift

	part.Parent = folder
	return sea
end

-- Barvy, které nezávisí na stavu políček.
function SeaSurface._paintStatic(self: SeaSurface)
	local t = self.theme
	self.edgeFrame.BackgroundColor3 = hex(t.edge)
	self.waterGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, hex(t.waterEdge)),
		ColorSequenceKeypoint.new(0.5, hex(t.water)),
		ColorSequenceKeypoint.new(1, hex(t.waterEdge)),
	})
	for _, line in self.lines do
		line.BackgroundColor3 = hex(t.line)
		line.BackgroundTransparency = t.lineTransparency
	end
	local radar = t.id == "radar"
	for _, stroke in self.rings do
		stroke.Color = hex(t.line)
		stroke.Transparency = 0.75
		stroke.Enabled = radar
	end
	for _, b in { self.rowBand, self.colBand } do
		b.BackgroundColor3 = hex(t.goal)
		local edge = b:FindFirstChildOfClass("UIStroke")
		if edge then
			edge.Color = hex(t.goal)
		end
	end
	self.rectStroke.Color = hex(t.goal)
	self:_paintLabels()
end

-- Čísla na okraji, zamířený řádek a sloupec žlutě.
function SeaSurface._paintLabels(self: SeaSurface)
	local t = self.theme
	for i, label in self.rowLabels do
		local on = self.bandRow == i and self.bandCol ~= nil
		label.BackgroundColor3 = hex(t.goal)
		label.BackgroundTransparency = if on then 0 else 1
		label.TextColor3 = hex(if on then t.goalText else t.edgeText)
	end
	for i, label in self.colLabels do
		local on = self.bandCol == i and self.bandRow ~= nil
		label.BackgroundColor3 = hex(t.goal)
		label.BackgroundTransparency = if on then 0 else 1
		label.TextColor3 = hex(if on then t.goalText else t.edgeText)
	end
end

function SeaSurface.setTheme(self: SeaSurface, theme: SeaTheme.Theme)
	if self.theme == theme then
		return
	end
	self.theme = theme
	self:_paintStatic()
	table.clear(self.signatures)
	for k, look in self.looks do
		local r, c = string.match(k, "^(%d+),(%d+)$")
		self:setCell(tonumber(r) :: number, tonumber(c) :: number, look)
	end
end

-- Vzhled jednoho políčka. Mění se jen to, co se od minula liší.
function SeaSurface.setCell(self: SeaSurface, row: number, col: number, look: Look)
	local k = `{row},{col}`
	local glowLevel = look.glow or 0
	-- Obrys: lehký stůl kam pokračovat (jen voda), tutoriál (spot) na jakémkoli políčku.
	local outlined = (look.state == "water" and look.follow == true) or look.spot == true
	local signature = `{look.state}|{look.text or ""}|{if look.dim then 1 else 0}|{glowLevel}|{if outlined then 1 else 0}`
	self.looks[k] = look
	if self.signatures[k] == signature then
		return
	end
	self.signatures[k] = signature
	local line = self.cells[row]
	if not line then
		return
	end
	local ui = line[col]
	local t = self.theme
	local state = look.state

	local fill: string? = nil
	-- Na zesvětlení čitelnější barva čísla (bílé na bílém splývá).
	local plainText, plainStroke = SeaTheme.label(t, if state == "water" then glowLevel else 0)
	local textColor, strokeColor, strokeT = plainText, plainStroke, 0.35
	if state == "miss" then
		fill = t.miss
	elseif state == "hit" then
		fill, textColor, strokeColor, strokeT = t.hit, WHITE, t.sunk, 0.4
	elseif state == "sunk" then
		fill, textColor, strokeColor, strokeT = t.sunk, WHITE, t.sunk, 1
	elseif state == "goal" then
		fill, textColor, strokeT = t.goal, t.goalText, 1
	elseif state == "run" then
		fill, textColor, strokeT = t.run, t.runText, 1
	elseif state == "block" then
		textColor, strokeColor, strokeT = t.blockText, t.blockStroke, 0
	end

	ui.tile.BackgroundTransparency = if fill then 0 else 1
	if fill then
		ui.tile.BackgroundColor3 = hex(fill)
	end
	local rings = state == "miss"
	ui.outer.Visible = rings
	ui.inner.Visible = rings
	if rings then
		for _, r in { ui.outer, ui.inner } do
			local stroke = r:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = hex(t.missRing)
			end
		end
	end

	-- Voda, loď a vrak jsou bez čísla.
	local text = if state == "block" then "×" elseif state == "miss" or state == "ship" or state == "sunk" then nil else look.text
	ui.label.Text = text or ""
	ui.label.Visible = text ~= nil
	ui.label.TextColor3 = hex(textColor)
	ui.label.TextStrokeColor3 = hex(strokeColor)
	ui.label.TextStrokeTransparency = strokeT

	-- Lehký stůl: světlejší voda a větší číslo podle dosahu, obrys tam, kde může loď pokračovat.
	local glowT = if state == "water" and glowLevel > 0 then t.glowTransparency[glowLevel] else nil
	ui.glow.Visible = glowT ~= nil
	if glowT then
		ui.glow.BackgroundColor3 = hex(t.glow)
		ui.glow.BackgroundTransparency = glowT
	end
	local grow = if state == "water" then glowLevel else 0
	ui.label.Size = UDim2.fromScale(0.86, TEXT.height + TEXT.grow * grow)
	ui.labelSize.MaxTextSize = TEXT_MAX + TEXT_GROW * grow
	ui.follow.Visible = outlined
	ui.followStroke.Color = hex(t.follow)

	local dim = look.dim == true or state == "block"
	ui.shade.Visible = dim
	-- Křížek leží nad ztlumením, aby byl čitelný. Jinak ztlumení zakryje celé políčko.
	ui.shade.ZIndex = if state == "block" then 5 else 9
	if dim then
		ui.shade.BackgroundColor3 = hex(t.edge)
		ui.shade.BackgroundTransparency = Config.DIM_TRANSPARENCY
	end
end

-- Pruhy od čísla na okraji k zamířenému políčku. nil je schová.
function SeaSurface.setBands(self: SeaSurface, row: number?, col: number?)
	if self.bandRow == row and self.bandCol == col then
		return
	end
	self.bandRow, self.bandCol = row, col
	if row and col then
		self.rowBand.Position, self.rowBand.Size = at(row, 0, col + 1, 1)
		self.colBand.Position, self.colBand.Size = at(0, col, 1, row + 1)
		self.rowBand.BackgroundTransparency = BAND_TRANSPARENCY
		self.colBand.BackgroundTransparency = BAND_TRANSPARENCY
		self.rowBand.Visible = true
		self.colBand.Visible = true
	else
		self.rowBand.Visible = false
		self.colBand.Visible = false
	end
	self:_paintLabels()
end

-- Lehký stůl: obrys obdélníku od rohu k zamířenému políčku. nil ho schová.
function SeaSurface.setRect(self: SeaSurface, row: number?, col: number?)
	if row and col then
		self.rect.Position, self.rect.Size = at(1, 1, col, row)
		self.rect.Visible = true
	else
		self.rect.Visible = false
	end
end

-- Obrys políček posledního výstřelu, klíče "řádek,sloupec". Nová políčka několikrát bliknou.
function SeaSurface.setFresh(self: SeaSurface, cells: { [string]: boolean }, color: Color3)
	local list = {}
	for cell in cells do
		table.insert(list, cell)
	end
	table.sort(list)
	local signature = table.concat(list, ";")
	if self.freshSig == signature and self.freshColor == color then
		return
	end
	local changed = self.freshSig ~= signature
	self.freshSig, self.freshColor = signature, color
	for row, line in self.cells do
		for col, ui in line do
			local on = cells[`{row},{col}`] == true
			ui.halo.Visible = on
			ui.haloStroke.Color = color
			if on and changed then
				ui.haloStroke.Transparency = 0
				TweenService:Create(
					ui.haloStroke,
					TweenInfo.new(Config.HALO_BLINK, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, Config.HALO_BLINKS - 1, true),
					{ Transparency = 0.9 }
				):Play()
			end
		end
	end
end

function SeaSurface.destroy(self: SeaSurface)
	if self.drift then
		self.drift:Cancel()
		self.drift = nil
	end
	self.part:Destroy()
	table.clear(self.looks)
	table.clear(self.signatures)
end

return SeaSurface
