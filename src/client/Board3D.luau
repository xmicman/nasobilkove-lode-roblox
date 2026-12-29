--!strict
-- Míření na 3D stole. Jen vykresluje stav z BoardModel, nic nerozhoduje.
-- Všechny díly vznikají jen na klientovi ve vlastní složce ve Workspace, soupeř je nevidí.
--
-- Souřadnice jsou vůči pivotu stolu (střed stolu na podlaze). Fyzické políčko (pr, pc), obojí 1..10,
-- má střed x = BOARD_LEFT + pc * CELL_STEP, z = BOARD_TOP[deska] + pr * CELL_STEP.
-- Index 0 je řádek nebo sloupec s čísly na okraji.
-- Strana 1 sedí u +Z, moře soupeře je deska 1 a logické políčko = fyzické.
-- Strana 2 sedí u -Z a vidí stůl otočeně, moře soupeře je deska 2 a fyzické = (11 - řádek, 11 - sloupec).
-- Čísla na okraji (logický index 0) jsou proto u strany 2 na fyzickém indexu 11, aby pruh vedl od čísla k políčku.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local BoardModel = require(script.Parent.BoardModel)

local SIZE: number = Config.GRID_SIZE
local STEP: number = Config.CELL_STEP
local LEFT: number = Config.BOARD_LEFT
local TOP: { number } = Config.BOARD_TOP
local PLATE_TOP: number = Config.PLATE_TOP
local BAND_COLOR: Color3 = Color3.new(1, 0.82, 0.25)
local BAND_WIDTH: number = Config.BAND_WIDTH * STEP -- šířka pruhu jako díl políčka
local BAND_HEIGHT: number = Config.BAND_HEIGHT -- tloušťka pruhu nad deskou
local MARKER_LIFT: number = Config.MARKER_LIFT -- o kolik je značka nad deskou (nad pruhem)
local PICK_LIFT: number = Config.PICK_LIFT * STEP -- výška roviny pro klepnutí nad deskou, zhruba střed vrchlíku koule

type Marker = { kind: string, model: Model, label: TextLabel? }

type Fields = {
	pivot: CFrame,
	side: number,
	enemy: number, -- deska s mořem soupeře
	own: number, -- vlastní deska
	turn: CFrame, -- otočení čísel a značek, aby je hráč četl správně
	folder: Folder,
	balls: { [string]: BasePart }, -- klíč "deska:pr:pc"
	ballModifier: { [BasePart]: number }, -- původní LocalTransparencyModifier
	hiddenGuis: { [SurfaceGui]: boolean }, -- původní Enabled
	markers: { [string]: Marker }, -- klíč "pr:pc" na moři soupeře
	templates: { goal: Model, run: Model },
	bandRow: BasePart,
	bandCol: BasePart,
	alive: boolean,
}

local Board3D = {}
Board3D.__index = Board3D

export type Board3D = typeof(setmetatable({} :: Fields, Board3D))

local function key(board: number, pr: number, pc: number): string
	return `{board}:{pr}:{pc}`
end

-- Logický index (0 = číslo na okraji) na fyzický podle strany.
local function physical(side: number, row: number, col: number): (number, number)
	if side == 2 then
		return SIZE + 1 - row, SIZE + 1 - col
	end
	return row, col
end

-- Bod na desce vůči pivotu stolu.
local function spot(board: number, pr: number, pc: number, y: number): Vector3
	return Vector3.new(LEFT + pc * STEP, y, TOP[board] + pr * STEP)
end

-- Místní díl: nekoliduje, nejde na něj klepnout raycastem ani na něj šlápnout.
local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local function textOf(root: Instance): TextLabel?
	-- Popisek může být sám kořen (číslo na okraji), nebo díl uvnitř modelu (značka).
	local popisek = if root:FindFirstChild("Gui") then root else root:FindFirstChild("Popisek", true)
	local gui = popisek and popisek:FindFirstChild("Gui")
	local text = gui and gui:FindFirstChild("Text")
	if text and text:IsA("TextLabel") then
		return text
	end
	return nil
end

-- Svislá polovina dílu (i otočeného válce) ve světě.
local function halfHeight(part: BasePart): number
	local cf, s = part.CFrame, part.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end

-- Model značky z Assets: počátek je na horní ploše dlaždice, 1 jednotka = 1 políčko.
-- Dlaždice pod počátkem by na stole zakryla pruh, proto se zahodí.
local function prepareTemplate(name: string): Model
	local assets = ReplicatedStorage:WaitForChild("Assets")
	local source = assets:WaitForChild(name)
	assert(source:IsA("Model"), `Assets.{name} není Model`)
	local model = source:Clone()
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			if item.Position.Y + halfHeight(item) <= 1e-3 then
				item:Destroy()
			else
				quiet(item)
			end
		end
	end
	model.WorldPivot = CFrame.new()
	model:ScaleTo(STEP)
	return model
end

local function makeBand(folder: Folder): BasePart
	local part = Instance.new("Part")
	part.Name = "Pruh"
	part.Material = Enum.Material.SmoothPlastic
	part.Color = BAND_COLOR
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Transparency = 1
	part.Size = Vector3.new(STEP, BAND_HEIGHT, STEP)
	quiet(part)
	part.Parent = folder
	return part
end

-- Koule na deskách: najde je podle polohy, provaz mezi deskami vyjde mimo mřížku.
local function findBalls(tableModel: Model, pivot: CFrame): { [string]: BasePart }
	local balls: { [string]: BasePart } = {}
	for _, item in tableModel:GetDescendants() do
		if item:IsA("Part") and item.Shape == Enum.PartType.Ball then
			local p = pivot:PointToObjectSpace(item.Position)
			if math.abs(p.Y - PLATE_TOP) < STEP then
				for board = 1, 2 do
					local pc = math.round((p.X - LEFT) / STEP)
					local pr = math.round((p.Z - TOP[board]) / STEP)
					local exact = spot(board, pr, pc, p.Y)
					if
						pr >= 1
						and pr <= SIZE
						and pc >= 1
						and pc <= SIZE
						and (exact - p).Magnitude < STEP * 0.25
					then
						balls[key(board, pr, pc)] = item
					end
				end
			end
		end
	end
	return balls
end

function Board3D.new(tableModel: Model, side: number): Board3D
	local pivot = tableModel:GetPivot()
	local enemy = if side == 2 then 2 else 1
	local own = if side == 2 then 1 else 2

	local folder = Instance.new("Folder")
	folder.Name = "Board3D"

	local self: Fields = {
		pivot = pivot,
		side = side,
		enemy = enemy,
		own = own,
		-- Text na horní straně dílu má horní okraj k -X dílu. Otočení o -90° ho natočí od hráče
		-- strany 1 (k -Z), strana 2 sedí naproti, proto +90°. Ověřeno ve Studiu.
		turn = CFrame.Angles(0, if side == 2 then math.pi / 2 else -math.pi / 2, 0),
		folder = folder,
		balls = findBalls(tableModel, pivot),
		ballModifier = {},
		hiddenGuis = {},
		markers = {},
		templates = { goal = prepareTemplate("mireni"), run = prepareTemplate("mezisoucet") },
		bandRow = makeBand(folder),
		bandCol = makeBand(folder),
		alive = true,
	}
	for _, ball in self.balls do
		self.ballModifier[ball] = ball.LocalTransparencyModifier
	end

	-- Čísla, která má ručně postavený stůl, jsou natočená jen pro stranu 1. Lokálně se schovají.
	for _, item in tableModel:GetDescendants() do
		if item:IsA("SurfaceGui") and item.Parent and item.Parent.Name == "Popisek" then
			self.hiddenGuis[item] = item.Enabled
			item.Enabled = false
		end
	end

	-- Čísla řádků a sloupců na obou deskách, natočená pro stranu hráče.
	local stul = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("stul")
	local template = stul:FindFirstChild("Popisek", true)
	assert(template and template:IsA("BasePart"), "Assets.stul nemá díl Popisek")
	local labelY = PLATE_TOP + BAND_HEIGHT + 0.004 + template.Size.Y / 2
	for _, board in { enemy, own } do
		for n = 1, SIZE do
			for _, rc in { { n, 0 }, { 0, n } } do
				local pr, pc = physical(side, rc[1], rc[2])
				local label = template:Clone() :: BasePart
				quiet(label)
				label.Name = "Cislo"
				label.CFrame = pivot * CFrame.new(spot(board, pr, pc, labelY)) * self.turn
				local text = textOf(label)
				if text then
					text.Text = tostring(n)
				end
				label.Parent = folder
			end
		end
	end

	folder.Parent = Workspace
	return setmetatable(self, Board3D)
end

-- Pruh mezi dvěma logickými políčky moře soupeře (včetně krajních).
local function placeBand(self: Board3D, part: BasePart, r0: number, c0: number, r1: number, c1: number)
	local ar, ac = physical(self.side, r0, c0)
	local br, bc = physical(self.side, r1, c1)
	local y = PLATE_TOP + BAND_HEIGHT / 2 + 0.002
	local a = spot(self.enemy, ar, ac, y)
	local b = spot(self.enemy, br, bc, y)
	part.Size = Vector3.new(math.abs(b.X - a.X) + BAND_WIDTH, BAND_HEIGHT, math.abs(b.Z - a.Z) + BAND_WIDTH)
	part.CFrame = self.pivot * CFrame.new((a + b) / 2)
	part.Transparency = 0
end

function Board3D.render(self: Board3D, state: BoardModel.State)
	if not self.alive then
		return
	end
	local seen: { [string]: boolean } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.cell(state, row, col)
			local pr, pc = physical(self.side, row, col)
			local cellKey = `{pr}:{pc}`
			local kind = view.kind

			local ball = self.balls[key(self.enemy, pr, pc)]
			if ball then
				ball.LocalTransparencyModifier = if kind == "goal" or kind == "run"
					then 1
					elseif kind == "dim" then Config.DIM_TRANSPARENCY
					else self.ballModifier[ball] or 0
			end

			if kind == "goal" or kind == "run" then
				seen[cellKey] = true
				local marker = self.markers[cellKey]
				if marker and marker.kind ~= kind then
					marker.model:Destroy()
					marker = nil
				end
				if not marker then
					local model = (if kind == "goal" then self.templates.goal else self.templates.run):Clone()
					model:PivotTo(self.pivot * CFrame.new(spot(self.enemy, pr, pc, PLATE_TOP + MARKER_LIFT)) * self.turn)
					model.Parent = self.folder
					marker = { kind = kind, model = model, label = textOf(model) }
					self.markers[cellKey] = marker
				end
				local label = (marker :: Marker).label
				if label then
					label.Text = view.text or ""
				end
			end
		end
	end
	for cellKey, marker in self.markers do
		if not seen[cellKey] then
			marker.model:Destroy()
			self.markers[cellKey] = nil
		end
	end

	local ar, ac = state.row, state.col
	if ar and ac then
		placeBand(self, self.bandRow, ar, 0, ar, ac)
		placeBand(self, self.bandCol, 0, ac, ar, ac)
	else
		self.bandRow.Transparency = 1
		self.bandCol.Transparency = 1
	end
end

-- Políčko moře soupeře pod bodem obrazovky (InputObject.Position, tedy bez horní lišty).
-- Klepnutí mezi koulemi patří nejbližšímu políčku, mimo mřížku vrací nil.
function Board3D.pick(self: Board3D, screenPosition: Vector2): (number?, number?)
	local camera = Workspace.CurrentCamera
	if not self.alive or not camera then
		return nil, nil
	end
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local origin = self.pivot:PointToObjectSpace(ray.Origin)
	local direction = self.pivot:VectorToObjectSpace(ray.Direction)
	if math.abs(direction.Y) < 1e-6 then
		return nil, nil
	end
	local t = (PLATE_TOP + PICK_LIFT - origin.Y) / direction.Y
	if t < 0 then
		return nil, nil
	end
	local hit = origin + direction * t
	local pc = math.round((hit.X - LEFT) / STEP)
	local pr = math.round((hit.Z - TOP[self.enemy]) / STEP)
	if pr < 1 or pr > SIZE or pc < 1 or pc > SIZE then
		return nil, nil
	end
	-- Převod je sám sobě inverzní.
	return physical(self.side, pr, pc)
end

function Board3D.destroy(self: Board3D)
	if not self.alive then
		return
	end
	self.alive = false
	for ball, value in self.ballModifier do
		if ball.Parent then
			ball.LocalTransparencyModifier = value
		end
	end
	for gui, enabled in self.hiddenGuis do
		if gui.Parent then
			gui.Enabled = enabled
		end
	end
	self.folder:Destroy()
	self.templates.goal:Destroy()
	self.templates.run:Destroy()
	table.clear(self.markers)
	table.clear(self.balls)
end

return Board3D
