--!strict
-- Moře a lodě na 3D stole. Jen vykresluje stav z BoardModel, nic nerozhoduje.
-- Všechny díly vznikají jen na klientovi ve vlastní složce ve Workspace, soupeř je nevidí.
-- Políčka kreslí hladina (SeaSurface), tady vznikají jen lodě, vraky a hodnoty nad palubou.
--
-- Souřadnice jsou vůči pivotu stolu (střed stolu na podlaze). Fyzické políčko (pr, pc), obojí 1..10,
-- má střed x = BOARD_LEFT + pc * CELL_STEP, z = BOARD_TOP[deska] + pr * CELL_STEP.
-- Index 0 je řádek nebo sloupec s čísly na okraji.
-- Strana 1 sedí u +Z, moře soupeře je deska 1 a logické políčko = fyzické.
-- Strana 2 sedí u -Z a vidí stůl otočeně, moře soupeře je deska 2 a fyzické = (10 - řádek, 10 - sloupec).
-- Mřížka s čísly tak u obou stran leží na indexech 0 až 10, uprostřed desky.
-- Vlastní deska se převádí stejně, jen leží na druhé desce.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SeaTheme = require(Shared:WaitForChild("SeaTheme"))
local BoardModel = require(script.Parent.BoardModel)
local SeaSurface = require(script.Parent.SeaSurface)

local SIZE: number = Config.GRID_SIZE
local STEP: number = Config.CELL_STEP
local LEFT: number = Config.BOARD_LEFT
local TOP: { number } = Config.BOARD_TOP
local PLATE_TOP: number = Config.PLATE_TOP
local MARKER_LIFT: number = Config.MARKER_LIFT -- o kolik je dno lodi nad deskou
local PICK_LIFT: number = Config.PICK_LIFT * STEP -- výška roviny pro klepnutí nad deskou
local DECK: number = Config.SHIP_DECK * STEP -- výška paluby lodi nad jejím dnem
local DECK_LABEL_Y: number = PLATE_TOP + MARKER_LIFT + DECK + 0.01 -- hodnota nad palubou
local DECK_LABEL_SIZE = 0.62 -- strana štítku nad palubou jako díl políčka
local DECK_PIXELS = 100 -- body SurfaceGui na stud u štítku nad palubou

-- Barvy posledních výstřelů jako ve výpisu: hráč žlutě, soupeř fialově.
local MINE_COLOR = Color3.fromHex("ffd23f")
local FOE_COLOR = Color3.fromHex("b48cff")

export type Desk = "enemy" | "own"

-- Hodnota nad palubou lodi: malý štítek, u zásahu s červeným podkladem.
type DeckLabel = { part: BasePart, back: Frame, text: TextLabel, signature: string }
type Ship = {
	model: Model,
	parts: { BasePart },
	colors: { [BasePart]: Color3 },
	base: CFrame, -- poloha nepotopené lodi
	sunk: boolean,
	fade: number,
	outline: Highlight?,
}

type Fields = {
	pivot: CFrame,
	side: number,
	enemy: number, -- deska s mořem soupeře
	own: number, -- vlastní deska
	turn: CFrame, -- otočení hladiny a štítků, aby je hráč četl správně
	folder: Folder,
	theme: SeaTheme.Theme,
	enemySea: SeaSurface.SeaSurface,
	ownSea: SeaSurface.SeaSurface,
	deckLabels: { [string]: DeckLabel }, -- klíč "deska:pr:pc"
	templates: { [string]: Model },
	ships: { [string]: Ship }, -- vlastní lodě, klíč jsou jejich políčka
	wrecks: { [string]: Ship }, -- potopené lodě soupeře
	foeShips: { [string]: Ship }, -- zbylé lodě soupeře po konci partie
	foeCells: { [string]: boolean }, -- fyzická políčka "pr:pc" pod zbylými loděmi soupeře
	lastState: BoardModel.State?, -- poslední stav z render, kvůli renderFoeShips
	lastWrecks: { { string } },
	alive: boolean,
}

local Board3D = {}
Board3D.__index = Board3D

export type Board3D = typeof(setmetatable({} :: Fields, Board3D))

-- Logický index (0 = číslo na okraji) na fyzický podle strany.
local function physical(side: number, row: number, col: number): (number, number)
	if side == 2 then
		return SIZE - row, SIZE - col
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

local function partsOf(model: Model): { BasePart }
	local out: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(out, item)
		end
	end
	return out
end

-- Svislá polovina dílu (i otočeného válce) ve světě.
local function halfHeight(part: BasePart): number
	local cf, s = part.CFrame, part.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end

-- Model lodi z Assets: počátek je uprostřed pod trupem, délka podél X, příď k +X, 1 jednotka = 1 políčko.
-- Případná dlaždice pod počátkem by zakryla hladinu, proto se zahodí.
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
			-- Popisek na boku lodi má jen ukázkové číslo, hodnoty jsou nad palubou.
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

function Board3D.new(tableModel: Model, side: number, theme: SeaTheme.Theme?): Board3D
	local pivot = tableModel:GetPivot()
	local enemy = if side == 2 then 2 else 1
	local own = if side == 2 then 1 else 2
	local look = theme or SeaTheme.more

	local folder = Instance.new("Folder")
	folder.Name = "Board3D"

	-- Text na horní straně dílu má horní okraj k -X dílu. Otočení o -90° ho natočí od hráče
	-- strany 1 (k -Z), strana 2 sedí naproti, proto +90°. Ověřeno ve Studiu.
	local turn = CFrame.Angles(0, if side == 2 then math.pi / 2 else -math.pi / 2, 0)

	local self: Fields = {
		pivot = pivot,
		side = side,
		enemy = enemy,
		own = own,
		turn = turn,
		folder = folder,
		theme = look,
		enemySea = SeaSurface.new(folder, pivot, enemy, turn, look),
		ownSea = SeaSurface.new(folder, pivot, own, turn, look),
		deckLabels = {},
		templates = { ship2 = prepareTemplate("lod2"), ship3 = prepareTemplate("lod3") },
		ships = {},
		wrecks = {},
		foeShips = {},
		foeCells = {},
		lastState = nil,
		lastWrecks = {},
		alive = true,
	}

	folder.Parent = Workspace
	return setmetatable(self, Board3D)
end

-- Svítivý obrys lodi na radaru, jinde žádný.
local function outlineShip(self: Board3D, ship: Ship)
	local color = self.theme.shipOutline
	if not color then
		if ship.outline then
			ship.outline:Destroy()
			ship.outline = nil
		end
		return
	end
	local h = ship.outline
	if not h then
		h = Instance.new("Highlight")
		assert(h)
		h.Name = "Obrys"
		h.FillTransparency = 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = ship.model
		h.Parent = ship.model
		ship.outline = h
	end
	h.OutlineColor = Color3.fromHex(color)
	h.OutlineTransparency = ship.fade
end

-- Podoba moře podle obtížnosti stolu (SeaTheme.forLevel).
function Board3D.setTheme(self: Board3D, theme: SeaTheme.Theme)
	if not self.alive or self.theme == theme then
		return
	end
	self.theme = theme
	self.enemySea:setTheme(theme)
	self.ownSea:setTheme(theme)
	for _, cache in { self.ships, self.wrecks, self.foeShips } do
		for _, ship in cache do
			outlineShip(self, ship)
		end
	end
	for _, entry in self.deckLabels do
		entry.signature = "" -- barvy štítků se překreslí při dalším vykreslení
	end
end

-- Lodě na desce: lod2 nebo lod3 přes jejich políčka. Vodorovná loď (stejný řádek) má příď vpravo
-- od hráče, svislá od hráče. cells dostane fyzická políčka "pr:pc" pod loděmi.
-- Potopená loď ztmavne, klesne a nakloní se (vrak). Lodě, které jsou v skip, se vynechají.
local function syncShips(
	self: Board3D,
	cache: { [string]: Ship },
	board: number,
	ships: { { string } },
	isSunk: ({ string }) -> boolean,
	fade: number,
	cells: { [string]: boolean },
	skip: { [string]: Ship }?
)
	local seen: { [string]: boolean } = {}
	for _, ship in ships do
		local sorted = table.clone(ship)
		table.sort(sorted)
		local id = table.concat(sorted, ";")
		if skip and skip[id] then
			continue
		end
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
				local base = self.pivot * CFrame.new(sum / n) * CFrame.Angles(0, angle, 0)
				model:PivotTo(base)
				local parts = partsOf(model)
				local colors: { [BasePart]: Color3 } = {}
				for _, part in parts do
					colors[part] = part.Color
				end
				local created: Ship =
					{ model = model, parts = parts, colors = colors, base = base, sunk = false, fade = 0, outline = nil }
				cache[id] = created
				model.Parent = self.folder
				outlineShip(self, created)
				entry = created
			end
			local e = entry :: Ship
			local sunk = isSunk(ship)
			if e.sunk ~= sunk then
				for part, color in e.colors do
					part.Color = if sunk then color:Lerp(Color3.new(0, 0, 0), 1 - Config.SUNK_SHADE) else color
				end
				-- Vrak klesne a nakloní se kolem své délky (osa X modelu).
				e.model:PivotTo(
					if sunk
						then e.base * CFrame.new(0, -Config.WRECK_SINK, 0) * CFrame.Angles(math.rad(Config.WRECK_TILT), 0, 0)
						else e.base
				)
				e.sunk = sunk
			end
			if e.fade ~= fade then
				for _, part in e.parts do
					part.LocalTransparencyModifier = fade
				end
				e.fade = fade
				outlineShip(self, e)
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

-- Hodnota nad palubou lodi. state: "ship" (bílé číslo), "hit" nebo "sunk" (číslo na barevném štítku).
local function placeDeckLabel(
	self: Board3D,
	seen: { [string]: boolean },
	board: number,
	pr: number,
	pc: number,
	text: string,
	state: string
)
	local k = `{board}:{pr}:{pc}`
	seen[k] = true
	local entry = self.deckLabels[k]
	if not entry then
		local part = Instance.new("Part")
		part.Name = "Hodnota"
		part.Transparency = 1
		part.Size = Vector3.new(STEP * DECK_LABEL_SIZE, 0.01, STEP * DECK_LABEL_SIZE)
		part.CFrame = self.pivot * CFrame.new(spot(board, pr, pc, DECK_LABEL_Y)) * self.turn
		quiet(part)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Top
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = DECK_PIXELS
		gui.LightInfluence = 0
		gui.AlwaysOnTop = true -- přes trup lodi
		gui.Parent = part
		local back = Instance.new("Frame")
		back.Size = UDim2.fromScale(1, 1)
		back.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.25, 0)
		c.Parent = back
		back.Parent = gui
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Parent = back
		part.Parent = self.folder
		entry = { part = part, back = back, text = label, signature = "" }
		self.deckLabels[k] = entry
	end
	local e = entry :: DeckLabel
	local signature = `{state}|{text}`
	if e.signature == signature then
		return
	end
	e.signature = signature
	local t = self.theme
	local fill = if state == "hit" then t.hit elseif state == "sunk" then t.sunk else nil
	e.back.BackgroundTransparency = if fill then 0 else 1
	if fill then
		e.back.BackgroundColor3 = Color3.fromHex(fill)
	end
	e.text.Text = text
	e.text.TextStrokeColor3 = Color3.fromHex(fill or t.textStroke)
end

local function sweepDeckLabels(self: Board3D, board: number, seen: { [string]: boolean })
	local prefix = `{board}:`
	for k, entry in self.deckLabels do
		if string.sub(k, 1, #prefix) == prefix and not seen[k] then
			entry.part:Destroy()
			self.deckLabels[k] = nil
		end
	end
end

-- Vzhled políčka moře soupeře podle BoardModel. Míření má přednost před značkou výstřelu.
local function enemyLook(view: BoardModel.CellView): SeaSurface.Look
	local kind = view.kind
	local dim = kind == "dim"
	-- Stejné číslo jako cíl (lehký stůl) vypadá jako cíl.
	if kind == "goal" or kind == "twin" then
		return { state = "goal", text = view.text }
	elseif kind == "run" then
		return { state = "run", text = view.text }
	elseif view.mark then
		return { state = view.mark, text = view.text, dim = dim }
	end
	return { state = "water", text = view.text, dim = dim, glow = view.glow, follow = view.follow }
end

-- Moře soupeře: míření, výsledky výstřelů a vraky potopených lodí.
-- wrecks: potopené lodě soupeře ze shot.sunk (políčka "řádek,sloupec"), nil nechá poslední.
function Board3D.render(self: Board3D, state: BoardModel.State, wrecks: { { string } }?)
	if not self.alive then
		return
	end
	self.lastState = state
	if wrecks then
		self.lastWrecks = wrecks
	end
	-- Políčka pod vraky a pod zbylými loděmi soupeře mají hodnotu nad palubou.
	local cells: { [string]: boolean } = table.clone(self.foeCells)
	syncShips(self, self.wrecks, self.enemy, self.lastWrecks, function(): boolean
		return true
	end, 0, cells)

	local seen: { [string]: boolean } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.cell(state, row, col)
			local look = enemyLook(view)
			local pr, pc = physical(self.side, row, col)
			local text = view.text
			if cells[`{pr}:{pc}`] and text and look.state ~= "goal" and look.state ~= "run" then
				-- Vrak je bez čísel, aby ho nezakrývaly. Jinak je hodnota nad palubou
				-- a pod průhlednou lodí by prosvítala podruhé.
				if view.mark ~= "sunk" then
					placeDeckLabel(self, seen, self.enemy, pr, pc, text, view.mark or "ship")
				end
				look = { state = look.state, dim = look.dim, glow = look.glow, follow = look.follow }
			end
			self.enemySea:setCell(row, col, look)
		end
	end
	sweepDeckLabels(self, self.enemy, seen)
	self.enemySea:setBands(state.row, state.col)
	if state.tapToFire then
		self.enemySea:setRect(state.row, state.col)
	else
		self.enemySea:setRect(nil, nil)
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
	syncShips(self, self.ships, self.own, own.ships, function(ship: { string }): boolean
		for _, cell in ship do
			if foeMarks[cell] == "sunk" then
				return true
			end
		end
		return false
	end, 0, {})

	local seen: { [string]: boolean } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.ownCell(shipSet, own.blocked, foeMarks, row, col)
			local look: SeaSurface.Look = if view.mark
				then { state = view.mark } -- zásahy jsou jen na lodích, hodnota je nad palubou
				elseif view.ship then { state = "ship" }
				elseif view.blocked then { state = "block" }
				else { state = "water" }
			self.ownSea:setCell(row, col, look)
			local text = view.text
			-- Vrak je bez čísel, aby ho nezakrývaly.
			if view.ship and text and view.mark ~= "sunk" then
				local pr, pc = physical(self.side, row, col)
				placeDeckLabel(self, seen, self.own, pr, pc, text, view.mark or "ship")
			end
		end
	end
	sweepDeckLabels(self, self.own, seen)
end

-- Lodě soupeře po konci partie, poloprůhledné. Potopené už leží jako vraky. nil je schová.
function Board3D.renderFoeShips(self: Board3D, ships: { { string } }?)
	if not self.alive then
		return
	end
	local cells: { [string]: boolean } = {}
	syncShips(self, self.foeShips, self.enemy, ships or {}, function(): boolean
		return false
	end, Config.FOE_SHIP_TRANSPARENCY, cells, self.wrecks)
	self.foeCells = cells
	-- Hodnoty pod loděmi se zvednou na palubu.
	local state = self.lastState
	if state then
		Board3D.render(self, state)
	end
end

-- Políčko pod bodem obrazovky (InputObject.Position, tedy bez horní lišty): logický řádek, sloupec a deska.
-- Klepnutí na linku patří nejbližšímu políčku, mimo obě mřížky vrací nil.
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
	for _, desk: Desk in { "enemy" :: Desk, "own" :: Desk } do
		local board = if desk == "enemy" then self.enemy else self.own
		local pr = math.round((hit.Z - TOP[board]) / STEP)
		-- Převod je sám sobě inverzní.
		local row, col = physical(self.side, pr, pc)
		if row >= 1 and row <= SIZE and col >= 1 and col <= SIZE then
			return row, col, desk
		end
	end
	return nil, nil, nil
end

-- Políčka posledního výstřelu hráče (na moři soupeře) a soupeře (na vlastním moři), klíče "řádek,sloupec".
function Board3D.setFresh(self: Board3D, mine: { [string]: boolean }, foe: { [string]: boolean })
	if not self.alive then
		return
	end
	self.enemySea:setFresh(mine, MINE_COLOR)
	self.ownSea:setFresh(foe, FOE_COLOR)
end

function Board3D.destroy(self: Board3D)
	if not self.alive then
		return
	end
	self.alive = false
	self.enemySea:destroy()
	self.ownSea:destroy()
	self.folder:Destroy()
	for _, model in self.templates do
		model:Destroy()
	end
	table.clear(self.templates)
	table.clear(self.deckLabels)
	table.clear(self.ships)
	table.clear(self.wrecks)
	table.clear(self.foeShips)
	table.clear(self.foeCells)
	self.lastState = nil
end

return Board3D
