--!strict
-- Klient u stolu: pozná z atributů TableId a Side, že hráč sedí, a spustí kameru, 3D stůl a obrazovku.
-- Míření zůstává jen tady, soupeř ani server ho nevidí.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local BoardModel = require(script.Parent.BoardModel)
local Board3D = require(script.Parent.Board3D)
local BoardFlat = require(script.Parent.BoardFlat)
local CameraController = require(script.Parent.CameraController)

local player = Players.LocalPlayer

type Session = {
	tableId: string,
	side: number,
	cleanup: () -> (),
}
local session: Session? = nil

-- Telefon: dotyková obrazovka s kratší stranou pod hranicí z Configu.
local function isPhone(): boolean
	local size = Workspace.CurrentCamera.ViewportSize
	return UserInputService.TouchEnabled and math.min(size.X, size.Y) < Config.PHONE_SHORT_SIDE
end

local function leaveSeat()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
		humanoid.Jump = true
	end
end

local function start(tableId: string, side: number)
	local model = Workspace:WaitForChild(tableId, 5)
	if not model or not model:IsA("Model") then
		warn(`Stůl {tableId} ve Workspace není.`)
		return
	end
	-- Mezitím mohl hráč vstát.
	if player:GetAttribute("TableId") ~= tableId or player:GetAttribute("Side") ~= side then
		return
	end

	local state = BoardModel.new(Config.GRID_SIZE)
	local board3d = Board3D.new(model, side)
	local flat: any
	local phone = isPhone()

	local function render()
		board3d:render(state)
		flat:render(state)
	end

	flat = BoardFlat.new({
		onTap = function(row: number, col: number)
			if BoardModel.tap(state, row, col) then
				render()
			end
		end,
		onFlip = function(flip: boolean)
			if BoardModel.setFlip(state, flip) then
				render()
			end
		end,
		onLeave = leaveSeat,
	})
	flat:setPhone(phone)
	render()
	CameraController.sit(model, side)

	local connections: { RBXScriptConnection } = {}
	-- Na počítači se míří přímo na 3D stole, na telefonu jen na ploché mřížce.
	table.insert(
		connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if processed or phone then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local row, col = board3d:pick(Vector2.new(input.Position.X, input.Position.Y))
			if row and col and BoardModel.tap(state, row, col) then
				render()
			end
		end)
	)
	table.insert(
		connections,
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local now = isPhone()
			if now ~= phone then
				phone = now
				flat:setPhone(phone)
				render()
			end
		end)
	)

	session = {
		tableId = tableId,
		side = side,
		cleanup = function()
			for _, connection in connections do
				connection:Disconnect()
			end
			board3d:destroy()
			flat:destroy()
			CameraController.stand()
		end,
	}
end

local function stop()
	local current = session
	session = nil
	if current then
		current.cleanup()
	end
end

-- Atributy nastavuje server při usednutí a maže při odchodu nebo obnovení postavy.
local busy = false
local function update()
	if busy then
		return
	end
	busy = true
	while true do
		local tableId = player:GetAttribute("TableId")
		local side = player:GetAttribute("Side")
		local seated = typeof(tableId) == "string" and (side == 1 or side == 2)
		local current = session
		if current and seated and current.tableId == tableId and current.side == side then
			break
		end
		stop()
		if not seated then
			break
		end
		start(tableId :: string, side :: number)
		-- start mohl čekat na stůl, mezitím se atributy mohly změnit, proto se kontroluje znovu.
		if player:GetAttribute("TableId") == tableId and player:GetAttribute("Side") == side then
			break
		end
	end
	busy = false
end

player:GetAttributeChangedSignal("TableId"):Connect(update)
player:GetAttributeChangedSignal("Side"):Connect(update)
task.spawn(update)
