--!strict
-- Klient u stolu: pozná z atributů TableId a Side, že hráč sedí, a spustí kameru, 3D stůl a obrazovku.
-- Partii řídí server: klient posílá úkony přes Remotes.MatchAction a kreslí pohled z Remotes.MatchState.
-- Míření a rozepsané číslo zůstávají jen tady, server dostane až vystřelené číslo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Hints = require(Shared:WaitForChild("Hints"))
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local Placement = require(Shared:WaitForChild("Placement"))
local SeaTheme = require(Shared:WaitForChild("SeaTheme"))
local Targets = require(Shared:WaitForChild("Targets"))
local BoardModel = require(script.Parent.BoardModel)
local Board3D = require(script.Parent.Board3D)
local BoardFlat = require(script.Parent.BoardFlat)
local CameraController = require(script.Parent.CameraController)
local MatchPanel = require(script.Parent.MatchPanel)
local Texts = require(script.Parent.Texts)

local SIZE: number = Config.GRID_SIZE
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local actionEvent = remotes:WaitForChild("MatchAction") :: RemoteEvent
local stateEvent = remotes:WaitForChild("MatchState") :: RemoteEvent

type Session = {
	tableId: string,
	side: number,
	apply: (payload: any) -> (),
	cleanup: () -> (),
}
local session: Session? = nil
-- Poslední pohled ze serveru. Může přijít dřív, než se sezení spustí.
local latest: any = nil
-- Telefon: false kompaktní pohled s plochou mřížkou (výchozí), true hraní na 3D stole.
-- Platí, dokud hráč hru nezavře, i po odchodu od stolu. Nikam se neukládá.
local standardView = false

stateEvent.OnClientEvent:Connect(function(payload: any)
	latest = payload
	local current = session
	if current then
		current.apply(payload)
	end
end)

-- Telefon: dotyková obrazovka s kratší stranou pod hranicí z Configu.
local function isPhone(): boolean
	local size = Workspace.CurrentCamera.ViewportSize
	return UserInputService.TouchEnabled and math.min(size.X, size.Y) < Config.PHONE_SHORT_SIDE
end

local function landscape(): boolean
	local size = Workspace.CurrentCamera.ViewportSize
	return size.X >= size.Y
end

-- Odchod od stolu: server hráče zvedne (akce leave). Skok je u stolu vypnutý, proto bez Humanoid.Jump.
-- Sit = false jen urychlí vstávání na klientovi, sedadlo uvolní server.
local function leaveSeat()
	actionEvent:FireServer("leave")
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
end

local function lastOf(list: any): any
	return if type(list) == "table" then list[#list] else nil
end

local DIGIT_KEYS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.Zero] = "0",
	[Enum.KeyCode.One] = "1",
	[Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3",
	[Enum.KeyCode.Four] = "4",
	[Enum.KeyCode.Five] = "5",
	[Enum.KeyCode.Six] = "6",
	[Enum.KeyCode.Seven] = "7",
	[Enum.KeyCode.Eight] = "8",
	[Enum.KeyCode.Nine] = "9",
	[Enum.KeyCode.KeypadZero] = "0",
	[Enum.KeyCode.KeypadOne] = "1",
	[Enum.KeyCode.KeypadTwo] = "2",
	[Enum.KeyCode.KeypadThree] = "3",
	[Enum.KeyCode.KeypadFour] = "4",
	[Enum.KeyCode.KeypadFive] = "5",
	[Enum.KeyCode.KeypadSix] = "6",
	[Enum.KeyCode.KeypadSeven] = "7",
	[Enum.KeyCode.KeypadEight] = "8",
	[Enum.KeyCode.KeypadNine] = "9",
}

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

	local aim = BoardModel.new(SIZE)
	local board3d = Board3D.new(model, side)
	local flat: any
	local panel: any
	local phone = isPhone()
	local alive = true

	-- Stav obrazovky, který nepatří serveru.
	local payload: any = nil
	local typed = ""
	local vertical = false
	local message: string? = nil -- zpráva po události, zmizí při dalším míření
	local deadline: number? = nil -- os.clock() konce rozmístění

	local function phase(): string?
		return if payload then payload.phase else nil
	end

	local function myTurn(): boolean
		return payload ~= nil and payload.phase == "battle" and payload.yourTurn == true
	end

	local function secondsLeft(): number?
		if not deadline then
			return nil
		end
		return math.max(0, math.ceil(deadline - os.clock()))
	end

	-- Nápověda k zamířenému políčku podle stolu: opakovaný součet a soused.
	local function hintLines(): { string }
		local row, col = aim.row, aim.col
		if not row or not col or not aim.showSum then
			return {}
		end
		local lines = {}
		local sum = Hints.sum(row, col, aim.flip)
		if aim.tapToFire then
			-- Lehký stůl: proč je na políčku to číslo, součet i s výsledkem. Použité číslo se nevystřelí.
			local n = row * col
			if phase() == "battle" and aim.fired[n] then
				table.insert(lines, Texts.error("repeated", n) :: string)
			end
			table.insert(lines, Texts.why(n))
			table.insert(lines, `{Texts.sumLabel(sum.count, sum.size, sum.byRows)}: {Texts.sumResult(sum.count, sum.size)}`)
			return lines
		end
		table.insert(lines, `{Texts.sumLabel(sum.count, sum.size, sum.byRows)}: {Texts.sumTerms(sum.count, sum.size)}`)
		if phase() == "battle" then
			local hits = {}
			for _, shot in payload.shots do
				for _, cell in shot.hit do
					table.insert(hits, cell)
				end
			end
			local near = Hints.neighbour(row, col, hits)
			if near then
				table.insert(lines, Texts.neighbour(near.n, near.d))
			end
		end
		return lines
	end

	-- Výzva, když není co jiného říct.
	local function prompt(): string
		local p = phase()
		local touch = UserInputService.TouchEnabled
		if p == "idle" then
			return if payload.canStart then Texts.START_HINT else Texts.SEAT_TAKEN
		elseif p == "placing" then
			return if touch then Texts.PLACE_PROMPT else Texts.PLACE_PROMPT_MOUSE
		elseif p == "battle" then
			if not payload.yourTurn then
				return Texts.FOE_TURN
			end
			return if aim.tapToFire then Texts.YOUR_TURN_TAP else Texts.YOUR_TURN
		elseif p == "finished" then
			return `{if payload.won then Texts.WON else Texts.LOST} {Texts.shotCount(#payload.shots, #payload.foeShots)}`
		end
		return if touch then Texts.AIM_PROMPT else Texts.AIM_PROMPT_MOUSE
	end

	local function render()
		if not alive then
			return
		end
		local p = phase()
		local ships = if payload and payload.ships then payload.ships else {}
		local foeShots = if payload and payload.foeShots then payload.foeShots else {}
		local blocked = if p == "placing" and not payload.ready then Placement.blocked(ships) else {}
		local foeMarks = BoardModel.marks(foeShots, SIZE)

		-- Mřížka na telefonu: vlastní moře při rozmísťování, moře soupeře při míření, jinak 3D stůl.
		-- Ve standardním pohledu je mřížka schovaná pořád a hraje se na 3D stole.
		local mode = if phone and standardView
			then "hidden"
			elseif p == "placing"
			then "own"
			elseif p == nil or p == "idle" or myTurn() then "enemy"
			else "hidden"
		flat:setMode(mode)
		-- Během rozmísťování a souboje se Odejít nejdřív zeptá.
		flat:setLeaveConfirm(p == "placing" or p == "battle")

		-- Výsledek v příkladu: známý výsledek, jinak rozepsané číslo, jinak „?“.
		local result: string? = nil
		if aim.row and aim.col then
			local goal = BoardModel.cell(aim, aim.row, aim.col).text
			result = if goal and goal ~= "?" then goal elseif typed ~= "" then typed else nil
		end

		-- Políčka posledního výstřelu obou hráčů (svatozář žlutě a fialově).
		local mineFresh, foeFresh = {}, {}
		if p == "battle" or p == "finished" then
			local a, b = lastOf(payload.shots), lastOf(foeShots)
			for _, cell in (if a then MathUtils.cellsFor(a.number) else {}) do
				mineFresh[cell] = true
			end
			for _, cell in (if b then MathUtils.cellsFor(b.number) else {}) do
				foeFresh[cell] = true
			end
		end
		board3d:setFresh(mineFresh, foeFresh)
		flat:setFresh(mineFresh, foeFresh)

		-- Podoba moře podle stolu a vraky soupeřových lodí ze shot.sunk.
		local theme = SeaTheme.forLevel(payload and payload.tableLevel)
		board3d:setTheme(theme)
		flat:setTheme(theme)
		local wrecks: { { string } } = {}
		for _, shot in (if payload and payload.shots then payload.shots else {}) do
			for _, ship in shot.sunk or {} do
				table.insert(wrecks, ship)
			end
		end
		board3d:render(aim, wrecks)
		board3d:renderOwn({ ships = ships, blocked = blocked, foeMarks = foeMarks })
		board3d:renderFoeShips(if p == "finished" then payload.foeShips else nil)
		flat:render(aim, result)
		flat:renderOwn(BoardModel.cellSet(ships), blocked, foeMarks)

		local lines = {}
		if message then
			table.insert(lines, message)
		end
		for _, line in hintLines() do
			table.insert(lines, line)
		end
		if #lines == 0 then
			table.insert(lines, prompt())
		end

		-- Lehký stůl: číslo zamířeného políčka pro tlačítko výstřelu.
		local aimed = if aim.row and aim.col then aim.row * aim.col else nil
		local mine, foe = nil, nil
		if p == "battle" or p == "finished" then
			local a, b = lastOf(payload.shots), lastOf(foeShots)
			mine = if a then MatchPanel.shotLine(a.number, SIZE, a.hit) else nil
			foe = if b then MatchPanel.shotLine(b.number, SIZE, b.hit) else nil
		end
		panel:render({
			phase = p,
			canStart = payload ~= nil and payload.canStart == true,
			info = table.concat(lines, "\n"),
			vertical = vertical,
			allPlaced = p == "placing" and Placement.nextLength(ships) == nil,
			secondsLeft = secondsLeft(),
			yourTurn = myTurn(),
			typed = typed,
			tapToFire = aim.tapToFire,
			reach = if aimed then Texts.reach(aimed, #MathUtils.cellsFor(aimed)) else Texts.PICK_CELL,
			fireNumber = aimed,
			canFire = myTurn() and aimed ~= nil and not aim.fired[aimed],
			-- Na telefonu na šířku při míření není na výpis místo.
			showShots = not (phone and aim.row ~= nil and landscape()),
			mine = mine,
			foe = foe,
		})

		-- Kamera až po rozvržení panelu: vlastní moře při rozmísťování a když střílí soupeř,
		-- jinak moře soupeře, vždy ve volné části obrazovky.
		local ownView = p == "placing" or (p == "battle" and not myTurn())
		CameraController.sit(model, side, if ownView then "own" else "enemy", flat:freeRect())
	end

	-- Zpráva k události ze serveru.
	local function describe(event: any): string?
		local kind = event.kind
		if kind == "start" then
			return if event.first == "you" then Texts.YOU_START else Texts.FOE_STARTS
		elseif kind == "shot" then
			local list = if event.by == "you" then payload.shots else payload.foeShots
			local shot = lastOf(list)
			if not shot then
				return nil
			end
			local text = Texts.shot(event.by == "you", shot.number, SIZE, #shot.hit, #shot.sunk, shot.superBomb == true)
			if payload.phase == "finished" then
				text ..= "\n" .. prompt()
			elseif event.by == "foe" and payload.yourTurn then
				text ..= " " .. Texts.NOW_YOU
			end
			return text
		elseif kind == "placed" then
			local ships = payload.ships or {}
			if Placement.nextLength(ships) == nil then
				return Texts.ALL_PLACED
			end
			return nil
		elseif kind == "error" then
			if event.code == "not_in_table" and type(event.number) == "number" then
				return MathUtils.whyMissing(event.number)
			end
			return Texts.error(event.code, event.number)
		end
		return nil
	end

	local function apply(newPayload: any)
		local before = phase()
		payload = newPayload
		local p = phase()
		if p ~= before then
			-- Nová fáze: míření, rozepsané číslo a stará zpráva neplatí.
			BoardModel.clear(aim)
			typed = ""
			message = nil
		end
		local level = Config.TABLES[if payload then payload.tableLevel else 1] or Config.TABLES[1]
		BoardModel.setLevel(aim, level.showNumbers, level.showSum, level.tapToFire)
		flat:setLevelName(level.name)
		local shots = if payload and payload.shots then payload.shots else {}
		BoardModel.setShots(aim, shots)
		-- Lehký stůl během souboje: dosah čísel a kam střílet po zásahu, jen z vlastních výstřelů.
		if level.tapToFire and p == "battle" then
			BoardModel.setTargets(aim, Targets.reach(shots), Targets.follow(shots))
		else
			BoardModel.setTargets(aim, {}, {})
		end
		deadline = if payload and type(payload.secondsLeft) == "number" then os.clock() + payload.secondsLeft else nil
		local event = payload and payload.event
		if type(event) == "table" then
			local text = describe(event)
			if text then
				message = text
			end
			if event.kind == "shot" and event.by == "you" then
				BoardModel.clear(aim)
				typed = ""
			end
		end
		render()
	end

	-- ---------- Úkony hráče ----------

	local function send(action: string, data: any?)
		actionEvent:FireServer(action, data)
	end

	local function aimAt(row: number, col: number)
		local p = phase()
		if p == "placing" or p == "finished" then
			return
		end
		if BoardModel.tap(aim, row, col) then
			message = nil
			typed = ""
			render()
		end
	end

	local function placeAt(row: number, col: number)
		if phase() == "placing" and not payload.ready then
			send("place", { row = row, col = col, vertical = vertical })
		end
	end

	-- Lehký stůl je bez klávesnice: číslice a mazání se ignorují.
	local function digit(d: string)
		if not myTurn() or aim.tapToFire then
			return
		end
		-- Nejvýš tři číslice a bez nul na začátku.
		local text = string.gsub(typed .. d, "^0+", "")
		typed = string.sub(text, 1, 3)
		render()
	end

	local function delete()
		if myTurn() and not aim.tapToFire and typed ~= "" then
			typed = string.sub(typed, 1, -2)
			render()
		end
	end

	local function fire()
		if not myTurn() then
			return
		end
		-- Lehký stůl: vystřelí číslo zamířeného políčka, jen když ještě nebylo použité.
		if aim.tapToFire then
			local row, col = aim.row, aim.col
			if row and col and not aim.fired[row * col] then
				send("fire", { number = row * col })
			end
			return
		end
		if typed == "" then
			return
		end
		local n = tonumber(typed) :: number
		local row, col = aim.row, aim.col
		typed = ""
		-- Míří na políčko a číslo nesedí: nic se neposílá, tah zůstává.
		if row and col and n ~= row * col then
			message = Texts.WRONG_ANSWER
			render()
			return
		end
		send("fire", { number = n })
		render()
	end

	flat = BoardFlat.new({
		onTap = function(row: number, col: number)
			if flat.mode == "own" then
				placeAt(row, col)
			else
				aimAt(row, col)
			end
		end,
		onFlip = function(flip: boolean)
			if BoardModel.setFlip(aim, flip) then
				render()
			end
		end,
		onLeave = leaveSeat,
		onView = function()
			standardView = not standardView
			flat:setView(standardView)
			render()
		end,
	})
	flat:setView(standardView)
	panel = MatchPanel.new(flat, {
		onStart = function()
			if phase() == "idle" and payload.canStart then
				send("start")
			end
		end,
		onDirection = function()
			vertical = not vertical
			render()
		end,
		onRandom = function()
			if phase() == "placing" then
				send("random")
			end
		end,
		onReady = function()
			if phase() == "placing" then
				send("ready")
			end
		end,
		onDigit = digit,
		onDelete = delete,
		onFire = fire,
		onAgain = function()
			if phase() == "finished" then
				send("again")
			end
		end,
	})
	flat:setPhone(phone)
	panel:setPhone(phone)
	apply(latest)
	send("sync")

	local connections: { RBXScriptConnection } = {}
	-- Na počítači a v standardním pohledu telefonu se míří a rozmisťuje přímo na 3D stole,
	-- v kompaktním pohledu telefonu na ploché mřížce.
	table.insert(
		connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if processed then
				return
			end
			local kind = input.UserInputType
			if kind == Enum.UserInputType.Keyboard then
				local d = DIGIT_KEYS[input.KeyCode]
				if d then
					digit(d)
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					delete()
				elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
					fire()
				end
				return
			end
			if (phone and not standardView) or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
				return
			end
			local row, col, desk = board3d:pick(Vector2.new(input.Position.X, input.Position.Y))
			if not row or not col then
				return
			end
			if desk == "own" then
				placeAt(row, col)
			elseif desk == "enemy" then
				aimAt(row, col)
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
				panel:setPhone(phone)
			end
			-- Jiná velikost okna: přerovnat a znovu zarámovat desku kamerou.
			render()
		end)
	)
	-- Odpočet rozmístění.
	task.spawn(function()
		local shown: number? = nil
		while alive do
			local s = secondsLeft()
			if s and s ~= shown and phase() == "placing" then
				shown = s
				panel:setSeconds(s)
			end
			task.wait(0.2)
		end
	end)

	session = {
		tableId = tableId,
		side = side,
		apply = apply,
		cleanup = function()
			alive = false
			for _, connection in connections do
				connection:Disconnect()
			end
			panel:destroy()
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
