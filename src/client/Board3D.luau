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
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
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
-- Náhled a přetahovaná loď nejsou průhledné, jen světlejší. Moře je SurfaceGui na průhledné desce
-- a Roblox řadí průhledné věci podle vzdálenosti středu: průhledná loď v horních řádcích (dál než
-- střed moře) by se schovala pod moře a zbyl by z ní jen stěžeň.
local PREVIEW_LIGHTEN = 0.45 -- náhled lodě před položením: barvy o tolik blíž bílé
local DRAG_LIGHTEN = 0.65 -- přetahovaná loď na původním místě
local WHITE = Color3.new(1, 1, 1)
local PICK_LIFT: number = Config.PICK_LIFT * STEP -- výška roviny pro klepnutí nad deskou
local DECK: number = Config.SHIP_DECK * STEP -- výška paluby lodi nad jejím dnem
local DECK_LABEL_Y: number = PLATE_TOP + MARKER_LIFT + DECK + 0.01 -- hodnota nad palubou
local DECK_LABEL_SIZE = 0.62 -- strana štítku nad palubou jako díl políčka
local DECK_PIXELS = 100 -- body SurfaceGui na stud u štítku nad palubou

-- Plameny na zasaženém políčku a kouř potápějící se lodi (vestavěné textury Robloxu).
local FIRE_TEXTURE: string = Config.PARTICLES.fire
local SMOKE_TEXTURE: string = Config.PARTICLES.smoke

-- Barvy posledních výstřelů jako ve výpisu: hráč žlutě, soupeř fialově.
local MINE_COLOR = Color3.fromHex("ffd23f")
local FOE_COLOR = Color3.fromHex("b48cff")

export type Desk = "enemy" | "own"
export type FogState = "on" | "clear" | "off"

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
	light: boolean?, -- zesvětlená jako přetahovaná
}

-- Světlá loď před položením: model a jeho původní barvy (na zakázaném místě zčervená).
type Preview = { model: Model, colors: { [BasePart]: Color3 }, outline: Highlight }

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
	flames: { [string]: BasePart }, -- plameny na zasažených a nepotopených políčkách, klíč "deska:pr:pc"
	animate: boolean, -- během efektu výstřelu se nový vrak potápí pomalu
	fog: Folder?, -- mlha nad mořem soupeře při rozmísťování
	fogState: FogState,
	preview: { [number]: Preview }, -- průhledné lodě pro náhled před položením, klíč délka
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
		flames = {},
		animate = false,
		fog = nil,
		fogState = "off",
		preview = {},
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

-- Vrak klesne a nakloní se kolem své délky (osa X modelu).
local function wreckPose(ship: Ship): CFrame
	return ship.base * CFrame.new(0, -Config.WRECK_SINK, 0) * CFrame.Angles(math.rad(Config.WRECK_TILT), 0, 0)
end

-- Plameny a kouř po dávkách: Emit funguje i ve webové verzi Robloxu, trvalé vypouštění (Rate) ne.
-- rate je počet částic za sekundu. Smyčka skončí, když se emitor vypne nebo zmizí.
local PULSE: number = Config.PARTICLE_PULSE
local function pulse(emitter: ParticleEmitter, rate: number)
	emitter.Rate = 0
	task.spawn(function()
		local owed = 0
		while emitter.Parent and emitter.Enabled do
			owed += rate * PULSE
			local count = math.floor(owed)
			if count > 0 then
				emitter:Emit(count)
				owed -= count
			end
			task.wait(PULSE)
		end
	end)
end

-- Kouř nad bodem: krátce hustý, pak sám zmizí.
local function smoke(self: Board3D, at: Vector3, seconds: number)
	local holder = Instance.new("Part")
	holder.Name = "Kour"
	holder.Size = Vector3.new(0.1, 0.1, 0.1)
	holder.Transparency = 1
	quiet(holder)
	holder.Position = at
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = SMOKE_TEXTURE
	emitter.Color = ColorSequence.new(Color3.fromRGB(70, 70, 75), Color3.fromRGB(150, 150, 155))
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.9) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	emitter.Lifetime = NumberRange.new(1, 1.6)
	emitter.Speed = NumberRange.new(0.6, 1.2)
	emitter.SpreadAngle = Vector2.new(15, 15)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Parent = holder
	holder.Parent = self.folder
	pulse(emitter, 18)
	task.delay(seconds, function()
		emitter.Enabled = false
	end)
	Debris:AddItem(holder, seconds + 2)
end

-- Potopení během efektu: loď za SINK_SECONDS ztmavne, nakloní se, klesne a kouří.
local function sinkSlowly(self: Board3D, ship: Ship)
	local progress = Instance.new("NumberValue")
	local function apply(a: number)
		if not ship.model.Parent then
			return
		end
		for part, color in ship.colors do
			part.Color = color:Lerp(color:Lerp(Color3.new(0, 0, 0), 1 - Config.SUNK_SHADE), a)
		end
		ship.model:PivotTo(ship.base:Lerp(wreckPose(ship), a))
	end
	progress.Changed:Connect(apply)
	local tween = TweenService:Create(
		progress,
		TweenInfo.new(Config.SINK_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ Value = 1 }
	)
	tween.Completed:Connect(function()
		apply(1)
		progress:Destroy()
	end)
	tween:Play()
	smoke(self, ship.base.Position + Vector3.new(0, DECK, 0), Config.SINK_SECONDS + 1)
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
				if sunk and self.animate then
					sinkSlowly(self, e)
				else
					for part, color in e.colors do
						part.Color = if sunk then color:Lerp(Color3.new(0, 0, 0), 1 - Config.SUNK_SHADE) else color
					end
					e.model:PivotTo(if sunk then wreckPose(e) else e.base)
				end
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

-- Plameny na zasažených a nepotopených políčkách. cells: fyzická políčka "deska:pr:pc" a výška plamene.
local function syncFlames(self: Board3D, board: number, cells: { [string]: number })
	for key, part in self.flames do
		if string.sub(key, 1, 2) == `{board}:` and not cells[key] then
			part:Destroy()
			self.flames[key] = nil
		end
	end
	for key, y in cells do
		if not self.flames[key] then
			local _, pr, pc = string.match(key, "^(%d+):(%d+):(%d+)$")
			local part = Instance.new("Part")
			part.Name = "Plameny"
			part.Size = Vector3.new(STEP * 0.5, 0.05, STEP * 0.5)
			part.Transparency = 1
			quiet(part)
			part.CFrame = self.pivot * CFrame.new(spot(board, tonumber(pr) :: number, tonumber(pc) :: number, y))
			local fire = Instance.new("ParticleEmitter")
			fire.Texture = FIRE_TEXTURE
			fire.LightEmission = 1
			fire.Color = ColorSequence.new(Color3.fromRGB(255, 210, 63), Color3.fromRGB(240, 80, 30))
			fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) })
			fire.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
			fire.Lifetime = NumberRange.new(0.35, 0.6)
			fire.Speed = NumberRange.new(0.4, 0.8)
			fire.SpreadAngle = Vector2.new(12, 12)
			fire.EmissionDirection = Enum.NormalId.Top
			fire.Parent = part
			part.Parent = self.folder
			pulse(fire, 22)
			self.flames[key] = part
		end
	end
end

-- Vzhled políčka moře soupeře podle BoardModel. Míření má přednost před značkou výstřelu.
local function enemyLook(view: BoardModel.CellView): SeaSurface.Look
	local kind = view.kind
	local dim = kind == "dim"
	-- Stejné číslo jako cíl (lehký stůl) vypadá jako cíl.
	if kind == "goal" or kind == "twin" then
		return { state = "goal", text = view.text, spot = view.spot }
	elseif kind == "run" then
		return { state = "run", text = view.text, spot = view.spot }
	elseif view.mark then
		return { state = view.mark, text = view.text, dim = dim, spot = view.spot }
	end
	return { state = "water", text = view.text, dim = dim, glow = view.glow, follow = view.follow, spot = view.spot }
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
	local burning: { [string]: number } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.cell(state, row, col)
			local look = enemyLook(view)
			local pr, pc = physical(self.side, row, col)
			if view.mark == "hit" then
				burning[`{self.enemy}:{pr}:{pc}`] = PLATE_TOP + Config.SEA_LIFT
			end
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
	syncFlames(self, self.enemy, burning)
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
	own: {
		ships: { { string } },
		blocked: { [string]: boolean },
		foeMarks: { [string]: BoardModel.Mark },
		faded: { string }?, -- přetahovaná loď, zůstane zeslabená na původním místě
	}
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
	-- Přetahovaná loď zesvětlená, ostatní v původních barvách.
	local fadedId: string? = nil
	if own.faded then
		local sorted = table.clone(own.faded)
		table.sort(sorted)
		fadedId = table.concat(sorted, ";")
	end
	for id, entry in self.ships do
		local light = id == fadedId
		if (entry.light == true) ~= light and not entry.sunk then
			for part, color in entry.colors do
				part.Color = if light then color:Lerp(WHITE, DRAG_LIGHTEN) else color
			end
			entry.light = light
		end
	end

	local seen: { [string]: boolean } = {}
	local burning: { [string]: number } = {}
	for row = 1, SIZE do
		for col = 1, SIZE do
			local view = BoardModel.ownCell(shipSet, own.blocked, foeMarks, row, col)
			local look: SeaSurface.Look = if view.mark
				then { state = view.mark } -- zásahy jsou jen na lodích, hodnota je nad palubou
				elseif view.ship then { state = "ship" }
				elseif view.blocked then { state = "block" }
				else { state = "water" }
			self.ownSea:setCell(row, col, look)
			if view.mark == "hit" then
				local pr, pc = physical(self.side, row, col)
				burning[`{self.own}:{pr}:{pc}`] = DECK_LABEL_Y
			end
			local text = view.text
			-- Vrak je bez čísel, aby ho nezakrývaly.
			if view.ship and text and view.mark ~= "sunk" then
				local pr, pc = physical(self.side, row, col)
				placeDeckLabel(self, seen, self.own, pr, pc, text, view.mark or "ship")
			end
		end
	end
	sweepDeckLabels(self, self.own, seen)
	syncFlames(self, self.own, burning)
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

-- Během efektu výstřelu se nově potopená loď potápí pomalu, jinak se vrak položí rovnou.
function Board3D.setAnimate(self: Board3D, on: boolean)
	self.animate = on
end

-- Střed políčka na hladině ve světě. desk: moře soupeře nebo vlastní, row a col logicky.
function Board3D.cellPosition(self: Board3D, desk: Desk, row: number, col: number): Vector3
	local board = if desk == "enemy" then self.enemy else self.own
	local pr, pc = physical(self.side, row, col)
	return self.pivot * spot(board, pr, pc, PLATE_TOP + Config.SEA_LIFT)
end

-- Odkud letí střely: z kraje stolu u hráče (mine), jinak u soupeře.
function Board3D.launchPoint(self: Board3D, mine: boolean): Vector3
	local towardPlayer = if self.side == 2 then -1 else 1
	local z = (Config.PLATE_Z + Config.PLATE_SIZE / 2 + 0.3) * towardPlayer * (if mine then 1 else -1)
	return self.pivot * Vector3.new(0, PLATE_TOP + 0.6, z)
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

-- Mlha nad mořem soupeře: 3 × 3 kopie Assets.mlha, aby zakryly celou desku.
local FOG_SPOTS = { 2, 5.5, 9 } -- fyzické řádky a sloupce středů mráčků
local FOG_WIDTH = 4.6 -- šířka jednoho mráčku v políčkách
local FOG_COLOR = Color3.fromHex("eef4f7")

local function buildFog(self: Board3D): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Mlha"
	local source = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("mlha")
	assert(source:IsA("Model"), "Assets.mlha není Model")
	local turnIndex = 0
	for _, pr in FOG_SPOTS do
		for _, pc in FOG_SPOTS do
			turnIndex += 1
			local cloud = source:Clone()
			for _, part in partsOf(cloud) do
				quiet(part)
				part.Color = FOG_COLOR
				part.Material = Enum.Material.SmoothPlastic
				part.Transparency = 0.08
			end
			cloud.WorldPivot = CFrame.new()
			cloud:ScaleTo(STEP * FOG_WIDTH / cloud:GetExtentsSize().X)
			-- Každý mráček trochu jinak natočený, ať mlha nevypadá jako vzor.
			local at = self.pivot * spot(self.enemy, pr, pc, PLATE_TOP)
			cloud:PivotTo(CFrame.new(at) * CFrame.Angles(0, turnIndex * 1.3, 0))
			cloud.Parent = folder
		end
	end
	folder.Parent = self.folder
	return folder
end

-- Mlha: "on" zakryje moře soupeře, "clear" ji za FOG_CLEAR rozestoupí do stran, "off" ji hned schová.
function Board3D.setFog(self: Board3D, state: FogState)
	if not self.alive or state == self.fogState then
		return
	end
	if state == "clear" and self.fogState ~= "on" then
		state = "off"
		if self.fogState == "off" then
			return
		end
	end
	self.fogState = state
	local fog = self.fog
	if state == "on" then
		if fog then
			fog:Destroy()
		end
		self.fog = buildFog(self)
		return
	end
	self.fog = nil
	if not fog then
		return
	end
	if state == "off" then
		fog:Destroy()
		return
	end
	-- Rozestoupení: díly vlevo od středu desky odjedou doleva, vpravo doprava, a zprůhlední.
	local center = self.pivot * spot(self.enemy, 5.5, 5.5, PLATE_TOP)
	local right = self.pivot.RightVector
	local info = TweenInfo.new(Config.FOG_CLEAR, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for _, part in fog:GetDescendants() do
		if part:IsA("BasePart") then
			local side = if (part.Position - center):Dot(right) < 0 then -1 else 1
			TweenService:Create(part, info, {
				CFrame = part.CFrame + right * side * STEP * 7,
				Transparency = 1,
			}):Play()
		end
	end
	Debris:AddItem(fog, Config.FOG_CLEAR + 0.1)
end

-- Políčka posledního výstřelu hráče (na moři soupeře) a soupeře (na vlastním moři), klíče "řádek,sloupec".
function Board3D.setFresh(self: Board3D, mine: { [string]: boolean }, foe: { [string]: boolean })
	if not self.alive then
		return
	end
	self.enemySea:setFresh(mine, MINE_COLOR)
	self.ownSea:setFresh(foe, FOE_COLOR)
end

-- Náhled lodě na vlastním moři: průhledná loď na políčkách (logických), na zakázaném místě
-- červená. nil nebo prázdný seznam náhled skryje.
function Board3D.setPreview(self: Board3D, cells: { string }?, ok: boolean)
	local n = if cells then #cells else 0
	for length, entry in self.preview do
		if length ~= n then
			entry.model.Parent = nil
		end
	end
	if not cells or n == 0 or not self.alive then
		return
	end
	local sum = Vector3.zero
	local firstRow: number? = nil
	local horizontal = true
	for _, cell in cells do
		local row, col = parseCell(cell)
		if row and col then
			firstRow = firstRow or row
			if row ~= firstRow then
				horizontal = false
			end
			local pr, pc = physical(self.side, row, col)
			sum += spot(self.own, pr, pc, PLATE_TOP + MARKER_LIFT)
		end
	end
	local entry = self.preview[n]
	if not entry then
		local model = self.templates[if n >= 3 then "ship3" else "ship2"]:Clone()
		local colors: { [BasePart]: Color3 } = {}
		for _, part in partsOf(model) do
			colors[part] = part.Color
			part.CastShadow = false
			part.CanQuery = false
		end
		for _, item in model:GetDescendants() do
			if item:IsA("SurfaceGui") or item:IsA("Highlight") or item:IsA("ParticleEmitter") then
				item:Destroy()
			end
		end
		model.Name = "Nahled" .. n
		-- Obrys celé lodi, aby byla vidět celá délka i na světlém moři.
		local outline = Instance.new("Highlight")
		outline.Name = "Obrys"
		outline.FillTransparency = 1
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Adornee = model
		outline.Parent = model
		entry = { model = model, colors = colors, outline = outline }
		self.preview[n] = entry
	end
	local e = entry :: Preview
	local angle = (if horizontal then 0 else math.pi / 2) + (if self.side == 2 then math.pi else 0)
	e.model:PivotTo(self.pivot * CFrame.new(sum / n) * CFrame.Angles(0, angle, 0))
	local red = Color3.fromHex(self.theme.hit)
	for part, color in e.colors do
		part.Color = if ok then color:Lerp(WHITE, PREVIEW_LIGHTEN) else red
	end
	e.outline.OutlineColor = if ok then Color3.new(1, 1, 1) else red
	e.model.Parent = self.folder
end

function Board3D.destroy(self: Board3D)
	if not self.alive then
		return
	end
	self.alive = false
	self.fog = nil
	self.enemySea:destroy()
	self.ownSea:destroy()
	self.folder:Destroy()
	for _, model in self.templates do
		model:Destroy()
	end
	for _, entry in self.preview do
		entry.model:Destroy()
	end
	table.clear(self.preview)
	table.clear(self.templates)
	table.clear(self.deckLabels)
	table.clear(self.ships)
	table.clear(self.wrecks)
	table.clear(self.flames)
	table.clear(self.foeShips)
	table.clear(self.foeCells)
	self.lastState = nil
end

return Board3D
