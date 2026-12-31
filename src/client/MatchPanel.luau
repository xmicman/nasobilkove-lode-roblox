--!strict
-- Obrazovka partie: zpráva, nápověda a poslední výstřely v části info panelu BoardFlat,
-- tlačítka (Hrát s počítačem, rozmístění, klávesnice, Hrát znovu) v části akce.
-- Jen vykresluje stav, který mu dá Main. O ničem nerozhoduje.

local TextService = game:GetService("TextService")

local ShipIcon = require(script.Parent.ShipIcon)
local Texts = require(script.Parent.Texts)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")) :: any
local UiTheme = require(script.Parent.UiTheme)

local C = UiTheme.COLORS
local RED_HEX = "#" .. C.hitText:ToHex()
local FONT_BIG = UiTheme.FONT
local FONT_TEXT = UiTheme.FONT_TEXT
local FONT_MEASURE = Enum.Font.MontserratBold -- odhad výšky zprávy (TextService chce Enum.Font)

-- Rozměry v bodech (vzhled, ne herní pravidla). Dotykové plochy mají aspoň 44 bodů.
local GAP = 6
local KEY_PHONE = 44
local KEY_DESKTOP = 52
local START_HEIGHT = 56
local SHOT_ROW = 40
local MESSAGE_DESKTOP = 76 -- výška zprávy na počítači (tři krátké řádky)

export type Callbacks = {
	onStart: () -> (),
	onDirection: () -> (),
	onRandom: () -> (),
	onClear: () -> (), -- Začít znovu
	onUndo: () -> (), -- Vzít loď zpátky
	onReady: () -> (),
	onDigit: (digit: string) -> (),
	onDelete: () -> (),
	onFire: () -> (),
	onAgain: () -> (),
	onOwnSea: () -> (), -- Moje moře / Zpět na střelbu
	onLeave: () -> (), -- Odejít v řádku s hlavní akcí (před startem a po konci), bez otázky
}

-- Poslední výstřel ve výpisu: příklady v obou pořadích pod sebou, výsledek vpravo.
export type ShotLine = { number: number, top: string, bottom: string }

export type View = {
	phase: string?, -- "idle", "placing", "battle", "finished", nil = bez partie
	canStart: boolean,
	startText: string, -- „Hrát s počítačem“ nebo „Hrát spolu“
	startEnabled: boolean, -- false: už klepl a čeká na soupeře
	againText: string, -- „Hrát znovu“, „Hrát spolu“ nebo „Hrát s počítačem“
	againEnabled: boolean,
	info: string, -- zpráva a nápověda, víc řádků
	vertical: boolean,
	shipsPlaced: number?, -- kolik lodí leží (Začít znovu a Vzít loď zpátky)
	shipLength: number?, -- loď na tlačítku Otočit (nil = všechny leží)
	rotateAnimate: boolean?, -- hráč právě klepl na Otočit a efekty nejsou omezené
	allPlaced: boolean,
	placingDone: boolean, -- hráč klepl na Hotovo a čeká na soupeře
	draft: boolean?, -- před startem pokládá lodě (lode-hned-po-usednuti): tlačítka pro lodě bez Hotovo a odpočtu
	secondsLeft: number?,
	yourTurn: boolean,
	typed: string,
	-- Lehký stůl: místo klávesnice jedno velké tlačítko se dvěma řádky.
	tapToFire: boolean,
	fireTitle: string, -- „Vystřelit 24“, „Vyber políčko“ nebo „Vystřelit“
	fireNote: string, -- „zasáhne 4 pole“, „už jsi zkusil“ nebo "" (bez druhého řádku)
	canFire: boolean, -- na tahu, nic neletí a číslo ještě nebylo vystřelené
	canViewOwn: boolean, -- na vlastním tahu jde přepnout na vlastní moře
	viewingOwn: boolean, -- hráč prohlíží vlastní moře: jen tlačítko Zpět na střelbu
	showShots: boolean,
	mine: ShotLine?,
	foe: ShotLine?,
}

type ShotRow = { frame: Frame, strip: Frame, left: TextLabel, right: TextLabel }

type Fields = {
	flat: any, -- BoardFlat (kvůli cyklickému typu jen any)
	isPhone: boolean,
	message: TextLabel,
	shotsBox: Frame,
	shotRows: { ShotRow },
	start: TextButton,
	placeBox: Frame,
	direction: TextButton,
	shipIcon: ShipIcon.ShipIcon,
	random: TextButton,
	clear: TextButton,
	undo: TextButton,
	ready: TextButton,
	timer: TextLabel,
	keypad: Frame,
	keys: { TextButton },
	fire: TextButton,
	tapFire: TextButton, -- lehký stůl: jedno tlačítko výstřelu s dosahem čísla
	tapTitle: TextLabel,
	tapNote: TextLabel,
	again: TextButton,
	leave: TextButton, -- Odejít vedle hlavní akce
	ownSea: TextButton, -- Moje moře / Zpět na střelbu, řádek nad klávesnicí nebo tlačítkem výstřelu
	connections: { RBXScriptConnection },
	view: View?,
}

local MatchPanel = {}
MatchPanel.__index = MatchPanel

export type MatchPanel = typeof(setmetatable({} :: Fields, MatchPanel))

local function corner(parent: GuiObject, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function padding(parent: GuiObject, v: number, h: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, v)
	p.PaddingBottom = UDim.new(0, v)
	p.PaddingLeft = UDim.new(0, h)
	p.PaddingRight = UDim.new(0, h)
	p.Parent = parent
end

local function sizeLimit(parent: GuiObject, max: number, min: number)
	-- UiTheme.label už omezení má, jen se upraví.
	local c = parent:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = min
	c.Parent = parent
end

-- Tlačítko podle druhu (UiTheme.KINDS): main, helper, idle, exit.
local function makeButton(parent: Instance, name: string, text: string, kind: string): TextButton
	return UiTheme.button(parent, name, text, kind)
end

-- Bílý text s obrysem 1 bod (víceřádkový).
local function makeLabel(parent: Instance, name: string): TextLabel
	local l = UiTheme.label(parent, name, 22, true)
	l.RichText = true
	return l
end

-- Neaktivní tlačítko je tmavě šedé se šedým textem. Callback se hlídá v Main.
local setEnabled = UiTheme.setEnabled

function MatchPanel.new(flat: any, callbacks: Callbacks): MatchPanel
	local info: Frame = flat.info
	local actions: Frame = flat.actions
	local connections: { RBXScriptConnection } = {}
	local function on(b: TextButton, fn: () -> ())
		table.insert(connections, b.Activated:Connect(fn))
	end

	-- Info: zpráva nahoře, poslední výstřely dole.
	local message = makeLabel(info, "Message")
	message.BackgroundColor3 = C.card
	message.BackgroundTransparency = 0.1
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top
	corner(message, 14)
	padding(message, 6, 12)
	sizeLimit(message, 22, 11)

	local shotsBox = Instance.new("Frame")
	shotsBox.Name = "Shots"
	shotsBox.BackgroundTransparency = 1
	shotsBox.AnchorPoint = Vector2.new(0, 1)
	shotsBox.Position = UDim2.fromScale(0, 1)
	shotsBox.Parent = info
	local shotRows: { ShotRow } = {}
	for i, color in { C.mine, C.foe } do
		local frame = Instance.new("Frame")
		frame.Name = if i == 1 then "Mine" else "Foe"
		frame.BackgroundColor3 = C.card
		frame.BackgroundTransparency = 0.1
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new(0, 0, 0, (i - 1) * (SHOT_ROW + GAP))
		frame.Size = UDim2.new(1, 0, 0, SHOT_ROW)
		corner(frame, 10)
		frame.Parent = shotsBox
		local strip = Instance.new("Frame")
		strip.Name = "Strip"
		strip.BackgroundColor3 = color
		strip.BorderSizePixel = 0
		strip.Size = UDim2.new(0, 6, 1, 0)
		corner(strip, 3)
		strip.Parent = frame
		local left = makeLabel(frame, "Equations")
		left.Position = UDim2.new(0, 14, 0, 2)
		left.Size = UDim2.new(1, -78, 1, -4)
		left.TextXAlignment = Enum.TextXAlignment.Left
		left.FontFace = FONT_BIG
		sizeLimit(left, 16, 8)
		local right = makeLabel(frame, "Result")
		right.AnchorPoint = Vector2.new(1, 0)
		right.Position = UDim2.new(1, -8, 0, 2)
		right.Size = UDim2.new(0, 56, 1, -4)
		right.TextXAlignment = Enum.TextXAlignment.Right
		right.FontFace = FONT_BIG
		right.TextColor3 = color
		sizeLimit(right, 30, 10)
		shotRows[i] = { frame = frame, strip = strip, left = left, right = right }
	end

	-- Akce: všechny skupiny leží přes sebe, vždy je vidět jedna.
	local start = makeButton(actions, "Start", Texts.START, "main")
	start.Size = UDim2.new(1, 0, 0, START_HEIGHT)
	on(start, callbacks.onStart)

	local placeBox = Instance.new("Frame")
	placeBox.Name = "Placing"
	placeBox.BackgroundTransparency = 1
	placeBox.Size = UDim2.fromScale(1, 1)
	placeBox.Parent = actions
	-- Otočit: místo slova obrázek lodě, která je na řadě (ShipIcon), název jen když se vejde.
	local direction = makeButton(placeBox, "Direction", "", "helper")
	local shipIcon = ShipIcon.new(direction)
	local random = makeButton(placeBox, "Random", Texts.RANDOM, "idle")
	local clear = makeButton(placeBox, "Clear", Texts.RESTART_PLACING, "idle")
	local undo = makeButton(placeBox, "Undo", Texts.UNDO_SHIP, "idle")
	local ready = makeButton(placeBox, "Ready", Texts.READY, "main")
	local timer = makeLabel(placeBox, "Timer")
	timer.BackgroundColor3 = C.card
	timer.BackgroundTransparency = 0.1
	timer.FontFace = FONT_BIG
	corner(timer, 12)
	padding(timer, 8, 8)
	sizeLimit(timer, 24, 10)
	on(direction, callbacks.onDirection)
	on(random, callbacks.onRandom)
	on(clear, callbacks.onClear)
	on(undo, callbacks.onUndo)
	on(ready, callbacks.onReady)

	-- Klávesnice 7 sloupců na 2 řádky: 1–5 a 6–0, vpravo Smazat a Vystřelit přes dva sloupce.
	local keypad = Instance.new("Frame")
	keypad.Name = "Keypad"
	keypad.BackgroundTransparency = 1
	keypad.Size = UDim2.fromScale(1, 1)
	keypad.Parent = actions
	local keys: { TextButton } = {}
	for i, digit in { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" } do
		local key = makeButton(keypad, "Key" .. digit, digit, "helper")
		key:SetAttribute("Column", (i - 1) % 5)
		key:SetAttribute("Row", if i <= 5 then 0 else 1)
		on(key, function()
			callbacks.onDigit(digit)
		end)
		table.insert(keys, key)
	end
	local delete = makeButton(keypad, "Delete", Texts.DELETE, "idle")
	delete:SetAttribute("Column", 5)
	delete:SetAttribute("Row", 0)
	on(delete, callbacks.onDelete)
	table.insert(keys, delete)
	local fire = makeButton(keypad, "Fire", Texts.FIRE, "main")
	fire:SetAttribute("Column", 5)
	fire:SetAttribute("Row", 1)
	on(fire, callbacks.onFire)

	-- Lehký stůl: jedno velké tlačítko, nahoře „Vystřelit 24“, pod tím menší „zasáhne 4 pole“.
	local tapFire = makeButton(actions, "TapToFire", "", "main")
	tapFire.Position = UDim2.new(0, 0, 0, 0)
	local tapTitle = UiTheme.label(tapFire, "Title", 26)
	tapTitle.Position = UDim2.fromOffset(0, 4)
	local tapNote = UiTheme.label(tapFire, "Note", 16)
	tapNote.FontFace = FONT_TEXT
	on(tapFire, callbacks.onFire)

	-- Moje moře: na vlastním tahu řádek nad klávesnicí, při prohlížení jediné tlačítko.
	local ownSea = makeButton(actions, "OwnSea", Texts.OWN_SEA, "helper")
	ownSea.Position = UDim2.new(0, 0, 0, 0)
	on(ownSea, callbacks.onOwnSea)

	local again = makeButton(actions, "Again", Texts.AGAIN, "main")
	again.Size = UDim2.new(1, 0, 0, START_HEIGHT)
	on(again, callbacks.onAgain)

	-- Odejít před startem a po konci partie: třetina řádku vlevo, hlavní akce dvě třetiny vpravo (u palce).
	-- Mezi nimi je mezera Config.LEAVE_GAP, ať se netrefí omylem. Výšku řádku nastaví render.
	local leave = makeButton(actions, "LeaveAction", Texts.LEAVE, "exit")
	UiTheme.exitIcon(leave)
	leave.Size = UDim2.new(1 / 3, -Config.LEAVE_GAP / 2, 0, START_HEIGHT)
	on(leave, callbacks.onLeave)
	for _, main in { start, again } do
		main.Size = UDim2.new(2 / 3, -Config.LEAVE_GAP / 2, 0, START_HEIGHT)
	end

	-- Na počítači nejvyšší info: zpráva a dva poslední výstřely (kvůli rámování kamery).
	flat:setInfoMax(MESSAGE_DESKTOP + 2 * SHOT_ROW + 2 * GAP)

	local self: Fields = {
		flat = flat,
		isPhone = false,
		message = message,
		shotsBox = shotsBox,
		shotRows = shotRows,
		start = start,
		placeBox = placeBox,
		direction = direction,
		shipIcon = shipIcon,
		random = random,
		clear = clear,
		undo = undo,
		ready = ready,
		timer = timer,
		keypad = keypad,
		keys = keys,
		fire = fire,
		tapFire = tapFire,
		tapTitle = tapTitle,
		tapNote = tapNote,
		again = again,
		leave = leave,
		ownSea = ownSea,
		connections = connections,
		view = nil,
	}
	return setmetatable(self, MatchPanel)
end

function MatchPanel._keyHeight(self: MatchPanel): number
	return if self.isPhone then KEY_PHONE else KEY_DESKTOP
end

-- Rozmístí tlačítka v akcích podle velikosti klávesy (poměrově, šířku dá BoardFlat).
function MatchPanel._layoutActions(self: MatchPanel)
	local keyH = self:_keyHeight()
	for _, key in self.keys do
		local col = key:GetAttribute("Column") :: number
		local row = key:GetAttribute("Row") :: number
		local span = if col == 5 then 2 else 1
		key.Position = UDim2.new(col / 7, GAP / 2, 0, row * (keyH + GAP))
		key.Size = UDim2.new(span / 7, -GAP, 0, keyH)
	end
	self.fire.Position = UDim2.new(5 / 7, GAP / 2, 0, keyH + GAP)
	self.fire.Size = UDim2.new(2 / 7, -GAP, 0, keyH)
	-- Rozmístění: dva řádky po třech (Otočit, Náhodně, Začít znovu / Vzít loď zpátky, Hotovo, odpočet).
	local third = UDim2.new(1 / 3, -GAP * 2 / 3, 0, keyH)
	local grid = {
		{ self.direction, self.random, self.clear },
		{ self.undo, self.ready, self.timer },
	}
	for r, line in grid do
		for c, item in line do
			item.Size = third
			item.Position = UDim2.new((c - 1) / 3, GAP * (c - 1) / 3, 0, (r - 1) * (keyH + GAP))
		end
	end
	self.tapFire.Size = UDim2.new(1, 0, 0, self:_tapHeight())
	self.ownSea.Size = UDim2.new(1, 0, 0, keyH)
end

-- Tlačítko lehkého stolu: o polovinu vyšší než klávesa, ať se vejde druhý řádek.
function MatchPanel._tapHeight(self: MatchPanel): number
	return math.floor(self:_keyHeight() * 1.5)
end

function MatchPanel.setPhone(self: MatchPanel, isPhone: boolean)
	self.isPhone = isPhone
	self:_layoutActions()
	if self.view then
		self:render(self.view)
	end
end

local function fillShot(row: ShotRow, line: ShotLine?)
	row.frame.Visible = line ~= nil
	if line then
		row.left.Text = if line.bottom ~= "" then `{line.top}<br/>{line.bottom}` else line.top
		row.right.Text = tostring(line.number)
	end
end

-- Výpis jednoho výstřelu: dvojice a × b nahoře, b × a dole, příklad, který trefil loď, červeně.
-- hit je seznam zasažených políček „řádek,sloupec“.
function MatchPanel.shotLine(n: number, size: number, hit: { string }): ShotLine
	local function part(a: number, b: number): string
		local text = `{a} × {b}`
		return if table.find(hit, `{a},{b}`) then `<font color="{RED_HEX}">{text}</font>` else text
	end
	local top, bottom = {}, {}
	for a = 1, size do
		local b = n // a
		if n % a == 0 and a <= b and b <= size then
			table.insert(top, part(a, b))
			if a ~= b then
				table.insert(bottom, part(b, a))
			end
		end
	end
	return { number = n, top = table.concat(top, "   "), bottom = table.concat(bottom, "   ") }
end

-- Výška zprávy, do které se text vejde v největším písmu (bez značek RichText).
function MatchPanel._messageHeight(self: MatchPanel, text: string): number
	if text == "" then
		return 0
	end
	local width = self.message.Parent and (self.message.Parent :: Frame).AbsoluteSize.X or 0
	if width <= 24 then
		return MESSAGE_DESKTOP
	end
	local plain = string.gsub(text, "<[^>]+>", "")
	local size = TextService:GetTextSize(plain, 22, FONT_MEASURE, Vector2.new(width - 24, math.huge))
	return math.ceil(size.Y) + 12 + 4
end

function MatchPanel.render(self: MatchPanel, view: View)
	self.view = view
	local phase = view.phase
	local keyH = self:_keyHeight()

	-- Info: zpráva a pod ní poslední výstřely.
	local rows = 0
	if view.showShots then
		fillShot(self.shotRows[1], view.mine)
		fillShot(self.shotRows[2], view.foe)
		-- Můj výstřel nahoře, když chybí, posune se soupeřův nahoru.
		local y = 0
		for _, row in self.shotRows do
			if row.frame.Visible then
				row.frame.Position = UDim2.new(0, 0, 0, y)
				y += SHOT_ROW + GAP
				rows += 1
			end
		end
	else
		for _, row in self.shotRows do
			row.frame.Visible = false
		end
	end
	local shotsH = if rows > 0 then rows * SHOT_ROW + (rows - 1) * GAP else 0
	self.shotsBox.Size = UDim2.new(1, 0, 0, shotsH)
	self.message.Size = UDim2.new(1, 0, 1, if shotsH > 0 then -shotsH - GAP else 0)
	self.message.Text = view.info
	self.message.Visible = view.info ~= ""
	-- Info je jen tak vysoké, jak je potřeba, ať nezakrývá stůl. Na telefonu podle délky zprávy.
	-- Vedle samotného tlačítka startu nebo Hrát znovu je zpráva stejně vysoká jako tlačítko (vyšší, jen když se text nevejde).
	local draft = phase == "idle" and view.draft == true
	local single = (phase == "idle" and view.canStart and not draft) or phase == "finished"
	local messageH = if self.isPhone then self:_messageHeight(view.info)
		elseif single and view.info ~= "" then math.max(START_HEIGHT, self:_messageHeight(view.info))
		else MESSAGE_DESKTOP
	self.message.TextYAlignment = if single and not self.isPhone then Enum.TextYAlignment.Center else Enum.TextYAlignment.Top
	self.flat:setInfoHeight(messageH + (if shotsH > 0 then shotsH + GAP else 0))

	-- Akce podle fáze.
	local showStart = phase == "idle" and view.canStart
	local showPlace = phase == "placing" or draft
	local battle = phase == "battle"
	local viewing = battle and view.viewingOwn
	local showOwn = battle and (view.viewingOwn or view.canViewOwn)
	local showKeys = battle and not view.tapToFire and not viewing
	local showTap = battle and view.tapToFire and not viewing
	-- Tlačítko Moje moře nad klávesnicí nebo tlačítkem výstřelu posune je o řádek níž.
	local ownShift = if showOwn and not viewing then keyH + GAP else 0
	self.ownSea.Visible = showOwn
	UiTheme.setText(self.ownSea, if viewing then Texts.BACK_TO_FIRE else Texts.OWN_SEA)
	self.keypad.Position = UDim2.new(0, 0, 0, ownShift)
	self.tapFire.Position = UDim2.new(0, 0, 0, ownShift)
	local showAgain = phase == "finished"
	self.start.Visible = showStart
	self.placeBox.Visible = showPlace
	self.keypad.Visible = showKeys
	self.tapFire.Visible = showTap
	self.again.Visible = showAgain
	-- Před startem a po konci je Odejít tady, ne vlevo nahoře (Main schová roh přes BoardFlat).
	local showLeave = phase == "idle" or phase == "finished"
	self.leave.Visible = showLeave
	-- Před startem jsou tlačítka pro lodě na stejném místě jako při rozmísťování a řádek Odejít a Hrát pod nimi.
	local rowY = if draft then 2 * keyH + 2 * GAP else 0
	self.leave.Position = UDim2.new(0, 0, 0, rowY)
	for _, main in { self.start, self.again } do
		main.Position = UDim2.new(1 / 3, Config.LEAVE_GAP / 2, 0, rowY)
	end
	self.ready.Visible = not draft
	self.timer.Visible = not draft
	if showStart then
		UiTheme.setText(self.start, view.startText)
		setEnabled(self.start, view.startEnabled)
	end
	if showAgain then
		UiTheme.setText(self.again, view.againText)
		setEnabled(self.again, view.againEnabled)
	end

	if showPlace then
		local canRotate = view.shipLength ~= nil and not view.placingDone
		self.shipIcon:set(view.shipLength, view.vertical, view.rotateAnimate == true)
		self.shipIcon:setEnabled(canRotate)
		setEnabled(self.ready, view.allPlaced and not view.placingDone)
		setEnabled(self.direction, canRotate)
		setEnabled(self.random, not view.placingDone)
		local anyShip = (view.shipsPlaced or 0) > 0 and not view.placingDone
		-- Bez lodí a po Hotovo jsou schované, místo zůstane prázdné (skryta-neaktivni-tlacitka).
		self.clear.Visible = anyShip
		self.undo.Visible = anyShip
		self.timer.Text = if view.secondsLeft then Texts.secondsLeft(view.secondsLeft) else ""
	end
	if showKeys then
		for _, key in self.keys do
			setEnabled(key, view.yourTurn)
		end
		setEnabled(self.fire, view.yourTurn and view.typed ~= "")
		UiTheme.setText(self.fire, if view.typed ~= "" then Texts.fireNumber(view.typed) else Texts.FIRE)
	end
	if showTap then
		-- Bez druhého řádku je nadpis přes celé tlačítko.
		local note = view.fireNote ~= ""
		self.tapTitle.Text = view.fireTitle
		-- Druhý řádek končí nad tmavším spodním lemem tlačítka (UiTheme, 88 % výšky).
		self.tapTitle.Size = UDim2.new(1, 0, if note then 0.56 else 1, -6)
		self.tapNote.Text = view.fireNote
		self.tapNote.Visible = note
		self.tapNote.Position = UDim2.fromScale(0, 0.54)
		self.tapNote.Size = UDim2.fromScale(1, 0.3)
		setEnabled(self.tapFire, view.canFire)
		for _, label in { self.tapTitle, self.tapNote } do
			label.TextColor3 = if view.canFire then C.text else C.muted
		end
	end

	local height = if draft
		then 2 * keyH + 2 * GAP + START_HEIGHT
		elseif showStart or showAgain or showLeave
		then START_HEIGHT
		-- Při prohlížení vlastního moře zůstane výška jako se střelbou: Zpět na střelbu je tam, kde bylo Moje moře.
		elseif viewing then (if view.tapToFire then self:_tapHeight() else 2 * keyH + GAP) + keyH + GAP
		elseif showTap then self:_tapHeight() + ownShift
		elseif showKeys then 2 * keyH + GAP + ownShift
		elseif showPlace then 2 * keyH + GAP
		else 0
	self.flat:setActionsHeight(height)
end

-- Po změně jazyka: stálé popisky. Ostatní složí render() (Main ho po změně zavolá).
function MatchPanel.relabel(self: MatchPanel)
	UiTheme.setText(self.random, Texts.RANDOM)
	UiTheme.setText(self.clear, Texts.RESTART_PLACING)
	UiTheme.setText(self.undo, Texts.UNDO_SHIP)
	UiTheme.setText(self.ready, Texts.READY)
	UiTheme.setText(self.leave, Texts.LEAVE)
	local delete = self.keypad:FindFirstChild("Delete") :: GuiButton?
	if delete then
		UiTheme.setText(delete, Texts.DELETE)
	end
	self.shipIcon:relabel()
	if self.view then
		self:render(self.view)
	end
end

-- Jen odpočet, bez celého vykreslení.
function MatchPanel.setSeconds(self: MatchPanel, seconds: number)
	self.timer.Text = Texts.secondsLeft(seconds)
end

function MatchPanel.destroy(self: MatchPanel)
	for _, c in self.connections do
		c:Disconnect()
	end
	table.clear(self.connections)
	-- Objekty leží v ScreenGui BoardFlat a zmizí s ním.
end

return MatchPanel
