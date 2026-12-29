--!strict
-- Kamera u stolu: po usednutí plynule najede nad stůl ze strany hráče, po odchodu se vrátí za postavu.
-- Během sezení je CameraType Scriptable, aby se šikmá kamera nezasekla o okolí.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
local function release(camera: Camera)
	camera.CameraType = Enum.CameraType.Custom
	local humanoid = humanoidOf()
	if humanoid then
		camera.CameraSubject = humanoid
	end
end

function CameraController.sit(tableModel: Model, side: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	stop()
	local frame = tableModel:GetPivot()
	if side == 2 then
		frame *= CFrame.Angles(0, math.pi, 0)
	end
	local position = frame * vector(Config.CAMERA_OFFSET)
	local target = frame * vector(Config.CAMERA_TARGET)
	camera.CameraType = Enum.CameraType.Scriptable
	play(camera, CFrame.lookAt(position, target))
end

function CameraController.stand()
	local camera = Workspace.CurrentCamera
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
	local focus = root.Position + Vector3.new(0, 1.5, 0)
	local back = root.CFrame.LookVector * -BEHIND + Vector3.new(0, ABOVE, 0)
	play(camera, CFrame.lookAt(focus + back, focus), function()
		release(camera)
	end)
end

return CameraController
