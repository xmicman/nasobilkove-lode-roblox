--!strict
-- Tutoriál v první partii (tutorial): věta s křížkem a jeden ukazatel. Který krok a kam ukázat,
-- rozhoduje Shared/Tutorial, tady se to jen kreslí.
-- - Mimo stůl: pruh s větou nahoře uprostřed a šipka ve světě nad nejbližším volným stolem.
-- - U stolu: větu píše panel partie (MatchMessages), tady je jen křížek u hlášky a šipka
--   na tlačítko nebo u okraje moře soupeře.
-- Šipka je žlutá z tvarů, míří dolů nebo doprava a nikdy nepřekrývá cíl (hrot je Config.TUTORIAL.gap
-- od jeho okraje). S Efekty „méně“ se nehýbe.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Texts = require(script.Parent.Texts)
local UiTheme = require(script.Parent.UiTheme)

local T = Config.TUTORIAL
local C = UiTheme.COLORS

local TutorialView = {}
TutorialView.__index = TutorialView

-- Cíl šipky na obrazovce: prvek rozhraní, nebo bod ve výřezu kamery (3D stůl), kam šipka míří shora.
export type Aim = { gui: GuiObject? , point: Vector2? }

type Fields = {
	gui: ScreenGui, -- pruh a šipka pro body ve výřezu (bez odsazení lišty Robloxu)
	bar: Frame,
	barText: TextLabel,
	barClose: TextButton,
	arrow: Frame, -- šipka na obrazovce, přesouvá se do ScreenGui svého cíle
	close: TextButton, -- křížek u hlášky partie
	worldPart: Part,
	worldGui: BillboardGui,
	fewer: boolean,
	onClose: () -> (),
	tableTarget: Model?,
	lastSearch: number,
	clock: number,
	padded: UIPadding?, -- odsazení hlášky rozšířené kvůli křížku
	padRight: UDim, -- původní pravé odsazení
}
export type TutorialView = typeof(setmetatable({} :: Fields, TutorialView))

-- Šipka mířící dolů: dřík a kosočtverec jako hrot, hrot je dole uprostřed rámečku.
local function arrowShape(parent: Instance, name: string): Frame
	local box = Instance.new("Frame")
	box.Name = name
	box.BackgroundTransparency = 1
	box.Size = UDim2.fromOffset(T.arrowSize, T.arrowSize)
	box.Visible = false
	box.Parent = parent
	local head = Instance.new("Frame")
	head.Name = "Hrot"
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.Position = UDim2.fromScale(0.5, 0.68)
	head.Size = UDim2.fromScale(0.42, 0.42)
	head.Rotation = 45
	head.BackgroundColor3 = C.coin
	head.BorderSizePixel = 0
	head.Parent = box
	local headStroke = Instance.new("UIStroke")
	headStroke.Color = C.outline
	headStroke.Thickness = 3
	headStroke.Parent = head
	local shaft = Instance.new("Frame")
	shaft.Name = "Drik"
	shaft.AnchorPoint = Vector2.new(0.5, 0)
	shaft.Position = UDim2.fromScale(0.5, 0)
	shaft.Size = UDim2.fromScale(0.3, 0.6)
	shaft.BackgroundColor3 = C.coin
	shaft.BorderSizePixel = 0
	shaft.ZIndex = 2
	shaft.Parent = box
	local shaftStroke = Instance.new("UIStroke")
	shaftStroke.Color = C.outline
	shaftStroke.Thickness = 3
	shaftStroke.Parent = shaft
	return box
end

-- Křížek: dvě bílé čárky na tmavém kolečku uprostřed dotykové plochy closeTouch.
local function closeButton(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Size = UDim2.fromOffset(T.closeTouch, T.closeTouch)
	b.Parent = parent
	local dot = Instance.new("Frame")
	dot.Name = "Kolecko"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(T.closeIcon + 6, T.closeIcon + 6)
	dot.BackgroundColor3 = C.outline
	dot.BackgroundTransparency = 0.2
	dot.Parent = b
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	for i, rotation in { 45, -45 } do
		local bar = Instance.new("Frame")
		bar.Name = "Carka" .. i
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = UDim2.fromOffset(T.closeIcon - 4, 3)
		bar.Rotation = rotation
		bar.BackgroundColor3 = C.text
		bar.BorderSizePixel = 0
		bar.Parent = dot
	end
	return b
end

function TutorialView.new(playerGui: Instance, onClose: () -> ()): TutorialView
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkovyTutorial"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.DisplayOrder = 15 -- nad panelem partie a albem, pod Nastavením
	gui.Parent = playerGui

	local bar = Instance.new("Frame")
	bar.Name = "Pruh"
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Visible = false
	bar.Parent = gui
	UiTheme.window(bar)
	local barText = UiTheme.label(bar, "Veta", 24)
	barText.Position = UDim2.fromOffset(14, 4)
	barText.Size = UDim2.new(1, -14 - T.closeTouch, 1, -8)
	local barClose = closeButton(bar, "Zavrit")
	barClose.AnchorPoint = Vector2.new(1, 0.5)
	barClose.Position = UDim2.new(1, -2, 0.5, 0)

	local arrow = arrowShape(gui, "Sipka")
	local close = closeButton(gui, "ZavritNapovedu")
	close.Visible = false

	-- Šipka nad stolem: neviditelný díl jen u tohoto klienta (v kameře, ne ve Workspace).
	local part = Instance.new("Part")
	part.Name = "TutorialKotva"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "SipkaNadStolem"
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.fromScale(3, 3)
	billboard.LightInfluence = 0
	billboard.Adornee = part
	billboard.Enabled = false
	billboard.Parent = part
	local worldArrow = arrowShape(billboard, "Sipka")
	worldArrow.Size = UDim2.fromScale(1, 1)
	worldArrow.Visible = true

	local self = setmetatable({
		gui = gui,
		bar = bar,
		barText = barText,
		barClose = barClose,
		arrow = arrow,
		close = close,
		worldPart = part,
		worldGui = billboard,
		fewer = false,
		onClose = onClose,
		tableTarget = nil,
		lastSearch = -math.huge,
		clock = 0,
		padded = nil,
		padRight = UDim.new(),
	} :: Fields, TutorialView)
	barClose.Activated:Connect(onClose)
	close.Activated:Connect(onClose)
	return self
end

function TutorialView.setFewerEffects(self: TutorialView, fewer: boolean)
	self.fewer = fewer
end

-- Pohupování: 0 s Efekty „méně“, jinak sinus s periodou bobPeriod.
function TutorialView._bob(self: TutorialView, size: number): number
	if self.fewer then
		return 0
	end
	return size * (0.5 + 0.5 * math.sin(self.clock * 2 * math.pi / T.bobPeriod))
end

-- Nejbližší stůl s volnou cedulkou: lehký přednostně, jinak jakýkoli. nil = volný stůl není.
local function freeTable(from: Vector3): Model?
	local best: Model?, bestScore = nil, math.huge
	for _, label in CollectionService:GetTagged(Config.TAG_SIGN) do
		if label:GetAttribute("SignCode") == "free" then
			local node: Instance? = label.Parent
			while node and not (node:IsA("Model") and node:GetAttribute("Level") ~= nil) do
				node = node.Parent
			end
			local model = node :: Model?
			if model then
				local level = model:GetAttribute("Level")
				local d = (model:GetPivot().Position - from).Magnitude
				-- Jiná obtížnost než lehká jde až po všech lehkých.
				local score = d + (if level == 1 then 0 else 1e6)
				if score < bestScore then
					best, bestScore = model, score
				end
			end
		end
	end
	return best
end

-- Krok mimo stůl: věta v pruhu a šipka nad stolem. text nil = pruh skrytý.
-- from: poloha postavy hráče (nejbližší stůl).
function TutorialView.showOutside(self: TutorialView, text: string?, from: Vector3?, dt: number)
	self.clock += dt
	local camera = Workspace.CurrentCamera
	local w = if camera then camera.ViewportSize.X else 800
	self.bar.Visible = text ~= nil
	if text then
		self.barText.Text = text
		local width = math.min(math.floor(w * T.barWidth), 460)
		self.bar.Size = UDim2.fromOffset(width, T.barHeight)
		self.bar.Position = UDim2.fromOffset(math.floor(w / 2), T.barTop)
	end
	local target: Model? = nil
	if text and from then
		if self.clock - self.lastSearch >= T.tableRefresh or not self.tableTarget or not self.tableTarget.Parent then
			self.lastSearch = self.clock
			self.tableTarget = freeTable(from)
		end
		target = self.tableTarget
	end
	if target and camera then
		self.worldPart.Parent = camera
		self.worldPart.Position = target:GetPivot().Position + Vector3.new(0, T.tableHeight + self:_bob(T.bobWorld), 0)
		self.worldGui.Enabled = true
	else
		self.worldGui.Enabled = false
	end
end

-- Je prvek vidět: on i všichni předci až po ScreenGui.
local function shown(g: GuiObject): boolean
	local node: Instance? = g
	while node and node:IsA("GuiObject") do
		if not node.Visible then
			return false
		end
		node = node.Parent
	end
	return true
end

-- Šipka u cíle: nad ním mířící dolů, když je nad ním místo, jinak vlevo od něj mířící doprava.
-- aim nil nebo skrytý cíl = šipka není.
function TutorialView.pointAt(self: TutorialView, aim: Aim?, dt: number)
	self.clock += dt
	local arrow = self.arrow
	if not aim then
		arrow.Visible = false
		return
	end
	local size = T.arrowSize
	local bob = self:_bob(T.bob)
	local topLeft: Vector2, extent: Vector2
	if aim.gui then
		local g = aim.gui
		local layer = g:FindFirstAncestorWhichIsA("LayerCollector")
		if not shown(g) or not layer or not (layer :: any).Enabled or g.AbsoluteSize.X <= 0 then
			arrow.Visible = false
			return
		end
		-- Šipka v ScreenGui cíle: jeho AbsolutePosition a souřadnice šipky jsou ve stejné soustavě.
		if arrow.Parent ~= layer then
			arrow.Parent = layer
		end
		topLeft = g.AbsolutePosition - (layer :: any).AbsolutePosition
		extent = g.AbsoluteSize
	elseif aim.point then
		if arrow.Parent ~= self.gui then
			arrow.Parent = self.gui
		end
		topLeft, extent = aim.point, Vector2.zero
	else
		arrow.Visible = false
		return
	end
	arrow.ZIndex = 50
	for _, d in arrow:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = 50 + (if d.Name == "Drik" then 1 else 0)
		end
	end
	if topLeft.Y >= size + T.gap then
		-- Nad cílem, hrot dolů na střed horního okraje.
		arrow.Rotation = 0
		arrow.Position = UDim2.fromOffset(topLeft.X + extent.X / 2 - size / 2, topLeft.Y - size - T.gap - bob)
	else
		-- Vlevo od cíle, hrot doprava na střed levého okraje (otočená šipka má stejný rámeček).
		arrow.Rotation = -90
		arrow.Position = UDim2.fromOffset(topLeft.X - size - T.gap - bob, topLeft.Y + extent.Y / 2 - size / 2)
	end
	arrow.Visible = true
end

-- Křížek u hlášky partie (u stolu): v pravém horním rohu hlášky. message nil = bez křížku.
-- Hláška s křížkem: text nesmí vést pod křížek, pravé odsazení se rozšíří, bez křížku vrátí.
function TutorialView._pad(self: TutorialView, message: GuiObject?)
	local pad = if message then message:FindFirstChildOfClass("UIPadding") else nil
	if self.padded and self.padded ~= pad then
		self.padded.PaddingRight = self.padRight
		self.padded = nil
	end
	if pad and self.padded ~= pad then
		self.padded, self.padRight = pad, pad.PaddingRight
		pad.PaddingRight = UDim.new(0, T.closeTouch)
	end
end

function TutorialView.closeAt(self: TutorialView, message: GuiObject?)
	local close = self.close
	self:_pad(if message and message.Visible then message else nil)
	if not message or not message.Visible then
		close.Visible = false
		return
	end
	local layer = message:FindFirstAncestorWhichIsA("LayerCollector")
	if not layer then
		close.Visible = false
		return
	end
	if close.Parent ~= layer then
		close.Parent = layer
	end
	local topLeft = message.AbsolutePosition - (layer :: any).AbsolutePosition
	close.Position = UDim2.fromOffset(topLeft.X + message.AbsoluteSize.X - T.closeTouch + 6, topLeft.Y - 6)
	close.ZIndex = 50
	for _, d in close:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = 51
		end
	end
	close.Visible = true
end

-- Šipku a křížek vrátit z cizího ScreenGui do vlastního. Volá se před zničením panelu partie.
function TutorialView.detach(self: TutorialView)
	self:_pad(nil)
	self.arrow.Visible = false
	self.close.Visible = false
	self.arrow.Parent = self.gui
	self.close.Parent = self.gui
end

-- Všechno schovat (tutoriál neběží, nebo nic neukazuje).
function TutorialView.hide(self: TutorialView)
	self.bar.Visible = false
	self.arrow.Visible = false
	self.close.Visible = false
	self.worldGui.Enabled = false
	self:_pad(nil)
end

-- Popisek křížku pro čtečky a po změně jazyka.
function TutorialView.relabel(self: TutorialView)
	self.barClose:SetAttribute("Popis", Texts.TUT_CLOSE)
	self.close:SetAttribute("Popis", Texts.TUT_CLOSE)
end

return TutorialView
