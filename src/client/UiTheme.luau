--!strict
-- Vzhled rozhraní ve stylu Robloxu (zadání vzhled-ui): jediné místo s barvami, písmy a obrysy.
-- Tlačítka se svislým přechodem, tmavým obrysem, světlou vnitřní linkou a spodním lemem,
-- bílé tučné písmo s tmavým obrysem, tmavě modrá okna s nadpisem přes horní okraj.
-- Barvy moře, lodí, efektů a odznaků sem nepatří (SeaTheme, BoardFlat, Board3D, ShotFx, BadgeView).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local UiTheme = {}

local function hex(s: string): Color3
	return Color3.fromHex(s)
end

UiTheme.COLORS = {
	outline = hex("14182a"), -- obrys textu, tlačítek a oken
	text = hex("ffffff"),
	muted = hex("a9afbd"), -- text neaktivního tlačítka a vedlejší text
	group = hex("ffd84a"), -- názvy skupin v oknech
	windowTop = hex("2f6491"),
	windowBottom = hex("173a5c"),
	section = hex("17304f"), -- tmavší skupina uvnitř okna
	backdrop = hex("000000"), -- ztmavení obrazovky pod oknem
	card = hex("173a5c"), -- panel se zprávou a výpisem výstřelů
	coin = hex("ffd84a"),
	coinEdge = hex("c9971c"),
	locked = hex("33505c"), -- nezískaná karta
	lockedText = hex("8fa7b1"),
	mine = hex("ffd23f"), -- můj výstřel ve výpisu
	foe = hex("b48cff"), -- výstřel soupeře ve výpisu
	hitText = hex("ff6b5a"), -- příklad, který trefil loď
	win = hex("ffd84a"),
	calm = hex("bfe6ff"),
	tableCell = hex("1d5468"), -- políčko malé tabulky v detailu karty
	gear = hex("ffffff"), -- ozubené kolo a kniha na ikonách
	check = hex("5fc52e"), -- fajfka na kalendáři splněných dnů
	calendarTop = hex("f2675f"), -- pruh kalendáře splněných dnů
}

-- Barvy karet podle vzácnosti (album a detail karty).
UiTheme.RARITY = {
	bezna = hex("bfe6ff"),
	neobvykla = hex("7ed957"),
	epicka = hex("b48cff"),
	legendarni = hex("ffd23f"),
} :: { [string]: Color3 }

UiTheme.CONFETTI = { hex("ffd23f"), hex("ff6b6b"), hex("4ecdc4"), hex("b48cff"), hex("7ed957") }

-- Druhy tlačítek: barva nahoře a dole.
UiTheme.KINDS = {
	main = { hex("a4ec4e"), hex("5fc52e") }, -- hlavní akce
	helper = { hex("6cc4ff"), hex("2f8fe0") }, -- pomocná akce
	exit = { hex("f2675f"), hex("c93a3a") }, -- odejít a zavřít
	idle = { hex("727a8c"), hex("4a5164") }, -- nevybraná volba
	off = { hex("5a6070"), hex("434857") }, -- neaktivní
	coin = { hex("ffd84a"), hex("f5a51d") }, -- mince a odměny
} :: { [string]: { Color3 } }

local fontUi = Config.FONT_UI
UiTheme.FONT = Font.new(fontUi.family, (Enum.FontWeight :: any)[fontUi.weight])
UiTheme.FONT_TEXT = Font.new(fontUi.family, Enum.FontWeight.Bold)

-- Barva z dat jiného modulu (SeaTheme), aby pohledy nemusely tvořit Color3 samy.
function UiTheme.hex(s: string): Color3
	return hex(s)
end

local LIP = 0.88 -- odkud začíná tmavší spodní lem tlačítka
local LIP_DARK = 0.8 -- lem je o 20 % tmavší

local function gradient(top: Color3, bottom: Color3, lip: boolean): ColorSequence
	if not lip then
		return ColorSequence.new(top, bottom)
	end
	local dark = Color3.new(bottom.R * LIP_DARK, bottom.G * LIP_DARK, bottom.B * LIP_DARK)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(LIP, bottom),
		ColorSequenceKeypoint.new(LIP + 0.005, dark),
		ColorSequenceKeypoint.new(1, dark),
	})
end

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

-- Obrys textu. fixed: pevná tloušťka (víceřádkový text), jinak podle velikosti písma:
-- clamp(round(výška × 0,08), 1, 3), pod 14 bodů 1 bod a průhlednost 0,2, ať háčky nesplývají.
function UiTheme.outline(label: TextLabel | TextButton, fixed: number?)
	local stroke = label:FindFirstChild("Obrys") :: UIStroke?
	if not stroke then
		local s = Instance.new("UIStroke")
		s.Name = "Obrys"
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		s.Color = UiTheme.COLORS.outline
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = label
		stroke = s
	end
	local s = stroke :: UIStroke
	if fixed then
		s.Thickness = fixed
		s.Transparency = if fixed <= 1 then 0.2 else 0
		return
	end
	local function fit()
		local size = label.TextBounds.Y
		if size < 14 then
			s.Thickness = 1
			s.Transparency = 0.2
		else
			s.Thickness = math.clamp(math.round(size * 0.08), 1, 3)
			s.Transparency = 0
		end
	end
	label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
end

local function limit(parent: Instance, max: number, min: number)
	local c = Instance.new("UITextSizeConstraint")
	c.Name = "Limit"
	c.MaxTextSize = max
	c.MinTextSize = min
	c.Parent = parent
end

-- Text: bílý, tučný, s obrysem. multiline: víceřádkový text má obrys 1 bod.
function UiTheme.label(parent: Instance, name: string, max: number?, multiline: boolean?): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.FontFace = if multiline then UiTheme.FONT_TEXT else UiTheme.FONT
	l.TextColor3 = UiTheme.COLORS.text
	l.TextScaled = true
	l.TextWrapped = true
	l.Parent = parent
	limit(l, max or 24, 8)
	UiTheme.outline(l, if multiline then 1 else nil)
	return l
end

-- Popisek tlačítka (text je v dítěti, aby ho přechod tlačítka neobarvil).
function UiTheme.caption(b: GuiButton): TextLabel
	return b:FindFirstChild("Popisek") :: TextLabel
end

local function paint(b: GuiButton)
	local enabled = b:GetAttribute("Enabled") ~= false
	local kind = if enabled then (b:GetAttribute("Kind") :: string? or "helper") else "off"
	local colors = UiTheme.KINDS[kind] or UiTheme.KINDS.helper
	local g = b:FindFirstChild("Prechod") :: UIGradient?
	if g then
		g.Color = gradient(colors[1], colors[2], true)
	end
	local caption = UiTheme.caption(b)
	if caption then
		caption.TextColor3 = if enabled then UiTheme.COLORS.text else UiTheme.COLORS.muted
	end
end

-- Tlačítko ve stylu Robloxu. kind: main, helper, exit, idle, off nebo coin.
function UiTheme.button(parent: Instance?, name: string, text: string, kind: string, max: number?): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = UiTheme.COLORS.text -- přechod násobí bílou, takže barvy sedí přesně
	b.BorderSizePixel = 0
	b:SetAttribute("Kind", kind)
	corner(b, 12)
	local g = Instance.new("UIGradient")
	g.Name = "Prechod"
	g.Rotation = 90
	g.Parent = b
	local edge = Instance.new("UIStroke")
	edge.Name = "Okraj"
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Color = UiTheme.COLORS.outline
	edge.Thickness = 2
	edge.Parent = b
	-- Světlá vnitřní linka.
	local line = Instance.new("Frame")
	line.Name = "Linka"
	line.BackgroundTransparency = 1
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromScale(0.5, 0.5)
	line.Size = UDim2.new(1, -4, 1, -4)
	line.Parent = b
	corner(line, 10)
	local lineStroke = Instance.new("UIStroke")
	lineStroke.Color = UiTheme.COLORS.text
	lineStroke.Transparency = 0.6
	lineStroke.Thickness = 1
	lineStroke.Parent = line
	local caption = Instance.new("TextLabel")
	caption.Name = "Popisek"
	caption.BackgroundTransparency = 1
	caption.Size = UDim2.fromScale(1, 1)
	caption.FontFace = UiTheme.FONT
	caption.Text = text
	caption.TextScaled = true
	caption.TextWrapped = true
	caption.Parent = b
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = caption
	limit(caption, max or 26, 10)
	UiTheme.outline(caption)
	-- Obrys tlačítka podle výšky: vysoké tlačítko má silnější.
	b:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		edge.Thickness = if b.AbsoluteSize.Y >= 56 then 3 else 2
	end)
	-- Stisk: tlačítko se lehce zmenší, bez tweenu (funguje i s méně efekty).
	local scale = Instance.new("UIScale")
	scale.Name = "Stisk"
	scale.Parent = b
	b.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and b:GetAttribute("Enabled") ~= false then
			scale.Scale = Config.PRESS_SCALE
		end
	end)
	b.InputEnded:Connect(function(input: InputObject)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			scale.Scale = 1
		end
	end)
	b.MouseLeave:Connect(function()
		scale.Scale = 1
	end)
	paint(b)
	if parent then
		b.Parent = parent
	end
	return b
end

function UiTheme.setText(b: GuiButton, text: string)
	local caption = UiTheme.caption(b)
	if caption then
		caption.Text = text
	end
end

function UiTheme.getText(b: GuiButton): string
	local caption = UiTheme.caption(b)
	return if caption then caption.Text else ""
end

function UiTheme.setKind(b: GuiButton, kind: string)
	b:SetAttribute("Kind", kind)
	paint(b)
end

-- Neaktivní tlačítko: tmavě šedé se šedým textem, bez reakce na stisk. Callback hlídá volající.
function UiTheme.setEnabled(b: GuiButton, on: boolean)
	b:SetAttribute("Enabled", on)
	if not on then
		local scale = b:FindFirstChild("Stisk") :: UIScale?
		if scale then
			scale.Scale = 1
		end
	end
	paint(b)
end

-- Vybraná volba: bílý rámeček s mezerou kolem tlačítka (nezáleží jen na barvě).
function UiTheme.setSelected(b: GuiButton, on: boolean)
	local ring = b:FindFirstChild("Vyber") :: Frame?
	if on and not ring then
		local f = Instance.new("Frame")
		f.Name = "Vyber"
		f.BackgroundTransparency = 1
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.new(1, 12, 1, 12)
		f.Parent = b
		corner(f, 16)
		local s = Instance.new("UIStroke")
		s.Color = UiTheme.COLORS.text
		s.Thickness = 3
		s.Parent = f
		ring = f
	end
	if ring then
		ring.Visible = on
	end
	b:SetAttribute("Selected", on)
end

-- ZIndex tlačítka i všech jeho prvků (Popisek, linka, rámeček).
function UiTheme.setZIndex(root: GuiObject, z: number)
	root.ZIndex = z
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = z
		end
	end
end

-- Plocha v barvě druhu tlačítka (pilulka s mincemi): přechod a tmavý obrys, bez reakce na stisk.
function UiTheme.fill(frame: GuiObject, kind: string)
	local colors = UiTheme.KINDS[kind] or UiTheme.KINDS.helper
	frame.BackgroundColor3 = UiTheme.COLORS.text
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	local g = Instance.new("UIGradient")
	g.Name = "Prechod"
	g.Rotation = 90
	g.Color = gradient(colors[1], colors[2], true)
	g.Parent = frame
	local s = Instance.new("UIStroke")
	s.Name = "Okraj"
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = UiTheme.COLORS.outline
	s.Thickness = 2
	s.Parent = frame
end

-- Okno: tmavě modrý přechod, tmavý obrys 3 body, zaoblení 16.
function UiTheme.window(frame: GuiObject)
	frame.BackgroundColor3 = UiTheme.COLORS.text
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = gradient(UiTheme.COLORS.windowTop, UiTheme.COLORS.windowBottom, false)
	g.Parent = frame
	local s = Instance.new("UIStroke")
	s.Name = "Okraj"
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = UiTheme.COLORS.outline
	s.Thickness = 3
	s.Parent = frame
	if not frame:FindFirstChildOfClass("UICorner") then
		corner(frame, 16)
	end
end

-- Velký nadpis okna svisle na středu horního okraje, takže přečnívá ven.
function UiTheme.title(window: GuiObject, text: string, height: number?): TextLabel
	local h = height or 44
	local t = Instance.new("TextLabel")
	t.Name = "Nadpis"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0)
	t.Size = UDim2.new(0.8, 0, 0, h)
	t.FontFace = UiTheme.FONT
	t.Text = text
	t.TextColor3 = UiTheme.COLORS.text
	t.TextScaled = true
	t.ZIndex = window.ZIndex + 2
	t.Parent = window
	limit(t, 40, 14)
	UiTheme.outline(t, 3)
	return t
end

-- Tmavší zaoblená skupina uvnitř okna.
function UiTheme.section(frame: GuiObject)
	frame.BackgroundColor3 = UiTheme.COLORS.section
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	if not frame:FindFirstChildOfClass("UICorner") then
		corner(frame, 12)
	end
end

-- Žlutý název skupiny.
function UiTheme.groupLabel(label: TextLabel)
	label.TextColor3 = UiTheme.COLORS.group
	label.FontFace = UiTheme.FONT
end

-- Ztmavení obrazovky pod oknem.
function UiTheme.backdrop(frame: GuiObject, transparency: number?)
	frame.BackgroundColor3 = UiTheme.COLORS.backdrop
	frame.BackgroundTransparency = transparency or 0.45
	frame.BorderSizePixel = 0
end

-- Tlačítko s ikonou dveří a šipky ven vlevo a nápisem vpravo (Odejít, zadání viditelne-odejit).
-- Ikona je z prvků rozhraní (bílé, s tmavým obrysem jako písmo), přes výšku tlačítka.
function UiTheme.exitIcon(b: GuiButton)
	local white, dark = UiTheme.COLORS.text, UiTheme.COLORS.outline
	local box = Instance.new("Frame")
	box.Name = "Dvere"
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0, 0.5)
	box.Position = UDim2.new(0, 10, 0.5, -1)
	box.Size = UDim2.new(1, 0, 0.6, 0)
	box.Parent = b
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = 1
	aspect.DominantAxis = Enum.DominantAxis.Height
	aspect.Parent = box
	local function bar(name: string, x: number, y: number, w: number, h: number, rotation: number?): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.Rotation = rotation or 0
		f.BackgroundColor3 = white
		f.BorderSizePixel = 0
		local stroke = Instance.new("UIStroke")
		stroke.Color = dark
		stroke.Thickness = 1.5
		stroke.Parent = f
		f.Parent = box
		return f
	end
	-- Rám dveří (otevřený vpravo, kudy vede šipka) a šipka ven.
	bar("Leva", 0.12, 0.5, 0.14, 1)
	bar("Horni", 0.3, 0.07, 0.5, 0.14)
	bar("Dolni", 0.3, 0.93, 0.5, 0.14)
	bar("Sipka", 0.6, 0.5, 0.62, 0.16)
	bar("HrotA", 0.82, 0.37, 0.36, 0.16, 45)
	bar("HrotB", 0.82, 0.63, 0.36, 0.16, -45)
	-- Nápis vpravo od ikony.
	local caption = UiTheme.caption(b)
	local function place()
		local iconW = math.floor(b.AbsoluteSize.Y * 0.6) + 14
		caption.Position = UDim2.fromOffset(iconW, 0)
		caption.Size = UDim2.new(1, -iconW, 1, 0)
	end
	b:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	place()
end

return UiTheme
