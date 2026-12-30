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
local ShotTimeline = require(Shared:WaitForChild("ShotTimeline"))
local Targets = require(Shared:WaitForChild("Targets"))
local BoardModel = require(script.Parent.BoardModel)
local AlbumView = require(script.Parent.AlbumView)
local Board3D = require(script.Parent.Board3D)
local BoardFlat = require(script.Parent.BoardFlat)
local CameraController = require(script.Parent.CameraController)
local EndBanner = require(script.Parent.EndBanner)
local EnvironmentController = require(script.Parent.EnvironmentController)
local MatchPanel = require(script.Parent.MatchPanel)
local ShotFx = require(script.Parent.ShotFx)
local SoundFx = require(script.Parent.SoundFx)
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
-- Přepínače Zvuk a Efekty: platí stejně jako pohled, do zavření hry.
local soundOn = true
local fewerEffects = false -- méně efektů: bez letu, otřesu, záblesků, zrcadla a mlhy
local sounds = SoundFx.new()
-- Den a noc a pohyb okolí. Mimo stůl je vždy den.
local environment = EnvironmentController.new()
-- Album a mince mimo stůl. Postup posílá server jen tomuto hráči.
local album = AlbumView.new()
local progressEvent = remotes:WaitForChild("Progress") :: RemoteEvent
progressEvent.OnClientEvent:Connect(function(summary: any)
	album:setSummary(summary)
end)
;(remotes:WaitForChild("ProgressRequest") :: RemoteEvent):FireServer()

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
	-- Efekt výstřelu: do jeho konce je vidět stav před výstřelem a políčka se mění při dopadu.
	local fx = ShotFx.new()
	local banner = EndBanner.new()
	local sawBattle = false -- souboj proběhl v tomto sezení: konec partie se ukáže s animací
	local lightDecided = false -- den nebo noc už podle pohledu ze serveru nastavené
	environment:setSeated(true)
	type Effect = { by: string, number: number, started: number, text: string? }
	local effect: Effect? = nil
	local effectGeneration = 0
	-- Po konci efektu kamera chvíli zůstane na moři, kam se střílelo (os.clock() konce).
	local hold: { own: boolean, untilTime: number }? = nil

	local function phase(): string?
		return if payload then payload.phase else nil
	end

	local function myTurn(): boolean
		return payload ~= nil and payload.phase == "battle" and payload.yourTurn == true and payload.youReplaced ~= true
	end

	-- Soupeř: "computer", nebo "player". Když za druhého hráče dohrává počítač, texty mluví o počítači.
	local function foeKind(): string?
		if payload and payload.foeReplaced then
			return "computer"
		end
		return if payload then payload.foe else nil
	end

	-- Hráč smí mířit čísly a střílet: je na tahu a žádná střela neletí.
	local function canAct(): boolean
		return myTurn() and effect == nil
	end

	-- Výstřely tak, jak jsou teď vidět. Během efektu má poslední výstřel střílejícího
	-- jen políčka, která už dopadla (BoardModel.marks podle shown).
	local function shownShots(list: { any }, by: string): { any }
		local e = effect
		if not e or e.by ~= by or #list == 0 then
			return list
		end
		local out = table.clone(list)
		local last = list[#list]
		out[#out] = {
			number = last.number,
			hit = last.hit,
			sunk = last.sunk,
			superBomb = last.superBomb,
			shown = ShotTimeline.revealed(last.number, os.clock() - e.started),
		}
		return out
	end

	-- Výstřely bez toho, který ještě letí (výpis, nápověda lehkého stolu).
	local function landedShots(list: { any }, by: string): { any }
		local e = effect
		if not e or e.by ~= by or #list == 0 then
			return list
		end
		local out = table.clone(list)
		table.remove(out)
		return out
	end

	-- Dopadla už všechna políčka výstřelu?
	local function complete(shot: any): boolean
		if not shot.shown then
			return true
		end
		for _, cell in MathUtils.cellsFor(shot.number) do
			if not shot.shown[cell] then
				return false
			end
		end
		return true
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
		local e = effect
		-- Lehký stůl: co se děje a co dělat, říká během souboje tlačítko výstřelu. Info se neopakuje.
		if aim.tapToFire and (e or phase() == "battle") then
			return ""
		end
		if e then
			return if e.by == "you" then Texts.SHOT_FLYING else Texts.foeFlying(foeKind())
		end
		local p = phase()
		local touch = UserInputService.TouchEnabled
		if p == "idle" then
			if payload.reason == "busy" then
				return Texts.BUSY
			elseif payload.reason == "together" then
				return if payload.waitingAgain then Texts.WAIT_AGAIN else Texts.TOGETHER_HINT
			end
			return Texts.START_HINT
		elseif p == "placing" then
			return if touch then Texts.PLACE_PROMPT else Texts.PLACE_PROMPT_MOUSE
		elseif p == "battle" then
			if payload.youReplaced then
				return Texts.REPLACED
			elseif not payload.yourTurn then
				return Texts.foeTurn(foeKind())
			end
			return Texts.YOUR_TURN
		elseif p == "finished" then
			return ""
		end
		return if touch then Texts.AIM_PROMPT else Texts.AIM_PROMPT_MOUSE
	end

	local function render()
		if not alive then
			return
		end
		local p = phase()
		local ships = if payload and payload.ships then payload.ships else {}
		local allShots = if payload and payload.shots then payload.shots else {}
		local allFoeShots = if payload and payload.foeShots then payload.foeShots else {}
		-- Během efektu stav před výstřelem, políčka se mění při dopadu.
		local myShots = shownShots(allShots, "you")
		local foeShots = shownShots(allFoeShots, "foe")
		local blocked = if p == "placing" and not payload.ready then Placement.blocked(ships) else {}
		local foeMarks = BoardModel.marks(foeShots, SIZE)
		BoardModel.setShots(aim, myShots)
		-- Lehký stůl během souboje: dosah čísel a kam střílet po zásahu, jen z dopadlých výstřelů.
		if aim.tapToFire and p == "battle" then
			local landed = landedShots(allShots, "you")
			BoardModel.setTargets(aim, Targets.reach(landed), Targets.follow(landed))
		else
			BoardModel.setTargets(aim, {}, {})
		end
		-- Partie skončila posledním výstřelem, který ještě letí: konec se ukáže až po dopadu.
		local shownPhase = if effect and p == "finished" then "battle" else p

		-- Mřížka na telefonu: vlastní moře při rozmísťování, moře soupeře při míření, jinak 3D stůl.
		-- Ve standardním pohledu je mřížka schovaná pořád a hraje se na 3D stole.
		-- Během letu střel se na telefonu ukáže 3D stůl.
		local mode = if phone and standardView
			then "hidden"
			elseif effect then "hidden"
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
			-- Během efektu jen políčka, která už dopadla; po dopadu krátce zablikají.
			local a, b = lastOf(myShots), lastOf(foeShots)
			for _, cell in (if a then MathUtils.cellsFor(a.number) else {}) do
				if not a.shown or a.shown[cell] then
					mineFresh[cell] = true
				end
			end
			for _, cell in (if b then MathUtils.cellsFor(b.number) else {}) do
				if not b.shown or b.shown[cell] then
					foeFresh[cell] = true
				end
			end
		end
		board3d:setFresh(mineFresh, foeFresh)
		flat:setFresh(mineFresh, foeFresh)

		-- Podoba moře podle stolu a vraky soupeřových lodí ze shot.sunk.
		local theme = SeaTheme.forLevel(payload and payload.tableLevel)
		board3d:setTheme(theme)
		flat:setTheme(theme)
		local wrecks: { { string } } = {}
		for _, shot in myShots do
			-- Vrak až po posledním dopadu výstřelu.
			for _, ship in (if complete(shot) then shot.sunk or {} else {}) do
				table.insert(wrecks, ship)
			end
		end
		board3d:render(aim, wrecks)
		board3d:renderOwn({ ships = ships, blocked = blocked, foeMarks = foeMarks })
		board3d:renderFoeShips(if shownPhase == "finished" then payload.foeShips else nil)
		flat:render(aim, result)
		flat:renderOwn(BoardModel.cellSet(ships), blocked, foeMarks)

		local lines = {}
		-- Dlouho na tahu (jen ve dvou): laskavé upozornění nad vším ostatním.
		if canAct() and payload.turnWarning then
			table.insert(lines, Texts.TURN_WARNING)
		end
		if message then
			table.insert(lines, message)
		end
		-- Za odešlého soupeře hraje počítač: připomínka po celý souboj (zpráva o odchodu se hned přepíše).
		if p == "battle" and payload.foeReplaced and message ~= Texts.FOE_LEFT then
			table.insert(lines, Texts.FOE_REPLACED)
		end
		if p == "finished" and payload.waitingAgain then
			table.insert(lines, Texts.WAIT_AGAIN)
		end
		-- Lodě jsou hotové, soupeř ještě rozmisťuje: jen čekání, žádná výzva k Hotovo.
		local placingDone = p == "placing" and payload.ready == true
		if placingDone then
			lines = { Texts.WAITING }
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
			-- Výpis ukáže výstřel až po dopadu, do té doby ten předchozí.
			local a, b = lastOf(landedShots(allShots, "you")), lastOf(landedShots(allFoeShots, "foe"))
			mine = if a then MatchPanel.shotLine(a.number, SIZE, a.hit) else nil
			foe = if b then MatchPanel.shotLine(b.number, SIZE, b.hit) else nil
		end
		panel:render({
			phase = shownPhase,
			canStart = payload ~= nil and payload.canStart == true,
			-- Ve dvou se hraje spolu, kdo už klepl, čeká. Po odchodu soupeře se nabídne počítač.
			startText = if payload and payload.reason == "together" then Texts.TOGETHER else Texts.START,
			startEnabled = not (payload and payload.waitingAgain),
			againText = if payload and payload.together then Texts.TOGETHER
				elseif payload and payload.alone and payload.foe == "player" then Texts.START
				else Texts.AGAIN,
			againEnabled = not (payload and payload.waitingAgain),
			info = table.concat(lines, "\n"),
			vertical = vertical,
			allPlaced = p == "placing" and Placement.nextLength(ships) == nil,
			placingDone = placingDone,
			secondsLeft = secondsLeft(),
			yourTurn = canAct(),
			typed = typed,
			tapToFire = aim.tapToFire,
			-- Lehký stůl: jedno tlačítko. Když hráč nemůže střílet, říká proč (letí střela, hraje počítač).
			-- Jinak „Vystřelit 24“ a pod tím dosah, bez míření výzva vybrat políčko.
			fireTitle = if effect
				then (if effect.by == "you" then Texts.SHOT_FLYING else Texts.foeFlying(foeKind()))
				elseif payload and payload.youReplaced then Texts.REPLACED
				elseif not canAct() then Texts.foeTurn(foeKind())
				elseif aimed then Texts.fireNumber(aimed)
				else Texts.PICK_CELL,
			fireNote = if not aimed or not canAct() then ""
				elseif aim.fired[aimed] then Texts.USED
				else Texts.reach(#MathUtils.cellsFor(aimed)),
			canFire = canAct() and aimed ~= nil and not aim.fired[aimed],
			-- Na telefonu na šířku při míření není na výpis místo.
			showShots = not (phone and aim.row ~= nil and landscape()),
			mine = mine,
			foe = foe,
		})

		-- Kamera až po rozvržení panelu: vlastní moře při rozmísťování a když střílí soupeř,
		-- jinak moře soupeře, vždy ve volné části obrazovky.
		-- Během efektu kamera ukazuje moře, kam se střílí.
		-- Velký nápis s výsledkem, až je konec partie vidět (po dopadu posledního výstřelu).
		if p == "finished" and effect == nil then
			if not banner.visible then
				local won = payload.won == true
				banner:show(
					won,
					if won then Texts.WON else Texts.lost(foeKind()),
					Texts.shotCount(#allShots, #allFoeShots, foeKind()),
					Texts.rewards(payload.rewards),
					sawBattle and not fewerEffects
				)
			end
		else
			banner:hide()
		end
		local free = flat:freeRect()
		banner:place(free)
		-- Kamera ukáže moře pod nápisem, ať ho nezakryje.
		local share = banner:share()
		if share > 0 then
			free = { x0 = free.x0, y0 = math.min(free.y0 + share, free.y1 - 0.1), x1 = free.x1, y1 = free.y1 }
		end

		local e = effect
		local h = hold
		local ownView = if e
			then e.by == "foe"
			elseif h and os.clock() < h.untilTime then h.own
			-- Po prohře zůstane vlastní moře s poslední potopenou lodí, po výhře moře soupeře.
			else p == "placing" or (p == "battle" and not myTurn()) or (p == "finished" and payload.won == false)
		CameraController.sit(model, side, if ownView then "own" else "enemy", free)
	end

	-- Zpráva k události ze serveru.
	local function describe(event: any): string?
		local kind = event.kind
		if kind == "start" then
			if event.first ~= "you" then
				return Texts.foeStarts(foeKind())
			end
			return if aim.tapToFire then Texts.YOU_START_TAP else Texts.YOU_START
		elseif kind == "shot" then
			local list = if event.by == "you" then payload.shots else payload.foeShots
			local shot = lastOf(list)
			if not shot then
				return nil
			end
			local text =
				Texts.shot(event.by == "you", shot.number, SIZE, #shot.hit, #shot.sunk, shot.superBomb == true, foeKind())
			-- Výsledek partie ukazuje velký nápis (EndBanner), zpráva říká jen, co výstřel udělal.
			if payload.phase ~= "finished" and event.by == "foe" and payload.yourTurn then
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
			return Texts.error(event.code, event.number, foeKind())
		elseif kind == "forfeit" then
			return if event.by == "you" then Texts.FORFEIT_YOU else Texts.FORFEIT_FOE
		elseif kind == "foe_left" then
			return Texts.FOE_LEFT
		elseif kind == "replaced" then
			return Texts.REPLACED
		end
		return nil
	end

	-- Konec efektu: střely zmizí, ukáže se zpráva s výsledkem. Volá se i při přeskočení.
	local function finishEffect()
		local e = effect
		if not e then
			return
		end
		effect = nil
		fx:cancel()
		board3d:setAnimate(false)
		if e.text then
			message = e.text
		end
	end

	-- Efekt výstřelu: střely, dopady a postupné odkrývání políček podle ShotTimeline.
	-- Znělka na konci partie, až je výsledek vidět.
	local function endingSound()
		if payload and payload.phase == "finished" then
			sounds:play(if payload.won then "win" else "lose")
		end
	end

	local function startEffect(by: string, shot: any, text: string?)
		finishEffect()
		effectGeneration += 1
		local generation = effectGeneration
		local function later(seconds: number, fn: () -> ())
			task.delay(seconds, function()
				if alive and effectGeneration == generation then
					fn()
				end
			end)
		end
		-- Zvuky výstřelu v časech dopadů. Při méně efektech všechny hned.
		for _, cue in ShotTimeline.sounds(shot, fewerEffects) do
			if cue.at <= 0 then
				sounds:play(cue.sound)
			else
				later(cue.at, function()
					sounds:play(cue.sound)
				end)
			end
		end
		if fewerEffects then
			-- Méně efektů: nic neletí, výsledek i zpráva hned. Kamera chvíli zůstane na zasaženém moři.
			message = text
			hold = { own = by == "foe", untilTime = os.clock() + Config.CAMERA_HOLD }
			endingSound()
			later(Config.CAMERA_HOLD + 0.01, render)
			return
		end
		hold = nil
		message = nil
		effect = { by = by, number = shot.number, started = os.clock(), text = text }
		board3d:setAnimate(true)
		local desk: Board3D.Desk = if by == "you" then "enemy" else "own"
		fx:play(shot.number, shot.hit, {
			cellPosition = function(row: number, col: number): Vector3
				return board3d:cellPosition(desk, row, col)
			end,
			launch = board3d:launchPoint(by == "you"),
			center = board3d:cellPosition(desk, 5.5, 5.5),
		})
		for _, impact in ShotTimeline.impacts(shot.number) do
			later(impact.at + 0.01, render)
		end
		later(ShotTimeline.ends(shot.number), function()
			finishEffect()
			-- Kamera ještě chvíli ukazuje, kam střely dopadly, pak se přesune.
			hold = { own = by == "foe", untilTime = os.clock() + Config.CAMERA_HOLD }
			endingSound()
			render()
			later(Config.CAMERA_HOLD + 0.01, render)
		end)
	end

	-- Mlha nad mořem soupeře: při rozmísťování, na začátku souboje se rozestoupí. Při méně efektech není.
	local function syncFog(event: any?)
		local p = phase()
		if fewerEffects then
			board3d:setFog("off")
		elseif p == "placing" then
			board3d:setFog("on")
		elseif type(event) == "table" and event.kind == "start" then
			board3d:setFog("clear")
		else
			board3d:setFog("off")
		end
	end

	local function apply(newPayload: any)
		local before = phase()
		payload = newPayload
		local p = phase()
		if p == "battle" then
			sawBattle = true
		end
		if p ~= before then
			-- Nová fáze: míření, rozepsané číslo a stará zpráva neplatí.
			BoardModel.clear(aim)
			typed = ""
			message = nil
		end
		-- Noc u těžkého stolu podle obtížnosti z pohledu serveru. Během rozehrané partie se nepřepne,
		-- jen první pohled po usednutí rozhodne i uprostřed partie.
		if payload and type(payload.tableLevel) == "number" and (not lightDecided or (p ~= "placing" and p ~= "battle")) then
			lightDecided = true
			environment:setNight(payload.tableLevel == Config.ENV_NIGHT_LEVEL)
		end
		local level = Config.TABLES[if payload then payload.tableLevel else 1] or Config.TABLES[1]
		BoardModel.setLevel(aim, level.showNumbers, level.showSum, level.tapToFire)
		flat:setLevelName(level.name)
		deadline = if payload and type(payload.secondsLeft) == "number" then os.clock() + payload.secondsLeft else nil
		local event = payload and payload.event
		if type(event) == "table" then
			-- Nový výstřel přeskočí běžící efekt, než se složí zpráva.
			if event.kind == "shot" then
				finishEffect()
			end
			local text = describe(event)
			local list = if event.by == "you" then payload.shots else payload.foeShots
			local shot = if event.kind == "shot" then lastOf(list) else nil
			if shot then
				-- Zpráva s výsledkem až po dopadu.
				startEffect(event.by, shot, text)
			elseif text then
				message = text
			end
			if event.kind == "shot" and event.by == "you" then
				BoardModel.clear(aim)
				typed = ""
			end
			if event.kind == "start" then
				sounds:play("horn")
			elseif event.kind == "error" then
				sounds:play("nope")
			end
		end
		syncFog(event)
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
			sounds:play("tap")
			message = nil
			typed = ""
			render()
		end
	end

	local function placeAt(row: number, col: number)
		if phase() == "placing" and not payload.ready then
			sounds:play("tap")
			send("place", { row = row, col = col, vertical = vertical })
		end
	end

	-- Lehký stůl je bez klávesnice: číslice a mazání se ignorují.
	local function digit(d: string)
		if not canAct() or aim.tapToFire then
			return
		end
		-- Nejvýš tři číslice a bez nul na začátku.
		local text = string.gsub(typed .. d, "^0+", "")
		typed = string.sub(text, 1, 3)
		render()
	end

	local function delete()
		if canAct() and not aim.tapToFire and typed ~= "" then
			typed = string.sub(typed, 1, -2)
			render()
		end
	end

	local function fire()
		if not canAct() then
			return
		end
		-- Lehký stůl: vystřelí číslo zamířeného políčka, jen když ještě nebylo použité.
		if aim.tapToFire then
			local row, col = aim.row, aim.col
			if row and col and not aim.fired[row * col] then
				send("fire", { number = row * col })
			elseif row and col then
				sounds:play("nope")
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
			sounds:play("nope")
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
		onSound = function()
			soundOn = not soundOn
			sounds:setEnabled(soundOn)
			flat:setToggles(soundOn, fewerEffects)
		end,
		onEffects = function()
			fewerEffects = not fewerEffects
			environment:setFewerEffects(fewerEffects)
			flat:setToggles(soundOn, fewerEffects)
			-- Běžící efekt se dokončí hned, mlha zmizí nebo se vrátí.
			if fewerEffects then
				finishEffect()
			end
			syncFog(nil)
			render()
		end,
	})
	flat:setView(standardView)
	flat:setToggles(soundOn, fewerEffects)
	panel = MatchPanel.new(flat, {
		onStart = function()
			if phase() == "idle" and payload.canStart and not payload.waitingAgain then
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
			if phase() == "finished" and not payload.waitingAgain then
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
			effectGeneration += 1
			effect = nil
			fx:destroy()
			banner:destroy()
			-- Po odchodu od stolu je vždy den.
			environment:setSeated(false)
			environment:setNight(false)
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
	-- Album jen mimo stůl; usednutí ho zavře.
	album:setVisible(session == nil and typeof(player:GetAttribute("TableId")) ~= "string")
	busy = false
end

player:GetAttributeChangedSignal("TableId"):Connect(update)
player:GetAttributeChangedSignal("Side"):Connect(update)
task.spawn(update)
