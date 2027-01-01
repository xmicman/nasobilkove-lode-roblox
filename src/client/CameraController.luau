--!strict
-- Kamera u stolu: po usednutí plynule najede nad stůl ze strany hráče, po odchodu se vrátí za postavu.
-- Během sezení je CameraType Scriptable, aby se šikmá kamera nezasekla o okolí.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local CameraController = {}

-- Návrat za postavu: kousek za záda a nad hlavu, zhruba jako běžná kamera.
local BEHIND: number = Config.CAMERA_BEHIND
local ABOVE: number = Config.CAMERA_ABOVE

local current: Tween? = nil
-- Každé volání zvýší číslo, starší tween pak už nic nepřepne.
local generation = 0

local function seconds(): number
	-- Spec chce najetí do jedné sekundy.
	return math.clamp(Config.CAMERA_SECONDS, 0, 0.95)
end

local function stop()
	generation += 1
	local tween = current
	current = nil
	if tween then
		tween:Cancel()
	end
end

local function vector(list: { number }): Vector3
	return Vector3.new(list[1], list[2], list[3])
end

local function play(camera: Camera, goal: CFrame, done: (() -> ())?)
	local mine = generation
	local tween = TweenService:Create(
		camera,
		TweenInfo.new(seconds(), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = goal }
	)
	current = tween
	tween.Completed:Connect(function(playbackState: Enum.PlaybackState)
		if mine ~= generation then
			return
		end
		current = nil
		if done and playbackState == Enum.PlaybackState.Completed then
			done()
		end
	end)
	tween:Play()
end

local function humanoidOf(): Humanoid?
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

-- Běžná kamera za postavou. Když postava zrovna není, nastaví ji Roblox sám, až se objeví.
-- Zorný úhel před usednutím, vrátí se při vstání.
local savedFov: number? = nil
local function restoreFov(camera: Camera)
	if savedFov then
		camera.FieldOfView = savedFov
		savedFov = nil
	end
end

local function release(camera: Camera)
	restoreFov(camera)
	camera.CameraType = Enum.CameraType.Custom
	local humanoid = humanoidOf()
	if humanoid then
		camera.CameraSubject = humanoid
	end
end

export type View = "enemy" | "own"
-- Volná část obrazovky jako podíl 0..1 (x0, y0 levý horní roh, x1, y1 pravý dolní).
export type Rect = { x0: number, y0: number, x1: number, y1: number }

local shown: string? = nil

-- Obdélník, který zabírají rohy desky na obrazovce, když kamera stojí v cf (vůči stolu).
local function bounds(cf: CFrame, corners: { Vector3 }, tanV: number, aspect: number): (number, number, number, number)
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, corner in corners do
		local p = cf:PointToObjectSpace(corner)
		local depth = math.max(-p.Z, 0.01)
		local x = 0.5 + p.X / depth / (2 * tanV * aspect)
		local y = 0.5 - p.Y / depth / (2 * tanV)
		x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
	end
	return x0, y0, x1, y1
end

-- Kamera ve vzdálenosti dist, posunutá kolmo na pohled tak, aby deska byla uprostřed volné části.
-- Posun kamery doprava posune obraz doleva, nahoru obraz dolů. Perspektiva posun zkreslí, proto pár kol.
local function centered(center: Vector3, dir: Vector3, dist: number, corners: { Vector3 }, free: Rect, tanV: number, aspect: number): CFrame
	local cf = CFrame.lookAt(center - dir * dist, center)
	for _ = 1, 4 do
		local x0, y0, x1, y1 = bounds(cf, corners, tanV, aspect)
		local dx = (free.x0 + free.x1) / 2 - (x0 + x1) / 2
		local dy = (free.y0 + free.y1) / 2 - (y0 + y1) / 2
		cf += cf.RightVector * (-dx * 2 * dist * tanV * aspect) + cf.UpVector * (dy * 2 * dist * tanV)
	end
	return cf
end

-- Kamera, ze které deska vyplní volnou část obrazovky. Směr pohledu je z Configu,
-- vzdálenost se najde půlením.
local function framed(own: boolean, free: Rect, camera: Camera): CFrame
	local half = Config.PLATE_SIZE / 2
	local center = Vector3.new(0, Config.PLATE_TOP, if own then Config.PLATE_Z else -Config.PLATE_Z)
	local corners = {}
	for _, d in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		table.insert(corners, center + Vector3.new(d[1] * half, 0, d[2] * half))
	end
	local from = vector(if own then Config.CAMERA_OWN_OFFSET else Config.CAMERA_OFFSET)
	local to = vector(if own then Config.CAMERA_OWN_TARGET else Config.CAMERA_TARGET)
	local dir = (to - from).Unit
	local viewport = camera.ViewportSize
	local aspect = viewport.X / math.max(viewport.Y, 1)
	local tanV = math.tan(math.rad(camera.FieldOfView) / 2)
	local fill = Config.CAMERA_FILL
	local freeW, freeH = free.x1 - free.x0, free.y1 - free.y0

	local near, far = 1, 150 -- při úzkém zorném úhlu je kamera až asi 40 studů od desky
	for _ = 1, 24 do
		local dist = (near + far) / 2
		local x0, y0, x1, y1 = bounds(centered(center, dir, dist, corners, free, tanV, aspect), corners, tanV, aspect)
		if x1 - x0 <= freeW * fill and y1 - y0 <= freeH * fill then
			far = dist
		else
			near = dist
		end
	end
	return centered(center, dir, far, corners, free, tanV, aspect)
end

-- Najede nad moře soupeře ("enemy") nebo nad vlastní moře ("own") ze strany hráče
-- tak, aby deska ležela ve volné části obrazovky (bez panelů).
function CameraController.sit(tableModel: Model, side: number, view: View?, free: Rect?)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local which: View = view or "enemy"
	local rect: Rect = free or { x0 = 0, y0 = 0, x1 = 1, y1 = 1 }
	local viewport = camera.ViewportSize
	-- Render volá sit po každé změně; stejný pohled (i rozjetý přesun) se nespouští znovu.
	local key = string.format(
		"%s %d %d %.2f %.2f %.2f %.2f",
		which,
		viewport.X,
		viewport.Y,
		rect.x0,
		rect.y0,
		rect.x1,
		rect.y1
	)
	if shown == key and camera.CameraType == Enum.CameraType.Scriptable then
		return
	end
	stop()
	shown = key
	local frame = tableModel:GetPivot()
	if side == 2 then
		frame *= CFrame.Angles(0, math.pi, 0)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	-- Úzký zorný úhel: deska mimo střed obrazovky se nezkosí (kamera je dál a míří skoro kolmo).
	if savedFov == nil then
		savedFov = camera.FieldOfView
	end
	local aside = math.abs((rect.x0 + rect.x1) / 2 - 0.5) > Config.CAMERA_SIDE_OFFSET
	camera.FieldOfView = if aside then Config.CAMERA_FOV_SIDE else Config.CAMERA_FOV
	play(camera, frame * framed(which == "own", rect, camera))
end

-- Otřes kamery při zásahu: každý snímek malý náhodný posun, který se příště zase odečte,
-- takže kamera po otřesu skončí tam, kam ji poslal sit (i během rozjetého přesunu).
local shakeUntil = 0
local shakeOffset = CFrame.identity
local SHAKE_STEP = "NasobilkoveLodeOtres"
function CameraController.shake(seconds: number)
	shakeUntil = math.max(shakeUntil, os.clock() + seconds)
	if shakeOffset ~= CFrame.identity then
		return -- otřes už běží, jen se prodlouží
	end
	shakeOffset = CFrame.new(0, 0, 0.0001)
	RunService:BindToRenderStep(SHAKE_STEP, Enum.RenderPriority.Camera.Value + 1, function()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local base = camera.CFrame * shakeOffset:Inverse()
		if os.clock() >= shakeUntil or camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CFrame = base
			shakeOffset = CFrame.identity
			RunService:UnbindFromRenderStep(SHAKE_STEP)
			return
		end
		local size = Config.SHAKE_SIZE
		shakeOffset = CFrame.new((math.random() * 2 - 1) * size, (math.random() * 2 - 1) * size, 0)
		camera.CFrame = base * shakeOffset
	end)
end

function CameraController.stand()
	local camera = Workspace.CurrentCamera
	shown = nil
	if not camera then
		return
	end
	stop()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or camera.CameraType ~= Enum.CameraType.Scriptable then
		-- Postava zmizela (obnovuje se) nebo kamera už je běžná: hned zpět bez animace.
		release(camera)
		return
	end
	restoreFov(camera)
	local focus = root.Position + Vector3.new(0, 1.5, 0)
	local back = root.CFrame.LookVector * -BEHIND + Vector3.new(0, ABOVE, 0)
	play(camera, CFrame.lookAt(focus + back, focus), function()
		release(camera)
	end)
end

return CameraController
