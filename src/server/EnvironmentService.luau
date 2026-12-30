--!strict
-- Okolí stolu: zátoka s ostrůvkem z Assets.zatoka. Spouští se před TableService,
-- ten pak paprskem najde palubu a postaví stůl na ni.
-- Ručně postavené věci se nemění: když ve Workspace už je Zatoka nebo GameTable, nic se nestaví.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
local TableService = require(script.Parent.TableService)

local ENV_NAME = "Zatoka"

local EnvironmentService = {}

local started = false

-- Postava, která se objevila dřív než zátoka, by stála pod hladinou. Přesune se na Start.
local function moveToStart(character: Model, start: BasePart)
	character:PivotTo(start.CFrame + Vector3.new(0, 3, 0))
end

function EnvironmentService.start()
	if started then
		return
	end
	started = true
	if Workspace:FindFirstChild(ENV_NAME) or Workspace:FindFirstChild("GameTable") then
		return
	end
	local x: number = Config.TABLE_SPOT[1]
	local z: number = Config.TABLE_SPOT[2]
	local floor = TableService.floorHeight(x, z)
	local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("zatoka")
	assert(source:IsA("Model"), "Assets.zatoka není Model")
	local model = source:Clone()
	model.Name = ENV_NAME
	model.WorldPivot = CFrame.new()
	model:PivotTo(CFrame.new(x, floor + Config.ENV_LIFT, z))
	model.Parent = Workspace

	-- Cizí místa pro začátek by zůstala pod hladinou. Vypnou se jen za běhu, uložené místo se nemění.
	local start = model:FindFirstChild("Start")
	for _, item in Workspace:GetDescendants() do
		if item:IsA("SpawnLocation") and item ~= start then
			item.Enabled = false
		end
	end
	if start and start:IsA("BasePart") then
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character then
				moveToStart(character, start)
			end
		end
	end
end

return EnvironmentService
