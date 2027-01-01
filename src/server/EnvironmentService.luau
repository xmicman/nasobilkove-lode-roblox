--!strict
-- Okolí stolů: zátoka z Assets.zatoka a podle LobbyLayout tři ostrůvky obtížností s tabulemi,
-- lávkami a neviditelnou ohradou. Spouští se před TableService, ten pak staví stoly na palubách.
-- Ručně postavené věci se nemění: když ve Workspace už je Zatoka nebo GameTable, nic se nestaví.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local LobbyLayout = require(Shared:WaitForChild("LobbyLayout"))
local SpawnSpots = require(Shared:WaitForChild("SpawnSpots"))
local WorldPalette = require(Shared:WaitForChild("WorldPalette"))
local SignStyle = require(Shared:WaitForChild("SignStyle"))
local SignBoard = require(script.Parent.SignBoard)
local TableService = require(script.Parent.TableService)

local ENV_NAME = "Zatoka"
local BRIDGE_THICK = 0.4
local POST_SPACING = 6 -- odstup sloupků lávky
local RAIL_HEIGHT = 1.2 -- výška zábradlí nad lávkou
local SMALL = 6 -- drobnosti na cestě lávky (kameny, sloupky paluby) menší než tohle se odklidí

local EnvironmentService = {}

local started = false

-- Nová postava se přesune na volné místo na prostředním ostrůvku (SpawnSpots), ať nestojí v jiné.
-- Místa jsou v souřadnicích zátoky, výška a natočení podle místa Start.
local function moveToSpot(character: Model, model: Model, start: BasePart)
	local origin = model:GetPivot()
	local others: { SpawnSpots.Spot } = {}
	for _, player in Players:GetPlayers() do
		local other = player.Character
		if other and other ~= character and other.Parent then
			local p = origin:PointToObjectSpace(other:GetPivot().Position)
			table.insert(others, { x = p.X, z = p.Z })
		end
	end
	local spot = SpawnSpots.pick(SpawnSpots.layout(), others)
	local world = origin:PointToWorldSpace(Vector3.new(spot.x, 0, spot.z))
	character:PivotTo(start.CFrame.Rotation + Vector3.new(world.X, start.Position.Y + 3, world.Z))
end

-- Roblox postavu na Start postaví až po CharacterAdded, proto přesun o snímek později.
local function watchSpawns(model: Model, start: BasePart)
	local function added(character: Model)
		task.defer(function()
			if character.Parent then
				moveToSpot(character, model, start)
			end
		end)
	end
	local function watch(player: Player)
		player.CharacterAdded:Connect(added)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

local function spotFrame(spot: { x: number, z: number, yaw: number }, y: number?): CFrame
	return CFrame.new(spot.x, y or 0, spot.z) * CFrame.Angles(0, spot.yaw, 0)
end

local function part(name: string, size: Vector3, cf: CFrame, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Lávka: prkna v úrovni paluby, sloupky do vody a nízké zábradlí po stranách.
local function buildBridge(bridge: LobbyLayout.Bridge, wood: BasePart, parent: Instance)
	local model = Instance.new("Model")
	model.Name = "Lavka" .. bridge.level
	local frame = spotFrame(bridge)
	local deck = part("Prkna", Vector3.new(bridge.width, BRIDGE_THICK, bridge.length), frame * CFrame.new(0, -BRIDGE_THICK / 2, 0), model)
	deck.Material = Enum.Material.WoodPlanks
	deck.Color = wood.Color
	local posts = math.max(2, math.floor(bridge.length / POST_SPACING) + 1)
	for i = 0, posts - 1 do
		local z = -bridge.length / 2 + 0.5 + (bridge.length - 1) * i / (posts - 1)
		for _, side in { -1, 1 } do
			local x = side * (bridge.width / 2 - 0.25)
			local post = part("Sloupek", Vector3.new(0.5, 4.2 + RAIL_HEIGHT, 0.5), frame * CFrame.new(x, (RAIL_HEIGHT - 4.2) / 2, z), model)
			post.Material = Enum.Material.Wood
			post.Color = wood.Color:Lerp(Color3.new(0, 0, 0), 0.35)
		end
	end
	for _, side in { -1, 1 } do
		local rail = part("Zabradli", Vector3.new(0.35, 0.3, bridge.length), frame * CFrame.new(side * (bridge.width / 2 - 0.25), RAIL_HEIGHT, 0), model)
		rail.Material = Enum.Material.Wood
		rail.Color = wood.Color:Lerp(Color3.new(0, 0, 0), 0.2)
		rail.CanCollide = false
	end
	model.Parent = parent
end

-- Je bod (v souřadnicích zátoky) na cestě některé lávky?
local function onBridge(position: Vector3, bridges: { LobbyLayout.Bridge }): boolean
	for _, bridge in bridges do
		local x, z = LobbyLayout.rotate(-bridge.yaw, position.X - bridge.x, position.Z - bridge.z)
		if math.abs(x) < bridge.width / 2 + 1 and math.abs(z) < bridge.length / 2 + 2 then
			return true
		end
	end
	return false
end

-- Prostřední ostrůvek je model zátoky, k němu se přidají ostrůvky obtížností. Vše v souřadnicích
-- zátoky (pivot v počátku), na místo se celá zátoka posune až nakonec.
local function buildLobby(model: Model)
	local layout = LobbyLayout.build()

	-- Teplé barvy (WorldPalette) ještě před kopiemi ostrůvků a lávkami, ty je převezmou. Mění se jen Color.
	local parts: { BasePart } = {}
	local list: { WorldPalette.Part } = {}
	for _, name in WorldPalette.GROUPS do
		local group = model:FindFirstChild(name)
		if group then
			for _, item in group:GetDescendants() do
				if item:IsA("BasePart") then
					table.insert(parts, item)
					table.insert(list, {
						group = name,
						material = item.Material.Name,
						color = { r = item.Color.R, g = item.Color.G, b = item.Color.B },
					})
				end
			end
		end
	end
	for i, color in WorldPalette.plan(list) do
		parts[i].Color = Color3.new(color.r, color.g, color.b)
	end

	-- Drobnosti a sloupky paluby v cestě lávek pryč.
	for _, name in { "Drobnosti", "Paluba" } do
		local group = model:FindFirstChild(name)
		if group then
			for _, item in group:GetDescendants() do
				if item:IsA("BasePart") and item.Size.Magnitude < SMALL and onBridge(item.Position, layout.bridges) then
					item:Destroy()
				end
			end
		end
	end

	-- Maják s kopcem se odsune za ostrůvek Střední.
	local shift = Vector3.new(layout.lighthouseShift.x, 0, layout.lighthouseShift.z)
	local lighthouse = model:FindFirstChild("Majak")
	if lighthouse and lighthouse:IsA("Model") then
		local base = lighthouse:GetPivot().Position
		lighthouse:PivotTo(lighthouse:GetPivot() + shift)
		local horizon = model:FindFirstChild("Obzor")
		if horizon then
			for _, item in horizon:GetDescendants() do
				if item:IsA("BasePart") then
					local flat = Vector3.new(item.Position.X - base.X, 0, item.Position.Z - base.Z)
					if flat.Magnitude < 25 then
						item.CFrame += shift
					end
				end
			end
		end
	end

	-- Ohrada z LobbyLayout místo té z modelu (ta by zavřela lávky).
	local fence = model:FindFirstChild("Hranice")
	if fence then
		fence:Destroy()
	end
	local walls = Instance.new("Model")
	walls.Name = "Hranice"
	local height: number = Config.LOBBY.wallHeight
	for _, wall in layout.walls do
		local p = part("Hranice", Vector3.new(wall.length + 0.3, height, 0.6), spotFrame(wall, height / 2 - 1), walls)
		p.Transparency = 1
		p.CanTouch = false
		p.CastShadow = false
	end
	walls.Parent = model

	local islets = Instance.new("Folder")
	islets.Name = "Ostruvky"
	local deckPart = model:FindFirstChild("Paluba") and (model :: any).Paluba:FindFirstChildWhichIsA("BasePart")
	local wood: BasePart = deckPart or part("Drevo", Vector3.one, CFrame.new(), islets)
	for _, islet in layout.islets do
		local group = Instance.new("Model")
		group.Name = "Ostruvek" .. islet.level
		for _, name in { "Ostrov", "Paluba" } do
			local source = model:FindFirstChild(name)
			if source then
				source:Clone().Parent = group
			end
		end
		group.WorldPivot = CFrame.new()
		group:ScaleTo(islet.scale)
		group:PivotTo(spotFrame(islet))
		group:SetAttribute("Level", islet.level)
		group.Parent = islets
	end
	-- Tabule obtížnosti naproti lávce. Nápis a „× 2“ dosadí klient (WorldTexts) podle atributu Level.
	for _, plan in layout.boards do
		local built = SignBoard.build("level", "Tabule" .. plan.level, spotFrame(plan), islets, SignStyle.LEVEL_BARS[plan.level])
		built.model:SetAttribute("Level", plan.level)
		local gui = built.guis[1]
		local titleSize = SignStyle.TITLE_SIZE
		SignBoard.label(gui, "Nazev", UDim2.fromScale(0.04, 0.1), UDim2.fromScale(0.92, 0.42), titleSize)
		local row = Instance.new("Frame")
		row.Name = "Radek"
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromScale(0, 0.58)
		row.Size = UDim2.fromScale(1, 0.3)
		row.Parent = gui
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, 20)
		list.Parent = row
		local pixels = SignStyle.SUBTITLE_SIZE * SignStyle.PIXELS
		SignBoard.coin(row, pixels, 1)
		local coins = SignBoard.label(row, "Nasobek", UDim2.new(), UDim2.fromOffset(pixels * 2.4, pixels * 1.2), SignStyle.SUBTITLE_SIZE)
		coins.LayoutOrder = 2
		if built.medal then
			SignBoard.stars(built.medal, plan.level)
		end
		CollectionService:AddTag(gui, Config.TAG_LEVEL_BOARD)
	end
	-- Rozcestník uprostřed prostředního ostrůvku: šipka ke každé obtížnosti. Nápis dosadí klient
	-- (WorldTexts) podle atributu Level šipky, hvězdy jsou stejné ve všech jazycích.
	local post = layout.signpost
	local textSize = Config.SIGNS.arrow.textSize
	local pixels = textSize * SignStyle.PIXELS
	for _, gui in SignBoard.signpost(spotFrame({ x = post.x, z = post.z, yaw = 0 }), islets, post.arrows) do
		local model = gui:FindFirstAncestorWhichIsA("Model")
		local level = model and model:GetAttribute("Level")
		local row = Instance.new("Frame")
		row.Name = "Radek"
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromScale(0.06, 0)
		row.Size = UDim2.fromScale(0.88, 1)
		row.Parent = gui
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, pixels * 0.4)
		list.Parent = row
		for order, name in { "Nazev", "Hvezdy" } do
			local label = SignBoard.label(row, name, UDim2.new(), UDim2.fromOffset(0, pixels * 1.3), textSize)
			label.AutomaticSize = Enum.AutomaticSize.X
			label.TextWrapped = false
			label.LayoutOrder = order
			if name == "Hvezdy" and type(level) == "number" then
				label.Text = string.rep("★", level)
			end
		end
		CollectionService:AddTag(gui, Config.TAG_SIGNPOST)
	end
	for _, bridge in layout.bridges do
		buildBridge(bridge, wood, islets)
	end
	if not deckPart then
		wood:Destroy()
	end
	islets.Parent = model
	model:SetAttribute("Lobby", true)
end

function EnvironmentService.start()
	if started then
		return
	end
	started = true
	if Workspace:FindFirstChild(ENV_NAME) or Workspace:FindFirstChild("GameTable") then
		return
	end
	local x: number = Config.COVE_SPOT[1]
	local z: number = Config.COVE_SPOT[2]
	local floor = TableService.floorHeight(x, z)
	local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("zatoka")
	assert(source:IsA("Model"), "Assets.zatoka není Model")
	local model = source:Clone()
	model.Name = ENV_NAME
	model.WorldPivot = CFrame.new()
	buildLobby(model)
	model:PivotTo(CFrame.new(x, floor + Config.ENV_LIFT, z))
	model.Parent = Workspace

	-- Cizí místa pro začátek by zůstala pod hladinou. Vypnou se jen za běhu, uložené místo se nemění.
	local start = model:FindFirstChild("Start")
	for _, item in Workspace:GetDescendants() do
		if item:IsA("SpawnLocation") and item ~= start then
			item.Enabled = false
		end
	end
	-- Postavy, které se objevily dřív než zátoka, by stály pod hladinou. Přejdou na místa pro příchod.
	if start and start:IsA("BasePart") then
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character then
				moveToSpot(character, model, start)
			end
		end
		watchSpawns(model, start)
	end
end

return EnvironmentService
