--!strict
-- Stavba tabulí jednoho stylu (tabule-v-zatoce): tabule obtížnosti, žebříček a cedulka u stolu.
-- Díly a rozměry dává SignStyle (bez Roblox API, testované v Lune), tady se z nich staví Party
-- a SurfaceGui. Texty dosazuje klient (WorldTexts) podle kódů a čísel, server píše jen prázdné štítky.
-- SurfaceGui mají LightInfluence 0 a Brightness 1: text je stejně jasný ve dne i v noci a neleskne se.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local SignStyle = require(Shared:WaitForChild("SignStyle"))

local SignBoard = {}

export type Built = {
	model: Model,
	face: BasePart,
	bar: BasePart,
	guis: { SurfaceGui }, -- na ploše: přední, u cedulky i zadní
	medal: SurfaceGui?, -- na medailonu
}

local function color(key: string): Color3
	return Color3.fromHex(SignStyle.COLORS[key])
end

local function surface(part: BasePart, face: Enum.NormalId, maxDistance: number?): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = SignStyle.PIXELS
	gui.LightInfluence = 0
	gui.Brightness = 1
	gui.AutoLocalize = false
	if maxDistance then
		gui.MaxDistance = maxDistance
	end
	gui.Parent = part
	return gui
end

-- Díl podle SignStyle na místě frame. bar: klíč barvy pro díly s barvou "bar".
local function makePart(piece: SignStyle.Piece, frame: CFrame, bar: string, parent: Instance): BasePart
	local p = Instance.new("Part")
	p.Name = piece.name
	p.Anchored = true
	p.CanCollide = piece.collide
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(piece.size[1], piece.size[2], piece.size[3])
	p.Material = if piece.material == "Wood" then Enum.Material.Wood else Enum.Material.SmoothPlastic
	p.Color = color(if piece.color == "bar" then bar else piece.color)
	local cf = frame * CFrame.new(piece.at[1], piece.at[2], piece.at[3])
	if piece.shape == "Cylinder" then
		p.Shape = Enum.PartType.Cylinder
		if piece.facing then
			cf *= CFrame.Angles(0, math.pi / 2, 0)
		end
	end
	if piece.roll then
		cf *= CFrame.Angles(0, 0, math.rad(piece.roll))
	end
	p.CFrame = cf
	p.Parent = parent
	return p
end

-- Rozcestník na místě frame (zem, osa sloupu). arrows: šipky s natočením, výškou a obtížností.
-- Každá šipka je Model s atributem Level a dvěma SurfaceGui (zepředu i zezadu), vrací je.
function SignBoard.signpost(frame: CFrame, parent: Instance, arrows: { { level: number, yaw: number, lift: number } }): { SurfaceGui }
	local model = Instance.new("Model")
	model.Name = "Rozcestnik"
	for _, piece in SignStyle.postPieces() do
		makePart(piece, frame, "frame", model)
	end
	local guis: { SurfaceGui } = {}
	for _, arrow in arrows do
		local group = Instance.new("Model")
		group.Name = "Sipka" .. arrow.level
		group:SetAttribute("Level", arrow.level)
		local turned = frame * CFrame.Angles(0, arrow.yaw, 0)
		for _, piece in SignStyle.arrowPieces(arrow.lift) do
			local p = makePart(piece, turned, SignStyle.LEVEL_BARS[arrow.level], group)
			if piece.name == "Plocha" then
				for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
					table.insert(guis, surface(p, face, SignStyle.MAX_DISTANCE))
				end
			end
		end
		group.Parent = model
	end
	model.Parent = parent
	return guis
end

-- Tabule druhu kind na místě frame (zem, přední strana míří na místní -Z). bar: klíč barvy lišty.
function SignBoard.build(kind: SignStyle.Kind, name: string, frame: CFrame, parent: Instance, bar: string): Built
	local spec = SignStyle.KINDS[kind]
	local model = Instance.new("Model")
	model.Name = name
	local face: BasePart? = nil
	local barPart: BasePart? = nil
	local medalPart: BasePart? = nil
	for _, piece in SignStyle.pieces(kind) do
		local p = makePart(piece, frame, bar, model)
		if piece.name == "Plocha" then
			face = p
		elseif piece.name == "Lista" then
			barPart = p
		elseif piece.name == "Medailon" then
			medalPart = p
		end
	end
	assert(face and barPart, "SignStyle.pieces bez plochy nebo lišty")
	local guis = { surface(face, Enum.NormalId.Front, if kind == "small" then SignStyle.MAX_DISTANCE else nil) }
	if spec.twoSided then
		table.insert(guis, surface(face, Enum.NormalId.Back, SignStyle.MAX_DISTANCE))
	end
	local medal = if medalPart then surface(medalPart, Enum.NormalId.Right) else nil
	model.Parent = parent
	return { model = model, face = face, bar = barPart, guis = guis, medal = medal }
end

-- Bílý tučný štítek s tmavým obrysem jako UiTheme. size: výška písma ve studech, nil = přes celý štítek.
function SignBoard.label(parent: Instance, name: string, position: UDim2, size: UDim2, textSize: number?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Position = position
	t.Size = size
	t.FontFace = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
	t.TextColor3 = color("text")
	t.Text = ""
	if textSize then
		t.TextScaled = false
		t.TextSize = textSize * SignStyle.PIXELS
	else
		t.TextScaled = true
	end
	t.TextWrapped = true
	local stroke = Instance.new("UIStroke")
	stroke.Color = color("outline")
	stroke.Thickness = 4
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = t
	t.Parent = parent
	return t
end

local function round(item: GuiObject)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = item
end

-- Ikona mince: žlutý kruh s tmavým okrajem a vnitřním kroužkem (jako mince v albu).
function SignBoard.coin(parent: Instance, size: number, order: number): Frame
	local coin = Instance.new("Frame")
	coin.Name = "Mince"
	coin.Size = UDim2.fromOffset(size, size)
	coin.BackgroundColor3 = color("coin")
	coin.LayoutOrder = order
	round(coin)
	local rim = Instance.new("UIStroke")
	rim.Color = color("outline")
	rim.Thickness = 5
	rim.Parent = coin
	local inner = Instance.new("Frame")
	inner.Name = "Vnitrek"
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.Size = UDim2.fromScale(0.6, 0.6)
	inner.BackgroundTransparency = 1
	round(inner)
	local innerRim = Instance.new("UIStroke")
	innerRim.Color = color("coinEdge")
	innerRim.Thickness = 4
	innerRim.Parent = inner
	inner.Parent = coin
	coin.Parent = parent
	return coin
end

-- Hvězdy v medailonu tabule obtížnosti.
function SignBoard.stars(gui: SurfaceGui, count: number)
	local t = SignBoard.label(gui, "Hvezdy", UDim2.fromScale(0.12, 0.2), UDim2.fromScale(0.76, 0.6), nil)
	t.Text = string.rep("★", count)
end

-- Pohár v medailonu žebříčku, z rámečků: miska, dvě ouška, noha a podstavec.
function SignBoard.cup(gui: SurfaceGui)
	local white = color("text")
	local edge = color("outline")
	local function piece(name: string, pos: UDim2, size: UDim2, rounded: boolean, fill: boolean)
		local f = Instance.new("Frame")
		f.Name = name
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = pos
		f.Size = size
		f.BackgroundColor3 = white
		f.BackgroundTransparency = if fill then 0 else 1
		if rounded then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.35, 0)
			c.Parent = f
		end
		local s = Instance.new("UIStroke")
		s.Color = if fill then edge else white
		s.Thickness = if fill then 4 else 7
		s.Parent = f
		f.Parent = gui
	end
	piece("UchoL", UDim2.fromScale(0.3, 0.38), UDim2.fromScale(0.16, 0.2), true, false)
	piece("UchoP", UDim2.fromScale(0.7, 0.38), UDim2.fromScale(0.16, 0.2), true, false)
	piece("Miska", UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.36, 0.34), true, true)
	piece("Noha", UDim2.fromScale(0.5, 0.63), UDim2.fromScale(0.08, 0.14), false, true)
	piece("Podstavec", UDim2.fromScale(0.5, 0.74), UDim2.fromScale(0.32, 0.08), false, true)
end

return SignBoard
