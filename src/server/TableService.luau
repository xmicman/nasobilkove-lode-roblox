--!strict
-- Hrací stůl ve světě: zajistí stůl GameTable se sedadly Seat1 a Seat2
-- a hráčům u stolu nastaví atributy TableId (jméno stolu) a Side (1 nebo 2).
-- Ručně postavený stůl se nemění. Míření řeší klient, server tu nic nepřijímá.
-- Ostatní služby se ptají přes occupant, level a onChange.
-- Dokud hráč sedí, má vypnutý skok, aby ho mezerník ani tlačítko skoku nezvedly.
-- Od stolu odchází přes leave (tlačítko Odejít), obnovením postavy nebo odpojením.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local TABLE_NAME = "GameTable"
local SEAT_SIZE = Vector3.new(2, 0.2, 2)
local RAY_TOP = 500 -- odkud se hledá podlaha

local TableService = {}

local started = false

-- Sedadlo a hráč, který na něm právě sedí podle tohoto serveru.
type SeatInfo = {
	seat: Seat,
	side: number,
	tableId: string,
	player: Player?,
	humanoid: Humanoid?, -- komu je vypnutý skok
}

local seats: { SeatInfo } = {}
local tables: { [string]: Instance } = {}

export type ChangeCallback = (tableId: string, side: number, player: Player?) -> ()
local listeners: { ChangeCallback } = {}

-- Oznámí změnu obsazení sedadla všem posluchačům.
local function notify(info: SeatInfo)
	for _, callback in listeners do
		task.spawn(callback, info.tableId, info.side, info.player)
	end
end

local function findSeat(model: Instance, name: string): Seat?
	local found = model:FindFirstChild(name, true)
	if found and found:IsA("Seat") then
		return found
	end
	return nil
end

-- Rámec strany vůči středu stolu: strana 1 sedí na +Z, strana 2 je otočená o 180°.
local function sideFrame(side: number): CFrame
	if side == 2 then
		return CFrame.Angles(0, math.pi, 0)
	end
	return CFrame.new()
end

-- Výška podlahy v bodě (x, z): první díl shora, který jde trefit paprskem. Postavy se přeskočí.
local function floorHeight(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	params.FilterDescendantsInstances = characters
	local result = Workspace:Raycast(Vector3.new(x, RAY_TOP, z), Vector3.new(0, -RAY_TOP * 2, 0), params)
	if result then
		return result.Position.Y
	end
	return 0
end

local function buildTable(): Model
	local assets = ReplicatedStorage:WaitForChild("Assets")
	local tableModel = (assets:WaitForChild("stul") :: Model):Clone()
	tableModel.Name = TABLE_NAME
	tableModel.WorldPivot = CFrame.new()

	-- Čísla na okrajích mřížky kreslí klient podle své strany.
	for _, child in tableModel:GetChildren() do
		if child.Name == "Popisek" then
			child:Destroy()
		end
	end

	local chairs = assets:WaitForChild("zidle")
	local chairNames = { "modra", "oranzova" }
	for side = 1, 2 do
		local chair = (chairs:WaitForChild(chairNames[side]) :: Model):Clone()
		chair.Name = "Zidle" .. side
		chair.WorldPivot = CFrame.new()
		-- Židle kouká k -Z, takže s rámcem strany míří ke stolu.
		chair:PivotTo(sideFrame(side) * CFrame.new(0, 0, Config.CHAIR_DISTANCE))

		local seat = Instance.new("Seat")
		seat.Name = "Seat" .. side
		seat.Anchored = true
		seat.Transparency = 1
		seat.CanCollide = false
		seat.Size = SEAT_SIZE
		seat.CFrame = chair:GetPivot() * CFrame.new(0, Config.SEAT_HEIGHT, 0)
		seat.Parent = chair

		chair.Parent = tableModel
	end

	local x: number = Config.TABLE_SPOT[1]
	local z: number = Config.TABLE_SPOT[2]
	tableModel:PivotTo(CFrame.new(x, floorHeight(x, z), z))
	tableModel.Parent = Workspace
	return tableModel
end

local function clearAttributes(info: SeatInfo, player: Player)
	-- Smaže atributy jen tehdy, když pořád patří tomuto sedadlu.
	if player:GetAttribute("TableId") == info.tableId and player:GetAttribute("Side") == info.side then
		player:SetAttribute("TableId", nil)
		player:SetAttribute("Side", nil)
	end
end

-- Vypne skok sedícímu humanoidovi. Původní hodnoty si uloží do jeho atributů.
local function holdJump(humanoid: Humanoid)
	if humanoid:GetAttribute("SeatJumpHeight") == nil then
		humanoid:SetAttribute("SeatJumpHeight", humanoid.JumpHeight)
		humanoid:SetAttribute("SeatJumpPower", humanoid.JumpPower)
	end
	humanoid.JumpHeight = 0
	humanoid.JumpPower = 0
end

-- Vrátí skok, který holdJump vypnul. Obnovená postava má nového humanoida, ten se nemění.
local function releaseJump(humanoid: Humanoid)
	local height = humanoid:GetAttribute("SeatJumpHeight")
	local power = humanoid:GetAttribute("SeatJumpPower")
	if type(height) == "number" then
		humanoid.JumpHeight = height
	end
	if type(power) == "number" then
		humanoid.JumpPower = power
	end
	humanoid:SetAttribute("SeatJumpHeight", nil)
	humanoid:SetAttribute("SeatJumpPower", nil)
end

local function onOccupantChanged(info: SeatInfo)
	local humanoid = info.seat.Occupant
	if info.humanoid ~= humanoid then
		if info.humanoid then
			releaseJump(info.humanoid)
		end
		info.humanoid = humanoid
		if humanoid then
			holdJump(humanoid)
		end
	end
	local player: Player? = nil
	if humanoid and humanoid.Parent then
		player = Players:GetPlayerFromCharacter(humanoid.Parent)
	end

	local previous = info.player
	if previous and previous ~= player then
		clearAttributes(info, previous)
	end

	info.player = player
	if player then
		player:SetAttribute("TableId", info.tableId)
		player:SetAttribute("Side", info.side)
	end
	if previous ~= player then
		notify(info)
	end
end

local function watchSeat(seat: Seat, side: number, tableId: string)
	local info: SeatInfo = { seat = seat, side = side, tableId = tableId, player = nil, humanoid = nil }
	table.insert(seats, info)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		onOccupantChanged(info)
	end)
	onOccupantChanged(info)
end

-- Uvolní sedadla, na kterých sedí daná postava nebo hráč.
local function release(player: Player, character: Model?)
	for _, info in seats do
		if character then
			local weld = info.seat:FindFirstChild("SeatWeld")
			if weld and weld:IsA("Weld") and weld.Part1 and weld.Part1:IsDescendantOf(character) then
				weld:Destroy()
			end
		end
		if info.player == player then
			info.player = nil
			clearAttributes(info, player)
			notify(info)
		end
	end
end

local function watchPlayer(player: Player)
	player.CharacterRemoving:Connect(function(character: Model)
		release(player, character)
	end)
end

-- Hráč, který podle serveru sedí na dané straně stolu.
function TableService.occupant(tableId: string, side: number): Player?
	for _, info in seats do
		if info.tableId == tableId and info.side == side then
			return info.player
		end
	end
	return nil
end

-- Obtížnost stolu z atributu Level (celé číslo 1 až počet stolů v Config), jinak 1. Jen se čte.
function TableService.level(tableId: string): number
	local model = tables[tableId]
	local value = if model then model:GetAttribute("Level") else nil
	if type(value) == "number" and value % 1 == 0 and value >= 1 and value <= #Config.TABLES then
		return value
	end
	return 1
end

-- Zvedne hráče od stolu (tlačítko Odejít). Vrací true, když opravdu seděl.
function TableService.leave(player: Player): boolean
	local character = player.Character
	local left = false
	for _, info in seats do
		if info.player == player and character then
			local weld = info.seat:FindFirstChild("SeatWeld")
			if weld and weld:IsA("Weld") and weld.Part1 and weld.Part1:IsDescendantOf(character) then
				weld:Destroy()
				left = true
			end
		end
	end
	return left
end

-- Zavolá callback po každém usednutí i uvolnění sedadla (player je nil, když se uvolnilo).
function TableService.onChange(callback: ChangeCallback)
	table.insert(listeners, callback)
end

TableService.floorHeight = floorHeight

function TableService.start()
	if started then
		return
	end
	started = true

	local tableModel = Workspace:FindFirstChild(TABLE_NAME)
	if tableModel then
		local seat1 = findSeat(tableModel, "Seat1")
		local seat2 = findSeat(tableModel, "Seat2")
		if not (seat1 and seat2) then
			warn("Stůl GameTable nemá sedadla Seat1 a Seat2. Nechávám ho beze změny.")
			return
		end
	else
		tableModel = buildTable()
	end
	assert(tableModel, "stůl")

	local tableId = tableModel.Name
	tables[tableId] = tableModel
	for side = 1, 2 do
		local seat = findSeat(tableModel, "Seat" .. side)
		if seat then
			watchSeat(seat, side, tableId)
		end
	end

	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		release(player, player.Character)
	end)
end

return TableService
