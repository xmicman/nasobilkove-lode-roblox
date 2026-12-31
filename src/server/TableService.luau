--!strict
-- Hrací stoly ve světě: šest stolů na ostrůvcích zátoky podle LobbyLayout (dva od každé obtížnosti,
-- obtížnost v atributu Level), nebo jeden ručně postavený GameTable, který se nemění.
-- Každý stůl má sedadla Seat1 a Seat2, postavené stoly i molo u každé židle a cedulku.
-- Hráčům u stolu nastaví atributy TableId (jméno stolu) a Side (1 nebo 2).
-- Míření řeší klient, server tu nic nepřijímá. Ostatní služby se ptají přes occupant, level a onChange,
-- cedulku a mola mění setStatus podle stavu partie (TableMatch).
-- Dokud hráč sedí, má vypnutý skok, aby ho mezerník ani tlačítko skoku nezvedly.
-- Od stolu odchází přes leave (tlačítko Odejít), obnovením postavy nebo odpojením.
-- Na sedadle, za které hraje počítač, sedí postava počítače se jménem s „(AI)“ (TableSign.computerSeats).
-- Postava není hráč, TableMatch ji vidí jako prázdné sedadlo, ale nikdo jiný si tam nesedne.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local LobbyLayout = require(Shared:WaitForChild("LobbyLayout"))
local TableSign = require(Shared:WaitForChild("TableSign"))

local MANUAL_TABLE = "GameTable"
local SEAT_SIZE = Vector3.new(2, 0.2, 2)
local RAY_TOP = 500 -- odkud se hledá podlaha
local MOLO_RAY = 20 -- jak vysoko nad palubou začíná paprsek, který hledá zem pod molem
local SHIP_GAP = 0.4 -- lodě na molu od sebe dělí aspoň taková mezera (podél osy Z modelu)
local SIGN_PIXELS = 50
local SIGN_BOARD = Color3.fromRGB(255, 247, 230)
local SIGN_TEXT = Color3.fromRGB(40, 52, 74)
local SIGN_POST = Color3.fromRGB(120, 84, 52)
local COMPUTER_SKIN = Color3.fromRGB(234, 184, 146)
local COMPUTER_COAT = Color3.fromRGB(33, 50, 92)
local COMPUTER_SLEEVES = Color3.fromRGB(240, 240, 240)
local SIT_ANIMATION = "rbxassetid://2506281703" -- sezení z výchozích animací R15
local SIT_TRIES = 5 -- kolikrát zkusit posadit postavu, když sedadlo ještě drží odešlého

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

-- Loď na molu: díly, jejich průhlednost a nápisy, aby šla schovat a zase ukázat.
type MoloShip = { length: number, parts: { [BasePart]: number }, guis: { SurfaceGui } }
-- Ozdoby postaveného stolu: texty cedulky a lodě na molech obou stran.
type Decor = { labels: { TextLabel }, molos: { [number]: { MoloShip } }, signature: string }

local seats: { SeatInfo } = {}
local tables: { [string]: Instance } = {}
local decors: { [string]: Decor } = {}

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

local function spotFrame(base: CFrame, spot: { x: number, z: number, yaw: number }, y: number?): CFrame
	return base * CFrame.new(spot.x, y or 0, spot.z) * CFrame.Angles(0, spot.yaw, 0)
end

-- Model postaví na zem: spodek jeho kvádru bude ve výšce cf.Y.
local function placeOnFloor(model: Model, cf: CFrame)
	model:PivotTo(cf)
	local box, size = model:GetBoundingBox()
	local bottom = box.Position.Y - size.Y / 2
	model:PivotTo(cf + Vector3.new(0, cf.Y - bottom, 0))
end

-- Stůl se dvěma židlemi a sedadly. frame: střed stolu na podlaze, strana 1 sedí na místní +Z.
local function buildTable(name: string, frame: CFrame): Model
	local assets = ReplicatedStorage:WaitForChild("Assets")
	local tableModel = (assets:WaitForChild("stul") :: Model):Clone()
	tableModel.Name = name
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

	tableModel:PivotTo(frame)
	return tableModel
end

-- Molo s loděmi u židle. Lodě se poznají podle mezer mezi díly podél osy Z modelu,
-- nejdelší z nich má délku 3, ostatní 2.
local function buildMolo(frame: CFrame, parent: Instance): { MoloShip }
	local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("molo") :: Model
	local molo = source:Clone()
	molo.Name = "Molo"
	local items: { BasePart } = {}
	for _, item in molo:GetChildren() do
		if item:IsA("BasePart") and item.Material ~= Enum.Material.Wood then
			table.insert(items, item)
		end
	end
	table.sort(items, function(a: BasePart, b: BasePart): boolean
		return a.Position.Z < b.Position.Z
	end)
	local groups: { { BasePart } } = {}
	local last = -math.huge
	for _, item in items do
		if item.Position.Z - last > SHIP_GAP or #groups == 0 then
			table.insert(groups, {})
		end
		table.insert(groups[#groups], item)
		last = item.Position.Z
	end
	local spans: { number } = {}
	local longest = 1
	for i, group in groups do
		local lo, hi = math.huge, -math.huge
		for _, item in group do
			lo = math.min(lo, item.Position.X - item.Size.X / 2)
			hi = math.max(hi, item.Position.X + item.Size.X / 2)
		end
		spans[i] = hi - lo
		if spans[i] > spans[longest] then
			longest = i
		end
	end
	molo:ScaleTo(Config.LOBBY.moloScale)
	placeOnFloor(molo, frame)
	-- Na písek nebo palubu pod molem: nejnižší zásah ze středu a rohů, aby nevisel ve vzduchu.
	local box, size = molo:GetBoundingBox()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local characters: { Instance } = { molo, parent }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	local ground: number? = nil
	for _, s in { { 0, 0 }, { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local at = box * Vector3.new(s[1] * size.X * 0.45, 0, s[2] * size.Z * 0.45)
		local hit = Workspace:Raycast(Vector3.new(at.X, frame.Y + MOLO_RAY, at.Z), Vector3.new(0, -2 * MOLO_RAY, 0), params)
		if hit then
			ground = math.min(ground or math.huge, hit.Position.Y)
		end
	end
	if ground then
		placeOnFloor(molo, frame + Vector3.new(0, ground - frame.Y, 0))
	else
		warn(`Pod molem {parent.Name} není zem. Nechávám ho ve výšce paluby.`)
	end
	-- Molem jde projít.
	for _, item in molo:GetDescendants() do
		if item:IsA("BasePart") then
			item.CanCollide = false
		end
	end
	molo.Parent = parent

	local ships: { MoloShip } = {}
	for i, group in groups do
		local ship: MoloShip = { length = if i == longest then 3 else 2, parts = {}, guis = {} }
		for _, item in group do
			item.CanCollide = false
			ship.parts[item] = item.Transparency
			for _, gui in item:GetDescendants() do
				if gui:IsA("SurfaceGui") then
					table.insert(ship.guis, gui)
				end
			end
		end
		table.insert(ships, ship)
	end
	-- Délka 3 první, aby se při ubývání schovávaly od konce stejné lodě.
	table.sort(ships, function(a: MoloShip, b: MoloShip): boolean
		return a.length > b.length
	end)
	return ships
end

-- Cedulka na sloupku: deska s textem z obou stran.
local function buildSign(frame: CFrame, parent: Instance): { TextLabel }
	local lobby = Config.LOBBY
	local width: number, height: number = lobby.signSize[1], lobby.signSize[2]
	local model = Instance.new("Model")
	model.Name = "Cedulka"
	local board = Instance.new("Part")
	board.Name = "Deska"
	board.Anchored = true
	board.CanCollide = false
	board.CastShadow = false
	board.Size = Vector3.new(width, height, 0.2)
	board.CFrame = frame * CFrame.new(0, lobby.signY, 0)
	board.Color = SIGN_BOARD
	board.Material = Enum.Material.SmoothPlastic
	board.Parent = model
	local post = Instance.new("Part")
	post.Name = "Sloupek"
	post.Anchored = true
	post.Size = Vector3.new(0.4, lobby.signY - height / 2, 0.4)
	post.CFrame = frame * CFrame.new(0, (lobby.signY - height / 2) / 2, 0)
	post.Color = SIGN_POST
	post.Material = Enum.Material.Wood
	post.Parent = model
	local labels: { TextLabel } = {}
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = SIGN_PIXELS
		gui.LightInfluence = 0
		gui.AutoLocalize = false
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Name = "Text"
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.Size = UDim2.fromScale(0.94, 0.8)
		label.FontFace = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
		label.TextColor3 = SIGN_TEXT
		label.TextScaled = true
		label.Text = ""
		-- Text podle jazyka hráče dosadí klient (WorldTexts) podle atributu SignCode.
		label:SetAttribute("SignCode", "free")
		CollectionService:AddTag(label, Config.TAG_SIGN)
		label.Parent = gui
		table.insert(labels, label)
	end
	model.Parent = parent
	return labels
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

-- Nastaví cedulku a lodě na molech podle stavu stolu (TableMatch, env.onStatus).
-- ---------- Postava počítače ----------

-- Postava, která sedí (nebo blokuje sedadlo, když šablona nejde vytvořit).
type Computer = { name: string, seat: Seat, model: Model? }

local template: Model? = nil
local templateState: "none" | "loading" | "ready" = "none"
local computers: { [string]: { [number]: Computer } } = {}
local wanted: { [string]: { string } } = {}
local syncing: { [string]: boolean } = {}
local dirty: { [string]: boolean } = {}

-- Šablona postavy: R15 jen s barvami těla, bez věcí z katalogu. Poprvé chvíli trvá (yield).
local function computerTemplate(): Model?
	while templateState == "loading" do
		task.wait()
	end
	if templateState == "ready" then
		return template
	end
	templateState = "loading"
	local ok, result = pcall(function(): Model
		local description = Instance.new("HumanoidDescription")
		description.HeadColor = COMPUTER_SKIN
		description.TorsoColor = COMPUTER_COAT
		description.LeftArmColor = COMPUTER_SLEEVES
		description.RightArmColor = COMPUTER_SLEEVES
		description.LeftLegColor = COMPUTER_COAT
		description.RightLegColor = COMPUTER_COAT
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if ok and result then
		result.Name = "Pocitac"
		local animate = result:FindFirstChild("Animate")
		if animate then
			animate:Destroy()
		end
		for _, item in result:GetDescendants() do
			if item:IsA("BasePart") then
				item.CanCollide = false
				item.CanQuery = false
				item.CanTouch = false
				item.Massless = true
			end
		end
		local humanoid = result:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
			if not humanoid:FindFirstChildOfClass("Animator") then
				Instance.new("Animator").Parent = humanoid
			end
		end
		template = result
	else
		warn(`Postava počítače nejde vytvořit, sedadla počítače se jen zablokují: {result}`)
	end
	templateState = "ready"
	return template
end

local function seatFor(tableId: string, side: number): Seat?
	for _, info in seats do
		if info.tableId == tableId and info.side == side then
			return info.seat
		end
	end
	return nil
end

-- Posadí postavu. Dokud sedadlo drží odešlého hráče, zkouší to znovu.
local function sitDown(seat: Seat, model: Model, humanoid: Humanoid, tries: number)
	if model.Parent == nil or seat.Occupant == humanoid then
		return
	end
	model:PivotTo(seat.CFrame * CFrame.new(0, 2, 0))
	seat:Sit(humanoid)
	if tries > 1 then
		task.delay(0.2, sitDown, seat, model, humanoid, tries - 1)
	end
end

local function placeComputer(tableId: string, side: number, name: string, base: Model?): Computer?
	local seat = seatFor(tableId, side)
	if not seat then
		return nil
	end
	local model = if base then base:Clone() else nil
	local humanoid = if model then model:FindFirstChildOfClass("Humanoid") else nil
	if not model or not humanoid then
		-- Bez postavy aspoň nikoho nepustit na sedadlo počítače.
		seat.Disabled = true
		return { name = name, seat = seat, model = nil }
	end
	model.Name = "Pocitac" .. side
	-- Jméno podle jazyka hráče nastaví klient (WorldTexts) lokálně podle atributu Captain.
	humanoid.DisplayName = "(AI)"
	model:SetAttribute("Captain", name)
	CollectionService:AddTag(model, Config.TAG_CAPTAIN)
	model:PivotTo(seat.CFrame * CFrame.new(0, 2, 0))
	model.Parent = tables[tableId] or Workspace
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator then
		local animation = Instance.new("Animation")
		animation.AnimationId = SIT_ANIMATION
		local ok, track = pcall(function(): AnimationTrack
			return animator:LoadAnimation(animation)
		end)
		if ok and track then
			track.Looped = true
			track:Play(0)
		end
	end
	sitDown(seat, model, humanoid, SIT_TRIES)
	return { name = name, seat = seat, model = model }
end

local function removeComputer(computer: Computer)
	if computer.model then
		computer.model:Destroy()
	else
		computer.seat.Disabled = false
	end
end

-- Srovná postavy u stolu s posledním přáním (wanted). Běží v samostatném vlákně, šablona může čekat.
local function syncComputers(tableId: string)
	if syncing[tableId] then
		dirty[tableId] = true
		return
	end
	syncing[tableId] = true
	repeat
		dirty[tableId] = false
		local names = wanted[tableId] or { "", "" }
		local needed = names[1] ~= "" or names[2] ~= ""
		local base = if needed then computerTemplate() else nil
		names = wanted[tableId] or { "", "" } -- mezitím se mohlo změnit
		local current = computers[tableId]
		if not current then
			current = {}
			computers[tableId] = current
		end
		for side = 1, 2 do
			local computer = current[side]
			if computer and computer.name ~= names[side] then
				removeComputer(computer)
				current[side] = nil
				computer = nil
			end
			if not computer and names[side] ~= "" then
				current[side] = placeComputer(tableId, side, names[side], base)
			end
		end
	until not dirty[tableId]
	syncing[tableId] = false
end

function TableService.setStatus(tableId: string, status: TableSign.Status)
	local names = TableSign.computerSeats(status)
	local previous = wanted[tableId]
	if not previous or previous[1] ~= names[1] or previous[2] ~= names[2] then
		wanted[tableId] = names
		task.spawn(syncComputers, tableId)
	end
	local decor = decors[tableId]
	if not decor then
		return
	end
	local signature = TableSign.signature(status)
	if decor.signature == signature then
		return
	end
	decor.signature = signature
	local code = TableSign.code(status)
	for _, label in decor.labels do
		label:SetAttribute("SignCode", code)
	end
	for side, ships in decor.molos do
		local left = TableSign.ships(status, side)
		for _, ship in ships do
			local index = table.find(left, ship.length)
			local visible = index ~= nil
			if index then
				table.remove(left, index)
			end
			for item, transparency in ship.parts do
				item.Transparency = if visible then transparency else 1
			end
			for _, gui in ship.guis do
				gui.Enabled = visible
			end
		end
	end
end

local function watchTable(tableModel: Instance)
	local tableId = tableModel.Name
	tables[tableId] = tableModel
	for side = 1, 2 do
		local seat = findSeat(tableModel, "Seat" .. side)
		if seat then
			watchSeat(seat, side, tableId)
		end
	end
end

-- Šest stolů na ostrůvcích zátoky. Stůl, který už ve Workspace je, se jen použije.
local function buildLobby()
	local cove = Workspace:FindFirstChild("Zatoka")
	local base: CFrame
	if cove and cove:IsA("Model") then
		base = cove:GetPivot()
	else
		local x: number, z: number = Config.COVE_SPOT[1], Config.COVE_SPOT[2]
		base = CFrame.new(x, floorHeight(x, z), z)
	end
	-- Deska zátoky leží ve výšce pivotu, tedy podlaha stolů.
	base = CFrame.new(base.Position)
	local layout = LobbyLayout.build()
	for _, plan in layout.tables do
		local existing = Workspace:FindFirstChild(plan.name)
		if existing then
			if findSeat(existing, "Seat1") and findSeat(existing, "Seat2") then
				watchTable(existing)
			else
				warn(`Stůl {plan.name} nemá sedadla Seat1 a Seat2. Nechávám ho beze změny.`)
			end
			continue
		end
		local model = buildTable(plan.name, spotFrame(base, plan))
		model:SetAttribute("Level", plan.level)
		local decor: Decor = { labels = {}, molos = {}, signature = "" }
		for _, molo in layout.molos do
			if molo.table == plan.name then
				decor.molos[molo.side] = buildMolo(spotFrame(base, molo), model)
			end
		end
		for _, sign in layout.signs do
			if sign.table == plan.name then
				decor.labels = buildSign(spotFrame(base, sign), model)
			end
		end
		decors[plan.name] = decor
		TableService.setStatus(plan.name, TableSign.free())
		model.Parent = Workspace
		watchTable(model)
	end
end

function TableService.start()
	if started then
		return
	end
	started = true

	local manual = Workspace:FindFirstChild(MANUAL_TABLE)
	if manual then
		if not (findSeat(manual, "Seat1") and findSeat(manual, "Seat2")) then
			warn("Stůl GameTable nemá sedadla Seat1 a Seat2. Nechávám ho beze změny.")
			return
		end
		watchTable(manual)
	else
		buildLobby()
	end

	-- Šablona postavy počítače předem, aby první hra s počítačem nečekala.
	task.spawn(computerTemplate)

	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		release(player, player.Character)
	end)
end

return TableService
