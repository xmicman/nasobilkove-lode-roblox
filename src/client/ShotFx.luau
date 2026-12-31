--!strict
-- Efekt výstřelu na 3D stole: let raket a super-bomb, dopad do vody, výbuch a nápis „Super-bomba!“.
-- Jen vzhled, o ničem nerozhoduje. Kdy dopadne které políčko, říká ShotTimeline, výsledek
-- (zásah nebo voda) přijde hotový ze serveru. Plameny a vraky kreslí Board3D ze stavu.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local ShotTimeline = require(Shared:WaitForChild("ShotTimeline"))
local CameraController = require(script.Parent.CameraController)
local Texts = require(script.Parent.Texts)

local STEP: number = Config.CELL_STEP
local SPARK_TEXTURE: string = Config.PARTICLES.sparks
local WATER = Color3.fromHex("bfefff")
local DEBRIS_COLORS = { Color3.fromHex("3a3f47"), Color3.fromHex("ff8a1e"), Color3.fromHex("6b4a2b") }

-- Co přiletí: pozice počítá Board3D, aby platila stejná pravidla stran jako pro moře.
export type Target = {
	cellPosition: (row: number, col: number) -> Vector3,
	launch: Vector3,
	center: Vector3, -- střed cílového moře, nad ním je nápis
}

type Flying = { model: Model, from: Vector3, to: Vector3, start: number, stop: number, bomb: boolean }

type Fields = {
	folder: Folder,
	templates: { [string]: Model },
	flying: { Flying },
	loop: RBXScriptConnection?,
	generation: number,
	extras: { Instance }, -- záblesky na úhlopříčce, ruší je cancel
}

local ShotFx = {}
ShotFx.__index = ShotFx

export type ShotFx = typeof(setmetatable({} :: Fields, ShotFx))

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

-- Střela z Assets zmenšená na políčko. Raketa má špičku k +Y, pivot je uprostřed.
local function prepare(name: string): Model
	local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild(name)
	assert(source:IsA("Model"), `Assets.{name} není Model`)
	local model = source:Clone()
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			quiet(item)
		end
	end
	local box = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(box.Position)
	local extent = model:GetExtentsSize()
	model:ScaleTo(STEP * Config.MISSILE_SIZE / math.max(extent.X, extent.Y, extent.Z))
	-- Stopa kouře za střelou.
	local holder = Instance.new("Part")
	holder.Name = "Stopa"
	holder.Size = Vector3.new(0.05, 0.05, 0.05)
	holder.Transparency = 1
	quiet(holder)
	holder.CFrame = model:GetPivot()
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(-0.04, 0, 0)
	a0.Parent = holder
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0.04, 0, 0)
	a1.Parent = holder
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.35
	trail.Color = ColorSequence.new(Color3.fromRGB(235, 235, 235), Color3.fromRGB(150, 150, 150))
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.FaceCamera = true
	trail.Parent = holder
	holder.Parent = model
	return model
end

function ShotFx.new(): ShotFx
	local folder = Instance.new("Folder")
	folder.Name = "ShotFx"
	folder.Parent = Workspace
	local self: Fields = {
		folder = folder,
		templates = { raketa = prepare("raketa"), bomba = prepare("bomba") },
		flying = {},
		loop = nil,
		generation = 0,
		extras = {},
	}
	return setmetatable(self, ShotFx)
end

-- Bod na oblouku: kvadratická Bézierova křivka s vrcholem SHOT_ARC nad středem.
local function arc(from: Vector3, to: Vector3, a: number): Vector3
	local mid = (from + to) / 2 + Vector3.new(0, Config.SHOT_ARC, 0)
	return from:Lerp(mid, a):Lerp(mid:Lerp(to, a), a)
end

local function step(self: ShotFx)
	local now = os.clock()
	for i = #self.flying, 1, -1 do
		local f = self.flying[i]
		local a = math.clamp((now - f.start) / (f.stop - f.start), 0, 1)
		if now < f.start then
			continue
		end
		f.model.Parent = self.folder
		local p = arc(f.from, f.to, a)
		local ahead = arc(f.from, f.to, math.min(a + 0.02, 1))
		local dir = ahead - p
		if dir.Magnitude > 1e-4 then
			-- Raketa letí špičkou napřed (+Y modelu ve směru letu), bomba se točí.
			local turn = if f.bomb then CFrame.Angles(0, a * 8, 0) else CFrame.Angles(-math.pi / 2, 0, 0)
			f.model:PivotTo(CFrame.lookAt(p, p + dir) * turn)
		end
		if a >= 1 then
			f.model:Destroy()
			table.remove(self.flying, i)
		end
	end
	if #self.flying == 0 and self.loop then
		self.loop:Disconnect()
		self.loop = nil
	end
end

-- Sloupec vody a dva rozbíhající se kruhy.
local function splash(self: ShotFx, at: Vector3)
	local column = Instance.new("Part")
	column.Name = "Voda"
	column.Shape = Enum.PartType.Cylinder
	column.Material = Enum.Material.SmoothPlastic
	column.Color = WATER
	column.Transparency = 0.25
	quiet(column)
	column.Size = Vector3.new(0.05, STEP * 0.35, STEP * 0.35)
	column.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	column.Parent = self.folder
	local tall = STEP * 1.2
	TweenService:Create(column, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(tall, STEP * 0.3, STEP * 0.3),
		CFrame = CFrame.new(at + Vector3.new(0, tall / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
	}):Play()
	task.delay(0.25, function()
		TweenService:Create(column, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = Vector3.new(0.05, STEP * 0.2, STEP * 0.2),
			CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2),
			Transparency = 1,
		}):Play()
	end)
	Debris:AddItem(column, 0.7)
	for i = 0, 1 do
		local ring = Instance.new("Part")
		ring.Name = "Kruh"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = Color3.new(1, 1, 1)
		ring.Transparency = 0.3
		quiet(ring)
		ring.Size = Vector3.new(0.01, STEP * 0.2, STEP * 0.2)
		ring.CFrame = CFrame.new(at + Vector3.new(0, 0.01 + i * 0.002, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		ring.Parent = self.folder
		local d = STEP * (0.9 + i * 0.5)
		TweenService:Create(
			ring,
			TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, i * 0.12),
			{ Size = Vector3.new(0.01, d, d), Transparency = 1 }
		):Play()
		Debris:AddItem(ring, 0.9)
	end
end

-- Výbuch z hranatých úlomků a jisker a otřes kamery.
local function explode(self: ShotFx, at: Vector3)
	for i = 1, 6 do
		local bit = Instance.new("Part")
		bit.Name = "Ulomek"
		bit.Material = Enum.Material.SmoothPlastic
		bit.Color = DEBRIS_COLORS[(i - 1) % #DEBRIS_COLORS + 1]
		quiet(bit)
		local s = STEP * (0.08 + math.random() * 0.1)
		bit.Size = Vector3.new(s, s, s)
		bit.CFrame = CFrame.new(at + Vector3.new(0, 0.05, 0))
		bit.Parent = self.folder
		local angle = (i / 6) * 2 * math.pi + math.random() * 0.6
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * STEP * (0.6 + math.random() * 0.5)
		TweenService:Create(bit, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(at + out + Vector3.new(0, STEP * (0.4 + math.random() * 0.5), 0))
				* CFrame.Angles(math.random() * 6, math.random() * 6, 0),
			Transparency = 1,
		}):Play()
		Debris:AddItem(bit, 0.6)
	end
	local holder = Instance.new("Part")
	holder.Name = "Jiskry"
	holder.Size = Vector3.new(0.05, 0.05, 0.05)
	holder.Transparency = 1
	quiet(holder)
	holder.Position = at + Vector3.new(0, 0.05, 0)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARK_TEXTURE
	sparks.LightEmission = 1
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 230, 120), Color3.fromRGB(255, 110, 30))
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.25, 0.45)
	sparks.Speed = NumberRange.new(2, 4)
	sparks.SpreadAngle = Vector2.new(80, 80)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Acceleration = Vector3.new(0, -8, 0)
	sparks.Rate = 0
	sparks.Parent = holder
	holder.Parent = self.folder
	sparks:Emit(24)
	Debris:AddItem(holder, 1)
	CameraController.shake(Config.SHOT_SHAKE)
end

-- Nápis „Super-bomba!“ nad cílovým mořem.
local function superBombLabel(self: ShotFx, at: Vector3)
	local holder = Instance.new("Part")
	holder.Name = "SuperBomba"
	holder.Size = Vector3.new(0.05, 0.05, 0.05)
	holder.Transparency = 1
	quiet(holder)
	holder.Position = at + Vector3.new(0, 1.6, 0)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(280, 64)
	gui.AlwaysOnTop = true
	gui.Parent = holder
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
	label.Text = Texts.SUPER_BOMB
	label.TextScaled = true
	label.TextColor3 = Color3.fromHex("ffd23f")
	label.TextStrokeColor3 = Color3.fromHex("0b2f3f")
	label.TextStrokeTransparency = 0
	label.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Scale = 0.4
	scale.Parent = label
	holder.Parent = self.folder
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(Config.SUPER_BOMB_SECONDS - 0.2, function()
		TweenService:Create(label, TweenInfo.new(0.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
	Debris:AddItem(holder, Config.SUPER_BOMB_SECONDS)
end

local FLASH_COLOR = Color3.fromHex("fff7d6")

-- Záblesk políčka na úhlopříčce: bílý čtverec a světlo, které rychle zhasnou.
local function diagonalFlash(self: ShotFx, at: Vector3)
	local square = Instance.new("Part")
	square.Name = "Zablesk"
	square.Material = Enum.Material.Neon
	square.Color = FLASH_COLOR
	square.Transparency = 0.1
	quiet(square)
	square.Size = Vector3.new(STEP * 0.9, 0.02, STEP * 0.9)
	square.CFrame = CFrame.new(at + Vector3.new(0, 0.04, 0))
	local light = Instance.new("PointLight")
	light.Color = FLASH_COLOR
	light.Brightness = 3
	light.Range = STEP * 3
	light.Parent = square
	square.Parent = self.folder
	table.insert(self.extras, square)
	local fade = TweenInfo.new(Config.DIAGONAL_FLASH, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(square, fade, { Transparency = 1 }):Play()
	TweenService:Create(light, fade, { Brightness = 0 }):Play()
	Debris:AddItem(square, Config.DIAGONAL_FLASH + 0.05)
end

-- Přehraje výstřel číslem n. hit: políčka "řádek,sloupec", kde je zásah.
function ShotFx.play(self: ShotFx, n: number, hit: { string }, target: Target)
	self:cancel()
	local generation = self.generation
	local bomb = #MathUtils.cellsFor(n) >= 3
	local started = os.clock()
	local hits: { [string]: boolean } = {}
	for _, cell in hit do
		hits[cell] = true
	end
	for i, impact in ShotTimeline.impacts(n) do
		local row, col = MathUtils.pair(impact.cell)
		local to = target.cellPosition(row, col)
		local model = self.templates[if bomb then "bomba" else "raketa"]:Clone()
		model:PivotTo(CFrame.new(target.launch))
		table.insert(self.flying, {
			model = model,
			from = target.launch,
			to = to,
			start = started + impact.at - Config.SHOT_FLIGHT,
			stop = started + impact.at,
			bomb = bomb,
		})
		task.delay(impact.at, function()
			if self.generation ~= generation then
				return
			end
			if hits[impact.cell] then
				explode(self, to)
			else
				splash(self, to)
			end
			if row == col then
				diagonalFlash(self, to)
			end
			if bomb and i == 1 then
				superBombLabel(self, target.center)
			end
		end)
	end
	if not self.loop then
		self.loop = RunService.Heartbeat:Connect(function()
			step(self)
		end)
	end
end

-- Přeruší běžící efekt: střely zmizí, rozjeté dopady se už nespustí.
function ShotFx.cancel(self: ShotFx)
	self.generation += 1
	for _, f in self.flying do
		f.model:Destroy()
	end
	table.clear(self.flying)
	for _, item in self.extras do
		item:Destroy()
	end
	table.clear(self.extras)
	if self.loop then
		self.loop:Disconnect()
		self.loop = nil
	end
end

function ShotFx.destroy(self: ShotFx)
	self:cancel()
	self.folder:Destroy()
	for _, model in self.templates do
		model:Destroy()
	end
	table.clear(self.templates)
end

return ShotFx
