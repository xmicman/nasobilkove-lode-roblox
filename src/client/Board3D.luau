--!strict
-- Míření a lodě na 3D stole. Jen vykresluje stav z BoardModel, nic nerozhoduje.
-- Všechny díly vznikají jen na klientovi ve vlastní složce ve Workspace, soupeř je nevidí.
--
-- Souřadnice jsou vůči pivotu stolu (střed stolu na podlaze). Fyzické políčko (pr, pc), obojí 1..10,
-- má střed x = BOARD_LEFT + pc * CELL_STEP, z = BOARD_TOP[deska] + pr * CELL_STEP.
-- Index 0 je řádek nebo sloupec s čísly na okraji.
-- Strana 1 sedí u +Z, moře soupeře je deska 1 a logické políčko = fyzické.
-- Strana 2 sedí u -Z a vidí stůl otočeně, moře soupeře je deska 2 a fyzické = (11 - řádek, 11 - sloupec).
-- Čísla na okraji (logický index 0) jsou proto u strany 2 na fyzickém indexu 11, aby pruh vedl od čísla k políčku.
-- Vlastní deska se převádí stejně, jen leží na druhé desce.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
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
local VALUE_Y: number = PLATE_TOP + Config.VALUE_LIFT * STEP -- hodnota na kouli
local DECK: number = Config.SHIP_DECK * STEP -- o kolik výš leží značka nebo hodnota na lodi
local SHIP_TEXT: Color3 = Color3.new(1, 1, 1) -- hodnota na tmavé palubě

-- Druh značky na jméno modelu v Assets.
local TEMPLATE_NAMES: { [string]: string } = {
	goal = "mireni",
	run = "mezisoucet",
	hit = "zasah",
	miss = "voda",
	sunk = "potopena",
	zakaz = "zakaz",
	ship2 = "lod2",
	ship3 = "lod3",
}

export type Desk = "enemy" | "own"

type Marker = { kind: string, model: Model, label: TextLabel?, parts: { BasePart }, fade: number, lift: number }
type Label = { part: BasePart, text: TextLabel, color: Color3, y: number, onShip: boolean? }
type Ship = { model: Model, parts: { BasePart }, colors: { [BasePart]: Color3 }, sunk: boolean, fade: number }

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
	labels: { [string]: Label }, -- hodnoty bez značky na moři soupeře
	ownMarkers: { [string]: Marker }, -- klíč "pr:pc" na vlastní desce
	ownLabels: { [string]: Label }, -- hodnoty na vlastních lodích
	ships: { [string]: Ship }, -- vlastní lodě, klíč jsou jejich políčka
	foeShips: { [string]: Ship }, -- lodě soupeře po konci partie
	foeCells: { [string]: boolean }, -- fyzická políčka "pr:pc" pod loděmi soupeře
	lastState: BoardModel.State?, -- poslední stav z render, kvůli renderFoeShips
	templates: { [string]: Model },
	labelTemplate: BasePart, -- Popisek z Assets.stul, jen se klonuje
	bandRow: BasePart,
	bandCol: BasePart,
	halos: { [string]: BasePart }, -- svatozáře posledních výstřelů, klíč "deska:pr:pc"
	haloSets: { [number]: string }, -- políčka svatozáří na desce jako text, kvůli poznání změny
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

-- Políčko "řádek,sloupec" na čísla.
local function parseCell(cell: string): (number?, number?)
	local r, c = string.match(cell, "^(%d+),(%d+)$")
	return tonumber(r), tonumber(c)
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

local function partsOf(model: Model): { BasePart }
	local out: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(out, item)
		end
	end
	return out
end

local function setOnTop(label: TextLabel, onTop: boolean)
	local gui = label.Parent
	if gui and gui:IsA("SurfaceGui") then
		gui.AlwaysOnTop = onTop
	end
end

-- Svislá polovina dílu (i otočeného válce) ve světě.
local function halfHeight(part: BasePart): number
	local cf, s = part.CFrame, part.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end

-- Model značky z Assets: počátek je na horní ploše dlaždice, 1 jednotka = 1 políčko.
-- Dlaždice pod počátkem by na stole zakryla pruh, proto se zahodí.
-- Lodě mají počátek uprostřed pod trupem, délku podél X a příď k +X, dlaždici nemají.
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
		elseif item:IsA("SurfaceGui") and item.Face ~= Enum.NormalId.Top then
			-- Popisek na boku lodi má jen ukázkové číslo, hodnoty jsou na políčkách.
			local text = item:FindFirstChild("Text")
			if text and text:IsA("TextLabel") then
				text.Text = ""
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

	local stul = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("stul")
	local template = stul:FindFirstChild("Popisek", true)
	assert(template and template:IsA("BasePart"), "Assets.stul nemá díl Popisek")

	local templates: { [string]: Model } = {}
	for kind, name in TEMPLATE_NAMES do
		templates[kind] = prepareTemplate(name)
	end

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
		labels = {},
		ownMarkers = {},
		ownLabels = {},
		ships = {},
		foeShips = {},
		foeCells = {},
		lastState = nil,
		templates = templates,
		labelTemplate = template :: BasePart,
		bandRow = makeBand(folder),
		bandCol = makeBand(folder),
		halos = {},
		haloSets = {},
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

-- Značka na políčku. Model se vytvoří jen při změně druhu, jinak se jen upraví.
-- lift: o kolik výš než obvykle (na palubě lodi), fade: průhlednost (ztlumení), onTop: text přes lodě.
local function placeMarker(
	self: Board3D,
	layer: { [string]: Marker },
	cellKey: string,
	kind: string,
	board: number,
	pr: number,
	pc: number,
	lift: number,
	text: string?,
	fade: number,
	onTop: boolean
)
	local marker = layer[cellKey]
	if marker and marker.kind ~= kind then
		marker.model:Destroy()
		marker = nil
	end
	if not marker then
		local model = self.templates[kind]:Clone()
		marker = { kind = kind, model = model, label = textOf(model), parts = partsOf(model), fade = 0, lift = -1 }
		layer[cellKey] = marker
	end
	local m = marker :: Marker
	if m.lift ~= lift then
		m.model:PivotTo(self.pivot * CFrame.new(spot(board, pr, pc, PLATE_TOP + MARKER_LIFT + lift)) * self.turn)
		m.lift = lift
	end
	if m.fade ~= fade then
		for _, part in m.parts do
			part.LocalTransparencyModifier = fade
		end
		m.fade = fade
	end
	local label = m.label
	if label then
		label.Text = text or ""
		label.TextTransparency = fade
		setOnTop(label, onTop)
	end
	if m.model.Parent == nil then
		m.model.Parent = self.folder
	end
end

-- Hodnota políčka bez značky: malý text na kouli, nebo na palubě lodi (přes loď, bílý s obrysem).
local function placeLabel(
	self: Board3D,
	layer: { [string]: Label },
	cellKey: string,
	board: number,
	pr: number,
	pc: number,
	y: number,
	text: string,
	fade: number,
	onShip: boolean
)
	local entry = layer[cellKey]
	if not entry then
		local part = self.labelTemplate:Clone()
		quiet(part)
		part.Name = "Hodnota"
		local label = textOf(part)
		if not label then
			part:Destroy()
			return
		end
		entry = { part = part, text = label, color = label.TextColor3, y = -1, onShip = nil }
		layer[cellKey] = entry
	end
	local e = entry :: Label
	if e.y ~= y then
		e.part.CFrame = self.pivot * CFrame.new(spot(board, pr, pc, y)) * self.turn
		e.y = y
	end
	if e.onShip ~= onShip then
		e.text.TextColor3 = if onShip then SHIP_TEXT else e.color
		e.text.TextStrokeTransparency = if onShip then 0 else 1
		setOnTop(e.text, onShip)
		e.onShip = onShip
	end
	e.text.Text = text
	e.text.TextTransparency = fade
	if e.part.Parent == nil then
		e.part.Parent = self.folder
	end
end

local function sweepMarkers(layer: { [string]: Marker }, seen: { [string]: boolean })
	for cellKey, marker in layer do
		if not seen[cellKey] then
			marker.model:Destroy()
			layer[cellKey] = nil
		end
	end
end

local function sweepLabels(layer: { [string]: Label }, seen: { [string]: boolean })
	for cellKey, entry in layer do
		if not seen[cellKey] then
			entry.part:Destroy()
			layer[cellKey] = nil
		end
	end
end

-- Lodě na desce: lod2 nebo lod3 přes jejich políčka. Vodorovná loď (stejný řádek) má příď vpravo
-- od hráče, svislá od hráče. cells dostane fyzická políčka "pr:pc" pod loděmi.
local function syncShips(
	self: Board3D,
	cache: { [string]: Ship },
	board: number,
	ships: { { string } },
	isSunk: ({ string }) -> boolean,
	fade: number,
	cells: { [string]: boolean }
)
	local seen: { [string]: boolean } = {}
	for _, ship in ships do
		local sorted = table.clone(ship)
		table.sort(sorted)
		local id = table.concat(sorted, ";")
		local sum = Vector3.zero
		local n = 0
		local firstRow: number? = nil
		local horizontal = true
		for _, cell in ship do
			local row, col = parseCell(cell)
			if row and col then
				firstRow = firstRow or row
				if row ~= firstRow then
					horizontal = false
				end
				local pr, pc = physical(self.side, row, col)
				cells[`{pr}:{pc}`] = true
				sum += spot(board, pr, pc, PLATE_TOP + MARKER_LIFT)
				n += 1
			end
		end
		if n > 0 then
			seen[id] = true
			local entry = cache[id]
			if not entry then
				local model = self.templates[if n >= 3 then "ship3" else "ship2"]:Clone()
				-- Model má příď k +X. Strana 1: vpravo je +X, od hráče -Z. Strana 2 vidí stůl otočeně.
				local angle = (if horizontal then 0 else math.pi / 2) + (if self.side == 2 then math.pi else 0)
				model:PivotTo(self.pivot * CFrame.new(sum / n) * CFrame.Angles(0, angle, 0))
				local parts = partsOf(model)
				local colors: { [BasePart]: Color3 } = {}
				for _, part in parts do
					colors[part] = part.Color
				end
				entry = { model = model, parts = parts, colors = colors, sunk = false, fade = 0 }
				cache[id] = entry
				model.Parent = self.folder
			end
			local e = entry :: Ship
			local sunk = isSunk(ship)
			if e.sunk ~= sunk then
				for part, color in e.colors do
					part.Color = if sunk then color:Lerp(Color3.new(0, 0, 0), 1 - Config.SUNK_SHADE) else color
				end
				e.sunk = sunk
			end
			if e.fade ~= fade then
				for _, part in e.parts do
					part.LocalTransparencyModifier = fade
				end
				e.fade = fade
			end
		end
	end
	for id, entry in cache do
		if not seen[id] then
			entry.model:Destroy()
			cache[id] = nil
		end
	end
end

-- Moře soupeře: míření, značky výstřelů a hodnoty políček.
function Board3D.render(self: Board3D, state: BoardModel.State)
	if not self.alive then
		return
	end
	self.lastState = state
	local seenMarkers: { [string]: boolean } = {}
	local seenLabels: { [string]: boolean } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.cell(state, row, col)
			local pr, pc = physical(self.side, row, col)
			local cellKey = `{pr}:{pc}`
			local kind = view.kind
			-- Míření má přednost před značkou výstřelu.
			local markKind: string? = if kind == "goal" or kind == "run" then kind else view.mark
			local onShip = self.foeCells[cellKey] == true
			local fade = if kind == "dim" then Config.DIM_TRANSPARENCY else 0

			local ball = self.balls[key(self.enemy, pr, pc)]
			if ball then
				ball.LocalTransparencyModifier = if markKind or onShip
					then 1
					elseif kind == "dim" then Config.DIM_TRANSPARENCY
					else self.ballModifier[ball] or 0
			end

			if markKind then
				seenMarkers[cellKey] = true
				placeMarker(
					self,
					self.markers,
					cellKey,
					markKind,
					self.enemy,
					pr,
					pc,
					if onShip then DECK else 0,
					view.text,
					fade,
					onShip
				)
			elseif view.text then
				seenLabels[cellKey] = true
				local y = if onShip then PLATE_TOP + MARKER_LIFT + DECK + 0.01 else VALUE_Y
				placeLabel(self, self.labels, cellKey, self.enemy, pr, pc, y, view.text, fade, onShip)
			end
		end
	end
	sweepMarkers(self.markers, seenMarkers)
	sweepLabels(self.labels, seenLabels)

	local ar, ac = state.row, state.col
	if ar and ac then
		placeBand(self, self.bandRow, ar, 0, ar, ac)
		placeBand(self, self.bandCol, 0, ac, ar, ac)
	else
		self.bandRow.Transparency = 1
		self.bandCol.Transparency = 1
	end
end

-- Vlastní deska: lodě s hodnotami, křížky při rozmísťování a výstřely soupeře.
function Board3D.renderOwn(
	self: Board3D,
	own: { ships: { { string } }, blocked: { [string]: boolean }, foeMarks: { [string]: BoardModel.Mark } }
)
	if not self.alive then
		return
	end
	local foeMarks = own.foeMarks
	local shipSet = BoardModel.cellSet(own.ships)
	local shipCells: { [string]: boolean } = {}
	syncShips(self, self.ships, self.own, own.ships, function(ship: { string }): boolean
		for _, cell in ship do
			if foeMarks[cell] == "sunk" then
				return true
			end
		end
		return false
	end, 0, shipCells)

	local seenMarkers: { [string]: boolean } = {}
	local seenLabels: { [string]: boolean } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.ownCell(shipSet, own.blocked, foeMarks, row, col)
			local pr, pc = physical(self.side, row, col)
			local cellKey = `{pr}:{pc}`
			local markKind: string? = view.mark or (if view.blocked then "zakaz" else nil)
			local lift = if view.ship then DECK else 0

			local ball = self.balls[key(self.own, pr, pc)]
			if ball then
				ball.LocalTransparencyModifier = if markKind or view.ship then 1 else self.ballModifier[ball] or 0
			end

			if markKind then
				seenMarkers[cellKey] = true
				placeMarker(self, self.ownMarkers, cellKey, markKind, self.own, pr, pc, lift, view.text, 0, view.ship)
			elseif view.ship and view.text then
				seenLabels[cellKey] = true
				local y = PLATE_TOP + MARKER_LIFT + DECK + 0.01
				placeLabel(self, self.ownLabels, cellKey, self.own, pr, pc, y, view.text, 0, true)
			end
		end
	end
	sweepMarkers(self.ownMarkers, seenMarkers)
	sweepLabels(self.ownLabels, seenLabels)
end

-- Lodě soupeře po konci partie, poloprůhledné. nil je schová.
function Board3D.renderFoeShips(self: Board3D, ships: { { string } }?)
	if not self.alive then
		return
	end
	local cells: { [string]: boolean } = {}
	syncShips(self, self.foeShips, self.enemy, ships or {}, function(ship: { string }): boolean
		local state = self.lastState
		if not state then
			return false
		end
		for _, cell in ship do
			if state.marks[cell] == "sunk" then
				return true
			end
		end
		return false
	end, Config.FOE_SHIP_TRANSPARENCY, cells)
	self.foeCells = cells
	-- Značky a hodnoty pod loděmi se zvednou na palubu, koule pod nimi zmizí.
	local state = self.lastState
	if state then
		Board3D.render(self, state)
	end
end

-- Políčko pod bodem obrazovky (InputObject.Position, tedy bez horní lišty): logický řádek, sloupec a deska.
-- Klepnutí mezi koulemi patří nejbližšímu políčku, mimo obě mřížky vrací nil.
function Board3D.pick(self: Board3D, screenPosition: Vector2): (number?, number?, Desk?)
	local camera = Workspace.CurrentCamera
	if not self.alive or not camera then
		return nil, nil, nil
	end
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local origin = self.pivot:PointToObjectSpace(ray.Origin)
	local direction = self.pivot:VectorToObjectSpace(ray.Direction)
	if math.abs(direction.Y) < 1e-6 then
		return nil, nil, nil
	end
	local t = (PLATE_TOP + PICK_LIFT - origin.Y) / direction.Y
	if t < 0 then
		return nil, nil, nil
	end
	local hit = origin + direction * t
	local pc = math.round((hit.X - LEFT) / STEP)
	if pc < 1 or pc > SIZE then
		return nil, nil, nil
	end
	for _, desk: Desk in { "enemy" :: Desk, "own" :: Desk } do
		local board = if desk == "enemy" then self.enemy else self.own
		local pr = math.round((hit.Z - TOP[board]) / STEP)
		if pr >= 1 and pr <= SIZE then
			-- Převod je sám sobě inverzní.
			local row, col = physical(self.side, pr, pc)
			return row, col, desk
		end
	end
	return nil, nil, nil
end

-- Barvy posledních výstřelů jako ve výpisu: hráč žlutě, soupeř fialově.
local MINE_COLOR = Color3.fromHex("ffd23f")
local FOE_COLOR = Color3.fromHex("b48cff")

local function haloSet(self: Board3D, board: number, cells: { [string]: boolean }, color: Color3)
	local list = {}
	for cell in cells do
		table.insert(list, cell)
	end
	table.sort(list)
	local signature = table.concat(list, ";")
	if self.haloSets[board] == signature then
		return
	end
	self.haloSets[board] = signature
	local prefix = `{board}:`
	for k, part in self.halos do
		if string.sub(k, 1, #prefix) == prefix then
			part:Destroy()
			self.halos[k] = nil
		end
	end
	local size = STEP * Config.HALO_SIZE
	for _, cell in list do
		local row, col = parseCell(cell)
		if row and col then
			local pr, pc = physical(self.side, row, col)
			local part = Instance.new("Part")
			part.Name = "Svatozar"
			part.Shape = Enum.PartType.Cylinder
			part.Material = Enum.Material.Neon
			part.Color = color
			part.TopSurface = Enum.SurfaceType.Smooth
			part.BottomSurface = Enum.SurfaceType.Smooth
			-- Válec má osu v X, otočením o 90° kolem Z leží jako placka na desce, těsně pod značkami.
			part.Size = Vector3.new(BAND_HEIGHT, size, size)
			part.CFrame = self.pivot
				* CFrame.new(spot(board, pr, pc, PLATE_TOP + BAND_HEIGHT * 1.5))
				* CFrame.Angles(0, 0, math.pi / 2)
			quiet(part)
			part.Parent = self.folder
			self.halos[key(board, pr, pc)] = part
			-- Po dopadu několikrát blikne a zvětší se, pak zůstane svítit.
			TweenService:Create(
				part,
				TweenInfo.new(Config.HALO_BLINK, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, Config.HALO_BLINKS - 1, true),
				{ Transparency = 0.8, Size = Vector3.new(BAND_HEIGHT, size * 1.35, size * 1.35) }
			):Play()
		end
	end
end

-- Políčka posledního výstřelu hráče (na moři soupeře) a soupeře (na vlastním moři), klíče "řádek,sloupec".
function Board3D.setFresh(self: Board3D, mine: { [string]: boolean }, foe: { [string]: boolean })
	if not self.alive then
		return
	end
	haloSet(self, self.enemy, mine, MINE_COLOR)
	haloSet(self, self.own, foe, FOE_COLOR)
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
	for _, model in self.templates do
		model:Destroy()
	end
	table.clear(self.templates)
	table.clear(self.markers)
	table.clear(self.labels)
	table.clear(self.ownMarkers)
	table.clear(self.ownLabels)
	table.clear(self.ships)
	table.clear(self.foeShips)
	table.clear(self.foeCells)
	table.clear(self.halos)
	self.lastState = nil
	table.clear(self.balls)
end

return Board3D
