--!strict
-- Den a noc a pohyb okolí jen na klientovi: Lighting se nereplikuje, noc proto vidí jen tento hráč.
-- Zátoku staví server (EnvironmentService). Když není (ručně postavený stůl), přepíná se jen osvětlení.
-- Mraky a lampiony se pomalu hýbou, světlo majáku se v noci otáčí. U stolu a při „méně efektů“
-- se nic nehýbe, lampiony a maják v noci dál svítí.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local ENV_NAME = "Zatoka"
local BEACON_COLOR = Color3.fromHex("fff1b8")

type Look = {
	clockTime: number,
	brightness: number,
	ambient: string,
	outdoorAmbient: string,
	density: number,
	atmosphere: string,
}

type Swing = { model: Model, base: CFrame, phase: number }

type Fields = {
	night: boolean,
	fewer: boolean,
	seated: boolean,
	model: Model?,
	atmosphere: Atmosphere,
	tweens: { Tween },
	generation: number,
	clouds: { Swing },
	lanterns: { Swing },
	lamps: { BasePart },
	lights: { PointLight },
	beacon: { far: { Attachment }, beams: { Beam } }?,
	loop: RBXScriptConnection?,
	lastTick: number,
}

local EnvironmentController = {}
EnvironmentController.__index = EnvironmentController

export type EnvironmentController = typeof(setmetatable({} :: Fields, EnvironmentController))

local function atmosphereOf(): Atmosphere
	local found = Lighting:FindFirstChildOfClass("Atmosphere")
	if found then
		return found
	end
	local made = Instance.new("Atmosphere")
	made.Parent = Lighting
	return made
end

-- Lampy svítí v noci: neon a zapnuté světlo.
local function setLamps(self: EnvironmentController, on: boolean)
	for _, lamp in self.lamps do
		lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	for _, light in self.lights do
		light.Enabled = on
	end
	local beacon = self.beacon
	if beacon then
		for _, beam in beacon.beams do
			beam.Enabled = on
		end
	end
end

-- Paprsek majáku: dva Beam z lampy na protilehlé strany, otáčí se v noci.
local function makeBeacon(lamp: BasePart): { far: { Attachment }, beams: { Beam } }
	local center = Instance.new("Attachment")
	center.Name = "MajakStred"
	center.Parent = lamp
	local far: { Attachment } = {}
	local beams: { Beam } = {}
	for i = 1, 2 do
		local tip = Instance.new("Attachment")
		tip.Name = "MajakPaprsek" .. i
		tip.Parent = lamp
		local beam = Instance.new("Beam")
		beam.Attachment0 = center
		beam.Attachment1 = tip
		beam.Color = ColorSequence.new(BEACON_COLOR)
		beam.Transparency = NumberSequence.new(0.35, 1)
		beam.LightEmission = 1
		beam.Width0 = 1.5
		beam.Width1 = 8
		beam.FaceCamera = true
		beam.Enabled = false
		beam.Parent = lamp
		table.insert(far, tip)
		table.insert(beams, beam)
	end
	return { far = far, beams = beams }
end

local function pointBeacon(self: EnvironmentController, angle: number)
	local beacon = self.beacon
	if not beacon then
		return
	end
	for i, tip in beacon.far do
		local a = angle + (i - 1) * math.pi
		-- Attachment je v souřadnicích lampy, paprsek vede vodorovně.
		local lamp = tip.Parent :: BasePart
		local world = Vector3.new(math.cos(a), 0, math.sin(a)) * Config.BEACON_LENGTH
		tip.Position = lamp.CFrame:VectorToObjectSpace(world)
	end
end

-- Najde v zátoce mraky, lampiony, lampy a maják.
local function attach(self: EnvironmentController, model: Model)
	self.model = model
	local clouds = model:FindFirstChild("Mraky")
	if clouds then
		for i, cloud in clouds:GetChildren() do
			if cloud:IsA("Model") then
				table.insert(self.clouds, { model = cloud, base = cloud:GetPivot(), phase = i * 1.7 })
			end
		end
	end
	local lanterns = model:FindFirstChild("Lampiony")
	if lanterns then
		for i, lantern in lanterns:GetChildren() do
			if lantern:IsA("Model") then
				-- Lampion se houpe kolem horní tyčky, na které visí.
				local top = lantern:FindFirstChild("Dil1")
				local base = if top and top:IsA("BasePart") then CFrame.new(top.Position) else lantern:GetPivot()
				lantern.WorldPivot = base
				table.insert(self.lanterns, { model = lantern, base = base, phase = i * 1.3 })
			end
		end
	end
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.Name == "Lampa" then
			table.insert(self.lamps, item)
		elseif item:IsA("PointLight") and item.Name == "Svetlo" then
			table.insert(self.lights, item)
		end
	end
	local lighthouse = model:FindFirstChild("Majak")
	local lamp = lighthouse and lighthouse:FindFirstChild("Lampa")
	if lamp and lamp:IsA("BasePart") then
		self.beacon = makeBeacon(lamp)
		pointBeacon(self, 0)
	end
	setLamps(self, self.night)
end

-- Pomalý pohyb: mraky tam a zpět, lampiony se houpou, maják se v noci otáčí.
local function step(self: EnvironmentController)
	local now = os.clock()
	if now - self.lastTick < Config.ENV_TICK then
		return
	end
	self.lastTick = now
	if self.fewer then
		return
	end
	if self.night and self.beacon then
		pointBeacon(self, (now / Config.BEACON_SECONDS) * 2 * math.pi)
	end
	if self.seated then
		return
	end
	for _, c in self.clouds do
		local x = Config.CLOUD_DRIFT * math.sin(now / Config.CLOUD_SECONDS * 2 * math.pi + c.phase)
		c.model:PivotTo(c.base + Vector3.new(x, 0, 0))
	end
	for _, l in self.lanterns do
		local angle = math.rad(Config.LANTERN_SWAY) * math.sin(now / Config.LANTERN_SECONDS * 2 * math.pi + l.phase)
		l.model:PivotTo(l.base * CFrame.Angles(0, 0, angle))
	end
end

function EnvironmentController.new(): EnvironmentController
	local self: Fields = {
		night = false,
		fewer = false,
		seated = false,
		model = nil,
		atmosphere = atmosphereOf(),
		tweens = {},
		generation = 0,
		clouds = {},
		lanterns = {},
		lamps = {},
		lights = {},
		beacon = nil,
		loop = nil,
		lastTick = 0,
	}
	local controller = setmetatable(self, EnvironmentController)
	controller:_look(false, true)
	-- Zátoka může přijít později (streamování) nebo vůbec (ručně postavený stůl).
	task.spawn(function()
		local model = Workspace:WaitForChild(ENV_NAME, 30)
		if model and model:IsA("Model") then
			attach(controller, model)
		end
	end)
	controller.loop = RunService.Heartbeat:Connect(function()
		step(controller)
	end)
	return controller
end

-- Nastaví osvětlení dne nebo noci. instant: bez přechodu (start, „méně efektů“).
function EnvironmentController._look(self: EnvironmentController, night: boolean, instant: boolean)
	self.generation += 1
	local generation = self.generation
	for _, tween in self.tweens do
		tween:Cancel()
	end
	table.clear(self.tweens)
	local look: Look = if night then Config.NIGHT else Config.DAY
	local lightGoal = {
		Brightness = look.brightness,
		Ambient = Color3.fromHex(look.ambient),
		OutdoorAmbient = Color3.fromHex(look.outdoorAmbient),
	}
	local airGoal = { Density = look.density, Color = Color3.fromHex(look.atmosphere) }
	local function switch()
		-- ClockTime se nepřelévá: přes stůl by přejely stíny celého dne.
		Lighting.ClockTime = look.clockTime
		setLamps(self, night)
	end
	if instant then
		for key, value in lightGoal do
			(Lighting :: any)[key] = value
		end
		for key, value in airGoal do
			(self.atmosphere :: any)[key] = value
		end
		switch()
		return
	end
	local info = TweenInfo.new(Config.ENV_FADE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	for _, tween in { TweenService:Create(Lighting, info, lightGoal), TweenService:Create(self.atmosphere, info, airGoal) } do
		table.insert(self.tweens, tween)
		tween:Play()
	end
	task.delay(Config.ENV_FADE_SECONDS / 2, function()
		if self.generation == generation then
			switch()
		end
	end)
end

-- Noc (true) nebo den. Stejný stav se znovu nespouští.
function EnvironmentController.setNight(self: EnvironmentController, night: boolean)
	if night == self.night then
		return
	end
	self.night = night
	self:_look(night, self.fewer)
end

-- U stolu se mraky a lampiony nehýbou, stejně je hráč nevidí.
function EnvironmentController.setSeated(self: EnvironmentController, seated: boolean)
	self.seated = seated
end

-- „Efekty: méně“: nic se nehýbe a den a noc se přepínají hned. Rozjetý přechod se dokončí hned.
function EnvironmentController.setFewerEffects(self: EnvironmentController, fewer: boolean)
	if fewer == self.fewer then
		return
	end
	self.fewer = fewer
	if fewer then
		if #self.tweens > 0 then
			self:_look(self.night, true)
		end
		-- Mraky a lampiony zpět do klidové polohy.
		for _, c in self.clouds do
			c.model:PivotTo(c.base)
		end
		for _, l in self.lanterns do
			l.model:PivotTo(l.base)
		end
	end
end

return EnvironmentController
