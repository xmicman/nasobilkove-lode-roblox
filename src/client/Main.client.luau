--!strict
-- Klient u stolu: pozná z atributů TableId a Side, že hráč sedí, a spustí kameru, 3D stůl a obrazovku.
-- Partii řídí server: klient posílá úkony přes Remotes.MatchAction a kreslí pohled z Remotes.MatchState.
-- Míření a rozepsané číslo zůstávají jen tady, server dostane až vystřelené číslo.
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Hints = require(Shared:WaitForChild("Hints"))
local Language = require(Shared:WaitForChild("Language"))
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local Placement = require(Shared:WaitForChild("Placement"))
local SettingsSync = require(Shared:WaitForChild("SettingsSync"))
local MusicPlan = require(Shared:WaitForChild("MusicPlan"))
local SeaTheme = require(Shared:WaitForChild("SeaTheme"))
local ShotTimeline = require(Shared:WaitForChild("ShotTimeline"))
local Targets = require(Shared:WaitForChild("Targets"))
local Tutorial = require(Shared:WaitForChild("Tutorial"))
local BoardModel = require(script.Parent.BoardModel)
local AlbumView = require(script.Parent.AlbumView)
local Board3D = require(script.Parent.Board3D)
local BoardFlat = require(script.Parent.BoardFlat)
local CameraController = require(script.Parent.CameraController)
local EndBanner = require(script.Parent.EndBanner)
local EnvironmentController = require(script.Parent.EnvironmentController)
local IdleSea = require(script.Parent.IdleSea)
local MatchMessages = require(script.Parent.MatchMessages)
local MatchPanel = require(script.Parent.MatchPanel)
local SettingsView = require(script.Parent.SettingsView)
local ShotFx = require(script.Parent.ShotFx)
local SoundFx = require(script.Parent.SoundFx)
local Music = require(script.Parent.Music)
local Texts = require(script.Parent.Texts)
local TutorialView = require(script.Parent.TutorialView)
local WorldTexts = require(script.Parent.WorldTexts)

-- Žádný chat. TextChatService je vypnutý v projektu, tohle je pojistka.
-- CoreGui nemusí být hned připravený, proto pár pokusů.
task.spawn(function()
	for _ = 1, 10 do
		if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, false) then
			return
		end
		task.wait(1)
	end
end)

-- Seznam hráčů Robloxu: u stolu skrytý (vpravo nahoře je Nastavení), po odchodu zase vidět.
-- CoreGui nemusí být hned připravený, proto pár pokusů. Novější volba přeruší starší pokusy.
local playerListToken = 0
local function showPlayerList(visible: boolean)
	playerListToken += 1
	local token = playerListToken
	task.spawn(function()
		for _ = 1, 10 do
			if token ~= playerListToken then
				return
			end
			if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, visible) then
				return
			end
			task.wait(1)
		end
	end)
end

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
	settingsChanged: (effectsChanged: boolean) -> (), -- volba z okna Nastavení
	limitLine: () -> string?, -- odpočet nebo upozornění na tah pro okno Nastavení
	relabel: () -> (), -- po změně jazyka: popisky, zpráva a nápis konce partie znovu
	-- Tutoriál: pohled ze serveru a místní stav pro Tutorial.input.
	tutorialInput: () -> (any, Tutorial.Local),
	-- Tutoriál: krok (nil = nic) a jeho věta. Věta jde do panelu, šipka k cíli, políčka svítí.
	showTutorial: (step: Tutorial.Step?, text: string?, dt: number) -> (),
}
local session: Session? = nil
-- Jazyk: ruční volba z nastavení, jinak podle Robloxu a zařízení. Hned při startu, ať se pohledy
-- postaví rovnou ve správném jazyce.
local function chosenLanguage(choice: string?): string
	return Language.resolve(choice, LocalizationService.RobloxLocaleId, LocalizationService.SystemLocaleId)
end
Texts.setLanguage(chosenLanguage(nil))
WorldTexts.start()
-- Poslední pohled ze serveru. Může přijít dřív, než se sezení spustí.
local latest: any = nil
-- Nastavení z okna Nastavení, ukládá se k postupu (SettingsSync, ProfileCore).
-- Telefon: false kompaktní pohled s plochou mřížkou (výchozí), true hraní na 3D stole.
local standardView = false
local fewerEffects = false -- méně efektů: bez letu, otřesu, záblesků, zrcadla a mlhy
-- Zvuk hraje vždy, hlasitost řídí nabídka Robloxu.
local sounds = SoundFx.new()
-- Hudba: skladba zátoky, nebo stolu, ztlumená během letu rakety (MusicPlan). Nastavení doplní níž.
local music = Music.new()
local musicState = { seated = false, effect = false, victory = false }
local updateMusic: () -> () = function() end
-- Den a noc a pohyb okolí. Mimo stůl je vždy den.
local environment = EnvironmentController.new()
-- Album a mince mimo stůl. Postup posílá server jen tomuto hráči.
-- Nákup a volbu barvy moře jen pošle, rozhodne server a pošle nový souhrn.
local progressRequest = remotes:WaitForChild("ProgressRequest") :: RemoteEvent
local album = AlbumView.new(function(action: string, id: string)
	progressRequest:FireServer(action, id)
end, function()
	-- Měření: otevření alba (četnost hlídá server).
	progressRequest:FireServer("album")
end)
-- Prázdné moře na stolech, u kterých hráč nesedí.
local idleSea = IdleSea.new()
-- Tutoriál (tutorial): běží podle souhrnu ze serveru. Splněné kroky počítá klient (Shared/Tutorial)
-- a hlásí je serveru po jednom, server je uloží. Kroky se jen přidávají.
local tutorial = {
	running = false,
	steps = 0, -- splněné kroky: uložené na serveru a k nim místní
	server = 0, -- kroky podle posledního souhrnu
	sent = 0, -- nahlášené kroky
	doneSent = false,
	lastReport = -math.huge,
}
local tutorialView = TutorialView.new(player:WaitForChild("PlayerGui"), function()
	-- Křížek: tutoriál končí jako zavřený.
	if tutorial.running then
		tutorial.running = false
		progressRequest:FireServer("tutorial", { kind = "close" })
	end
end)
local function adoptTutorial(summary: any)
	if type(summary) ~= "table" then
		return
	end
	local running = summary.tutorial == true
	local steps = if type(summary.tutorialSteps) == "number" then summary.tutorialSteps else 0
	if running and not tutorial.running then
		-- Nově spuštěný (nový hráč nebo Nastavení): začíná se od uložených kroků.
		tutorial.steps, tutorial.sent, tutorial.doneSent = steps, steps, false
	end
	tutorial.running = running
	tutorial.server = steps
	tutorial.steps = bit32.bor(tutorial.steps, steps)
	tutorial.sent = bit32.bor(tutorial.sent, steps)
end

-- Zvolená barva moře ze souhrnu postupu. U stolu se nemění (album je skryté).
local seaColor: string? = nil
local progressEvent = remotes:WaitForChild("Progress") :: RemoteEvent
-- Převzetí uloženého nastavení ze souhrnu, přiřazuje se níž u okna Nastavení.
local adoptSettings: (summary: any) -> () = function() end
progressEvent.OnClientEvent:Connect(function(summary: any)
	album:setSummary(summary)
	adoptSettings(summary)
	adoptTutorial(summary)
	if type(summary) == "table" and type(summary.color) == "string" then
		seaColor = summary.color
		idleSea:setColor(summary.color)
	end
end)
progressRequest:FireServer()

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

-- Okno Nastavení: změna platí hned, serveru jde konečný stav nejvýš jednou za SETTINGS_COOLDOWN.
local settingsSync = SettingsSync.new()
local settingsView: any
local sendScheduled = false
local function sendSettings()
	local due = SettingsSync.due(settingsSync, os.clock())
	if due then
		progressRequest:FireServer("settings", due)
	end
	local waitFor = SettingsSync.wait(settingsSync, os.clock())
	if waitFor and not sendScheduled then
		sendScheduled = true
		task.delay(waitFor + 0.02, function()
			sendScheduled = false
			sendSettings()
		end)
	end
end
updateMusic = function()
	music:apply(MusicPlan.target({
		seated = musicState.seated,
		effect = musicState.effect,
		music = settingsSync.current.music,
		victory = musicState.victory,
	}))
end
-- Vítězná písnička dohrála: zpět hudba stolu.
music.onWinEnded = function()
	if musicState.victory then
		musicState.victory = false
		updateMusic()
	end
end
-- Použije platné nastavení: okolí, okno a rozehraná partie.
local function useSettings(effectsChanged: boolean)
	fewerEffects = settingsSync.current.effects == "fewer"
	standardView = settingsSync.current.view == "table"
	environment:setFewerEffects(fewerEffects)
	tutorialView:setFewerEffects(fewerEffects)
	Texts.setLanguage(chosenLanguage(settingsSync.current.language))
	settingsView:setValues(fewerEffects, standardView, settingsSync.current.music ~= "off")
	updateMusic()
	local current = session
	if current then
		current.settingsChanged(effectsChanged)
	end
end
settingsView = SettingsView.new({
	onEffects = function(fewer: boolean)
		SettingsSync.change(settingsSync, "effects", if fewer then "fewer" else "all")
		useSettings(true)
		sendSettings()
	end,
	onView = function(standard: boolean)
		SettingsSync.change(settingsSync, "view", if standard then "table" else "grid")
		useSettings(false)
		sendSettings()
	end,
	onLanguage = function(code: string)
		SettingsSync.change(settingsSync, "language", code)
		useSettings(false)
		sendSettings()
	end,
	onMusic = function(on: boolean)
		SettingsSync.change(settingsSync, "music", if on then "on" else "off")
		useSettings(false)
		sendSettings()
	end,
	onTutorial = function()
		-- Ukázat, jak se hraje: od začátku, server ho znovu zapne.
		tutorial.running, tutorial.steps, tutorial.sent, tutorial.doneSent = false, 0, 0, false
		progressRequest:FireServer("tutorial", { kind = "restart" })
		settingsView:setOpen(false)
	end,
	onOpen = function(open: boolean)
		-- Album a Nastavení nejsou otevřené naráz.
		if open then
			album:setOpen(false)
		end
		local current = session
		settingsView:setLimit(if open and current then current.limitLine() else nil)
	end,
})
settingsView:setSlot(album.settingsSlot)
settingsView:setTouch(isPhone())
-- Změna jazyka: popisky všude znovu, rozehraná partie složí zprávy a nápis konce znovu.
Texts.onChanged(function()
	album:relabel()
	settingsView:relabel()
	tutorialView:relabel()
	WorldTexts.refresh()
	local current = session
	if current then
		current.relabel()
	end
end)
adoptSettings = function(summary: any)
	if type(summary) == "table" and SettingsSync.received(settingsSync, summary.settings, summary.loaded) then
		useSettings(true)
	end
end
-- Souhrn mohl přijít dřív, než bylo okno připravené.
adoptSettings(album.summary)
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	settingsView:setTouch(isPhone())
end)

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
	local rotateAnimate = false -- příští vykreslení otočí loď na tlačítku plynule
	-- Náhled lodě: políčko vlastního moře pod myší nebo prstem a stisk, který ji po puštění položí.
	local pointerRow: number?, pointerCol: number? = nil, nil
	local holding: InputObject? = nil -- dotyk nebo levé tlačítko myši stisknuté nad vlastním mořem
	local previewKey = ""
	-- Přetažení položené lodě: chycené políčko, směr lodě a loď. Tažení začne až na jiném políčku,
	-- do té doby je to klepnutí (zvednutí).
	local grab: { row: number, col: number, vertical: boolean, ship: { string } }? = nil
	local dragging = false
	-- Na vlastním tahu prohlíží vlastní moře (Moje moře). Jen dívání, server o něm neví.
	local viewingOwn = false
	local viewStart = 0 -- os.clock() klepnutí na Moje moře
	local viewToken = 0 -- číslo zapnutí: starý odklad návratu pozná, že už neplatí
	local message: string? = nil -- zpráva po události, zmizí při dalším míření
	-- Zpráva, která vysvětluje odmítnutý úkon: má přednost před větou tutoriálu (MatchMessages).
	local noticeMessage: string? = nil
	-- Tutoriál: věta, svítící políčka a kdy dopadl první vlastní výstřel partie.
	local tutorialText: string? = nil
	local tutorialGlow: { string } = {}
	local firstLanded: number? = nil
	local afterFirst = false
	-- Jak zprávu složit znovu po změně jazyka (zpráva se pamatuje jako událost, ne jako text).
	local remake: (() -> string?)? = nil
	local deadline: number? = nil -- os.clock() konce rozmístění
	local limitText: string? = nil -- řádek limitu pro okno Nastavení (z posledního render)
	-- Efekt výstřelu: do jeho konce je vidět stav před výstřelem a políčka se mění při dopadu.
	local fx = ShotFx.new()
	local banner = EndBanner.new()
	local sawBattle = false -- souboj proběhl v tomto sezení: konec partie se ukáže s animací
	local lightDecided = false -- den nebo noc už podle pohledu ze serveru nastavené
	environment:setSeated(true)
	type Effect = { by: string, number: number, started: number, text: string?, make: (() -> string?)? }
	local effect: Effect? = nil
	local effectGeneration = 0
	-- Po konci efektu kamera chvíli zůstane na moři, kam se střílelo (os.clock() konce).
	local hold: { own: boolean, untilTime: number }? = nil

	local function phase(): string?
		return if payload then payload.phase else nil
	end
	-- Chybné výsledky v této partii (jen pro měření, hra je nijak nepočítá).
	local mistakes = 0

	-- Smí hráč pokládat lodě: při rozmísťování před Hotovo, nebo před startem (lode-hned-po-usednuti).
	local function canPlace(): boolean
		local p = phase()
		return (p == "placing" and payload.ready ~= true) or (p == "idle" and payload.placing == true)
	end

	local function myTurn(): boolean
		return MatchMessages.myTurn(payload)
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

	-- Prohlížení vlastního moře jde jen na vlastním tahu, když nic neletí (MatchMessages.canViewOwn).
	local function canViewOwn(): boolean
		return MatchMessages.canViewOwn(payload, { effectBy = if effect then effect.by else nil } :: any)
	end

	-- Prohlíží pořád? Jen na vlastním tahu a nejvýš Config.OWN_SEA_SECONDS.
	local function stillViewing(): boolean
		return MatchMessages.viewingOwn(payload, {
			effectBy = if effect then effect.by else nil,
			viewingOwn = viewingOwn,
			viewSeconds = os.clock() - viewStart,
		} :: any)
	end

	-- Průhledná loď tam, kam by ji položilo puštění (Placement.preview, stejný výpočet jako server).
	local function updatePreview()
		if not flat then
			return
		end
		local preview = nil
		if pointerRow and pointerCol and canPlace() and not settingsView:isOpen() then
			if grab then
				if dragging then
					preview = Placement.movePreview(
						payload.ships or {},
						{ row = grab.row, col = grab.col },
						{ row = pointerRow, col = pointerCol },
						grab.vertical
					)
				end
			else
				preview = Placement.preview(payload.ships or {}, pointerRow, pointerCol, vertical)
			end
		end
		local key = if preview then `{table.concat(preview.cells, ";")}|{preview.ok}` else ""
		if key == previewKey then
			return
		end
		previewKey = key
		local cells = if preview then preview.cells else nil
		local ok = if preview then preview.ok else true
		flat:setPreview(cells, ok)
		board3d:setPreview(cells, ok)
	end

	local function render()
		if not alive then
			return
		end
		-- Konec tahu, let střel nebo konec partie prohlížení vypne: další tah začne mořem soupeře.
		viewingOwn = stillViewing()
		local p = phase()
		local ships = if payload and payload.ships then payload.ships else {}
		-- Tažení skončí s rozmísťováním, po Hotovo, s otevřeným Nastavením a když loď už neleží, kde ji chytil.
		if grab then
			local still = false
			for _, ship in ships do
				if table.concat(ship, ";") == table.concat(grab.ship, ";") then
					still = true
				end
			end
			if not still or not canPlace() or settingsView:isOpen() then
				grab, dragging = nil, false
			end
		end
		local faded = if grab and dragging then grab.ship else nil
		local allShots = if payload and payload.shots then payload.shots else {}
		local allFoeShots = if payload and payload.foeShots then payload.foeShots else {}
		-- Během efektu stav před výstřelem, políčka se mění při dopadu.
		local myShots = shownShots(allShots, "you")
		local foeShots = shownShots(allFoeShots, "foe")
		local blocked = if canPlace() then Placement.blocked(ships) else {}
		local foeMarks = BoardModel.marks(foeShots, SIZE)
		BoardModel.setShots(aim, myShots)
		BoardModel.setTutorial(aim, tutorialGlow)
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
			elseif viewingOwn then "own"
			elseif p == "placing" or canPlace()
			then "own"
			elseif p == nil or p == "idle" or myTurn() then "enemy"
			else "hidden"
		flat:setMode(mode)
		-- Během rozmísťování a souboje se Odejít nejdřív zeptá.
		flat:setLeaveConfirm(p == "placing" or p == "battle")
		-- Odejít vlevo nahoře jen při rozmísťování a souboji, jinak je v řádku s hlavní akcí.
		-- Bez partie (ještě nepřišel stav) zůstane v rohu, ať jde odejít vždy.
		flat:setLeaveCorner(shownPhase ~= "idle" and shownPhase ~= "finished")

		-- Výsledek v příkladu: jen známý výsledek, jinak „?“. Napsané číslo je na tlačítku výstřelu (U1).
		local result = BoardModel.equationResult(aim)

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

		-- Podoba moře podle stolu a zvolené barvy a vraky soupeřových lodí ze shot.sunk.
		local theme = SeaTheme.forLevel(payload and payload.tableLevel, seaColor)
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
		board3d:renderOwn({ ships = ships, blocked = blocked, foeMarks = foeMarks, faded = faded })
		board3d:renderFoeShips(if shownPhase == "finished" then payload.foeShips else nil)
		flat:render(aim, result)
		flat:renderOwn(BoardModel.cellSet(ships), blocked, foeMarks, if faded then BoardModel.cellSet({ faded }) else nil)

		-- Lehký stůl: číslo zamířeného políčka pro tlačítko výstřelu.
		local aimed = if aim.row and aim.col then aim.row * aim.col else nil
		-- Texty a tlačítka počítá MatchMessages (stejný kód používá simulace partie v testech).
		local ctx = {
			tapToFire = aim.tapToFire,
			touch = UserInputService.TouchEnabled,
			effectBy = if effect then effect.by else nil,
			effectNumber = if effect then effect.number else nil,
			message = message,
			hints = hintLines(),
			aimed = aimed,
			fired = aim.fired,
			viewingOwn = viewingOwn,
			viewSeconds = os.clock() - viewStart,
			tutorial = tutorialText,
			notice = message ~= nil and message == noticeMessage,
		}
		local view = MatchMessages.panel(payload, ctx)
		-- Okno Nastavení ukazuje odpočet rozmísťování a upozornění na tah samo.
		limitText = MatchMessages.limitLine(payload, ctx, secondsLeft())
		if settingsView:isOpen() then
			settingsView:setLimit(limitText)
		end
		local mine, foe = nil, nil
		if p == "battle" or p == "finished" then
			-- Výpis ukáže výstřel až po dopadu, do té doby ten předchozí.
			local a, b = lastOf(landedShots(allShots, "you")), lastOf(landedShots(allFoeShots, "foe"))
			mine = if a then MatchPanel.shotLine(a.number, SIZE, a.hit) else nil
			foe = if b then MatchPanel.shotLine(b.number, SIZE, b.hit) else nil
		end
		-- Telefon na výšku: místo na dva příklady (nebo na lehkém stole na delší zprávu s výpisem
		-- výstřelů) jen při souboji. Při rozmísťování, v klidu a na konci je zpráva krátká.
		flat:setEquationReserve(if shownPhase == "battle" then 2 else 0)
		panel:render({
			phase = shownPhase,
			canStart = view.canStart,
			startText = view.startText,
			startEnabled = view.startEnabled,
			againText = view.againText,
			againEnabled = view.againEnabled,
			info = view.info,
			vertical = if faded and grab then grab.vertical else vertical,
			shipLength = if faded then #faded else view.shipLength,
			shipsPlaced = if payload and type(payload.ships) == "table" then #payload.ships else 0,
			rotateAnimate = rotateAnimate,
			allPlaced = view.allPlaced,
			placingDone = view.placingDone,
			draft = phase() == "idle" and payload ~= nil and payload.placing == true,
			secondsLeft = secondsLeft(),
			yourTurn = view.yourTurn,
			typed = typed,
			tapToFire = aim.tapToFire,
			fireTitle = view.fireTitle,
			fireNote = view.fireNote,
			canFire = view.canFire,
			canViewOwn = view.canViewOwn,
			viewingOwn = view.viewingOwn,
			-- Na telefonu na šířku při míření není na výpis místo.
			showShots = not (phone and aim.row ~= nil and landscape()),
			mine = mine,
			foe = foe,
		})
		rotateAnimate = false

		-- Kamera až po rozvržení panelu: vlastní moře při rozmísťování a když střílí soupeř,
		-- jinak moře soupeře, vždy ve volné části obrazovky.
		-- Během efektu kamera ukazuje moře, kam se střílí.
		-- Velký nápis s výsledkem, až je konec partie vidět (po dopadu posledního výstřelu).
		if p == "finished" and effect == nil then
			if not banner.visible then
				local title, detail, rewards, finds = MatchMessages.banner(payload)
				banner:show(payload.won == true, title, detail, rewards, sawBattle and not fewerEffects, finds)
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
		local ownView = if viewingOwn
			then true
			elseif e
			then e.by == "foe"
			elseif h and os.clock() < h.untilTime then h.own
			-- Po prohře zůstane vlastní moře s poslední potopenou lodí, po výhře moře soupeře.
			else p == "placing" or canPlace() or (p == "battle" and not myTurn()) or (p == "finished" and payload.won == false)
		CameraController.sit(model, side, if ownView then "own" else "enemy", free)
		updatePreview()
	end

	-- Zpráva k události ze serveru. maker: totéž jako funkce, aby šla složit znovu v jiném jazyce.
	local function maker(event: any): () -> string?
		local snapshot = payload
		return function(): string?
			return MatchMessages.describe(snapshot, event, aim.tapToFire, UserInputService.TouchEnabled)
		end
	end

	-- Konec efektu: střely zmizí, ukáže se zpráva s výsledkem. Volá se i při přeskočení.
	local function finishEffect()
		local e = effect
		if not e then
			return
		end
		effect = nil
		musicState.effect = false
		updateMusic()
		fx:cancel()
		board3d:setAnimate(false)
		if e.text then
			message = e.text
			remake = e.make
		end
	end

	-- Efekt výstřelu: střely, dopady a postupné odkrývání políček podle ShotTimeline.
	-- Znělka na konci partie, až je výsledek vidět.
	local function endingSound()
		if payload and payload.phase == "finished" then
			sounds:play(if payload.won then "win" else "lose")
			if payload.won then
				-- Vítězná písnička jednou, hudba stolu mezitím mlčí (hudba).
				musicState.victory = true
				updateMusic()
			end
		end
	end

	local function startEffect(by: string, shot: any, text: string?, make: (() -> string?)?)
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
			remake = make
			hold = { own = by == "foe", untilTime = os.clock() + Config.CAMERA_HOLD }
			endingSound()
			later(Config.CAMERA_HOLD + 0.01, render)
			return
		end
		hold = nil
		-- Výsledek hráčova výstřelu zůstane i během letu střely soupeře, vlastní výstřel ho nahradí.
		if by == "you" then
			message = nil
		end
		effect = { by = by, number = shot.number, started = os.clock(), text = text, make = make }
		musicState.effect = true
		updateMusic()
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
		-- Měření (mereni-hry): počet chybných výsledků za partii, po konci jedno hlášení serveru.
		if (p == "placing" or p == "battle") and before ~= "placing" and before ~= "battle" then
			mistakes = 0
		elseif p == "finished" and before == "battle" then
			if mistakes > 0 then
				actionEvent:FireServer("mistakes", { number = mistakes })
			end
			mistakes = 0
		end
		if before == "finished" and p ~= "finished" and musicState.victory then
			-- Hrát znovu: vítězná písnička končí.
			musicState.victory = false
			updateMusic()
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
		deadline = if payload and type(payload.secondsLeft) == "number" then os.clock() + payload.secondsLeft else nil
		local event = payload and payload.event
		if type(event) == "table" then
			-- Nový výstřel přeskočí běžící efekt, než se složí zpráva.
			if event.kind == "shot" then
				finishEffect()
			end
			local make = maker(event)
			local text = make()
			local list = if event.by == "you" then payload.shots else payload.foeShots
			local shot = if event.kind == "shot" then lastOf(list) else nil
			if shot then
				-- Zpráva s výsledkem až po dopadu.
				startEffect(event.by, shot, text, make)
			elseif text then
				message = text
				remake = make
				if event.kind == "error" then
					noticeMessage = text
				end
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
		if p == "idle" and payload.placing then
			-- Před startem se na moře soupeře nemíří, jen se řekne proč.
			message = Texts.FOE_SEA_LATER
			noticeMessage = message
			remake = function(): string?
				return Texts.FOE_SEA_LATER
			end
			sounds:play("tap")
			render()
			return
		end
		if p == "placing" or p == "finished" or viewingOwn then
			return
		end
		if BoardModel.tap(aim, row, col) then
			sounds:play("tap")
			message = nil
			typed = ""
			render()
		end
	end

	-- Během tažení otočí přetahovanou loď (klávesa R nebo Otočit). Směr příští lodě se nemění.
	local function rotateDrag(): boolean
		if not (grab and dragging) then
			return false
		end
		grab.vertical = not grab.vertical
		rotateAnimate = not fewerEffects
		previewKey = "" -- náhled se překreslí, i když by vyšla stejná políčka
		updatePreview()
		render()
		return true
	end

	local function placeAt(row: number, col: number)
		if canPlace() then
			sounds:play("tap")
			send("place", { row = row, col = col, vertical = vertical })
		end
	end

	-- Lehký stůl je bez klávesnice: číslice a mazání se ignorují.
	local function digit(d: string)
		if not canAct() or aim.tapToFire or viewingOwn then
			return
		end
		-- Nejvýš tři číslice a bez nul na začátku.
		local text = string.gsub(typed .. d, "^0+", "")
		typed = string.sub(text, 1, 3)
		render()
	end

	local function delete()
		if canAct() and not aim.tapToFire and typed ~= "" and not viewingOwn then
			typed = string.sub(typed, 1, -2)
			render()
		end
	end

	local function fire()
		if not canAct() or viewingOwn then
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
			mistakes += 1
			message = Texts.WRONG_ANSWER
			noticeMessage = message
			remake = function(): string?
				return Texts.WRONG_ANSWER
			end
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
				-- Vlastní moře: rozmísťování řeší stisk a puštění (InputBegan/InputEnded), jinak by se
				-- klepnutí poslalo dvakrát a přetažení by po puštění na lodi loď zvedlo.
				-- Při prohlížení v souboji klepnutí nic nedělá.
				return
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
	})
	settingsView:setSlot(flat.settingsSlot)
	showPlayerList(false)
	panel = MatchPanel.new(flat, {
		onStart = function()
			if phase() == "idle" and payload.canStart and not payload.waitingAgain then
				send("start")
			end
		end,
		onDirection = function()
			if rotateDrag() then
				return
			end
			if not canPlace() or Placement.nextLength(payload.ships or {}) == nil then
				return
			end
			vertical = not vertical
			rotateAnimate = not fewerEffects
			render()
		end,
		onRandom = function()
			if canPlace() then
				send("random")
			end
		end,
		onClear = function()
			if canPlace() and #(payload.ships or {}) > 0 then
				send("clear")
			end
		end,
		onUndo = function()
			if canPlace() and #(payload.ships or {}) > 0 then
				send("undo")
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
		onLeave = leaveSeat,
		onOwnSea = function()
			local now = stillViewing()
			if now or canViewOwn() then
				viewingOwn = not now
				viewStart = os.clock()
				viewToken += 1
				sounds:play("tap")
				render()
				if viewingOwn then
					-- Po OWN_SEA_SECONDS se hra sama vrátí na střelbu.
					local token = viewToken
					task.delay(Config.OWN_SEA_SECONDS + 0.05, function()
						if alive and token == viewToken then
							render()
						end
					end)
				end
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
			-- Otevřené Nastavení nepropustí klepnutí ani klávesy, míření a číslo zůstanou.
			if processed or settingsView:isOpen() then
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
				elseif input.KeyCode == Enum.KeyCode.R then
					rotateDrag()
				end
				return
			end
			if (phone and not standardView) or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
				return
			end
			local row, col, desk = board3d:pick(Vector2.new(input.Position.X, input.Position.Y))
			if row and col and desk == "enemy" then
				aimAt(row, col)
			end
		end)
	)
	-- Rozmísťování na vlastním moři: stisk ukáže náhled, posun ho přesune, puštění loď položí.
	-- Plochá mřížka má políčka jako tlačítka, jejich vstup je vždy „processed“, proto se tu nekontroluje.
	local function ownCellAt(position: Vector3): (number?, number?)
		local point = Vector2.new(position.X, position.Y)
		if phone and not standardView then
			return flat:pickOwn(point)
		end
		local row, col, desk = board3d:pick(point)
		if desk == "own" then
			return row, col
		end
		return nil, nil
	end
	local function pointerAt(position: Vector3)
		pointerRow, pointerCol = ownCellAt(position)
		-- Chycená loď se začne táhnout, až stisk přejede na jiné políčko.
		if grab and holding and not dragging and pointerRow and (pointerRow ~= grab.row or pointerCol ~= grab.col) then
			dragging = true
			render()
		end
		updatePreview()
	end
	table.insert(
		connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
				return
			end
			if settingsView:isOpen() or not canPlace() then
				return
			end
			-- Na 3D stole patří zpracovaný vstup tlačítkům přes stůl, ne moři.
			if processed and not (phone and not standardView) then
				return
			end
			local row, col = ownCellAt(input.Position)
			if row and col then
				holding = input
				grab, dragging = nil, false
				local cell = `{row},{col}`
				for _, ship in payload.ships or {} do
					if table.find(ship, cell) then
						grab = { row = row, col = col, vertical = Placement.isVertical(ship), ship = ship }
					end
				end
				pointerAt(input.Position)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputChanged:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseMovement then
				pointerAt(input.Position)
			elseif kind == Enum.UserInputType.Touch and input == holding then
				pointerAt(input.Position)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input: InputObject)
			local held = holding
			if not held or input ~= held and not (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1) then
				return
			end
			holding = nil
			local g, wasDragging = grab, dragging
			grab, dragging = nil, false
			local row, col = ownCellAt(input.Position)
			if input.UserInputType == Enum.UserInputType.Touch then
				-- Dotyk nemá najetí: po puštění náhled zmizí.
				pointerRow, pointerCol = nil, nil
			end
			updatePreview()
			if g and wasDragging then
				-- Puštění přetahované lodě: na povoleném místě ji přesune, jinde se nic nezmění.
				if row and col and not settingsView:isOpen() and canPlace() then
					local from, to = { row = g.row, col = g.col }, { row = row, col = col }
					local preview = Placement.movePreview(payload.ships or {}, from, to, g.vertical)
					if preview and preview.ok then
						sounds:play("tap")
						send("move", { from = from, to = to, vertical = g.vertical })
					end
				end
				render()
				return
			end
			-- Puštění mimo vlastní moře nic nepoloží.
			if row and col and not settingsView:isOpen() then
				placeAt(row, col)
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
	-- Panel se po otočení přerovná později než okno kamery: pak zarámovat znovu.
	flat.onFreeChanged = function()
		if alive then
			render()
		end
	end
	-- Odpočet rozmístění.
	task.spawn(function()
		local shown: number? = nil
		while alive do
			local s = secondsLeft()
			if s and s ~= shown and phase() == "placing" then
				shown = s
				panel:setSeconds(s)
				if settingsView:isOpen() then
					settingsView:setLimit(Texts.secondsLeft(s))
				end
			end
			task.wait(0.2)
		end
	end)

	session = {
		tableId = tableId,
		side = side,
		apply = apply,
		settingsChanged = function(effectsChanged: boolean)
			-- Méně efektů: běžící efekt se dokončí hned, mlha zmizí nebo se vrátí.
			if effectsChanged then
				if fewerEffects then
					finishEffect()
				end
				syncFog(nil)
			end
			render()
		end,
		limitLine = function(): string?
			return limitText
		end,
		tutorialInput = function(): (any, Tutorial.Local)
			local landed = #landedShots(if payload and payload.shots then payload.shots else {}, "you")
			if landed == 0 then
				firstLanded, afterFirst = nil, false
			elseif not firstLanded then
				firstLanded = os.clock()
			elseif aim.row ~= nil or typed ~= "" or (effect ~= nil and effect.by == "you") then
				-- Po dopadu prvního výstřelu hráč míří nebo střílí dál.
				afterFirst = true
			end
			return payload, {
				seated = true,
				aimed = aim.row ~= nil,
				typed = typed ~= "",
				landed = landed,
				firstAgo = if firstLanded then os.clock() - firstLanded else nil,
				afterFirst = afterFirst,
			}
		end,
		showTutorial = function(step: Tutorial.Step?, text: string?, dt: number)
			local glow = if step then step.glow else {}
			if text ~= tutorialText or table.concat(glow, ";") ~= table.concat(tutorialGlow, ";") then
				tutorialText, tutorialGlow = text, glow
				render()
			end
			-- Šipka jen k viditelnému cíli, při letu střely žádná.
			local target = if step and effect == nil then step.target else nil
			local aimAt: TutorialView.Aim? = nil
			if target == "random" then
				aimAt = { gui = panel.random }
			elseif target == "start" then
				aimAt = { gui = panel.start }
			elseif target == "ready" then
				aimAt = { gui = panel.ready }
			elseif target == "keypad" then
				aimAt = { gui = panel.keypad }
			elseif target == "fire" then
				aimAt = { gui = if aim.tapToFire then panel.tapFire else panel.fire }
			elseif target == "foeSea" then
				if flat.mode == "enemy" and flat.board.Visible then
					aimAt = { gui = flat.grid }
				else
					-- 3D stůl: horní okraj moře soupeře přes kameru.
					local camera = Workspace.CurrentCamera
					local point, onScreen = camera:WorldToViewportPoint(board3d:cellPosition("enemy", 0.5, 5.5))
					if onScreen then
						aimAt = { point = Vector2.new(point.X, point.Y) }
					end
				end
			end
			tutorialView:pointAt(aimAt, dt)
			tutorialView:closeAt(if text and effect == nil and not (message ~= nil and message == noticeMessage) then panel.message else nil)
		end,
		relabel = function()
			if message and remake then
				local wasNotice = message == noticeMessage
				message = remake()
				noticeMessage = if wasNotice then message else noticeMessage
			end
			local e = effect
			if e and e.make then
				e.text = e.make()
			end
			flat:relabel()
			panel:relabel()
			if banner.visible and payload then
				local title, detail, rewards = MatchMessages.banner(payload)
				banner:setTexts(title, detail, rewards)
			end
			render()
		end,
		cleanup = function()
			alive = false
			settingsView:setSlot(album.settingsSlot)
			showPlayerList(true)
			settingsView:setLimit(nil)
			for _, connection in connections do
				connection:Disconnect()
			end
			-- Šipka a křížek tutoriálu mohou být v ScreenGui panelu: před zničením zpět.
			tutorialView:detach()
			panel:destroy()
			board3d:destroy()
			flat:destroy()
			effectGeneration += 1
			effect = nil
			musicState.effect = false
			musicState.victory = false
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
	local tableId = player:GetAttribute("TableId")
	idleSea:setSeated(if typeof(tableId) == "string" then tableId else nil)
	musicState.seated = session ~= nil
	updateMusic()
	-- Album jen mimo stůl; usednutí ho zavře.
	album:setVisible(session == nil and typeof(player:GetAttribute("TableId")) ~= "string")
	busy = false
end

-- Tutoriál: každý snímek krok a ukazatel, hlášení serveru nejvýš jednou za TUTORIAL.reportCooldown.
local function tutorialLine(step: Tutorial.Step): string
	if step.text == "tutSpots" then
		return Texts.tutSpots(step.count or 0)
	end
	return (Texts :: any)[step.text]
end
RunService.RenderStepped:Connect(function(dt: number)
	local current = session
	if not tutorial.running then
		tutorialView:hide()
		if current then
			current.showTutorial(nil, nil, dt)
		end
		return
	end
	local view, l = nil, { seated = false, aimed = false, typed = false, landed = 0, afterFirst = false }
	if current then
		view, l = current.tutorialInput()
	end
	local input = Tutorial.input(view, l :: Tutorial.Local)
	tutorial.steps = Tutorial.completed(input, tutorial.steps)
	local gap = Config.TUTORIAL.reportCooldown + 0.05
	if os.clock() - tutorial.lastReport >= gap then
		for i, step in Tutorial.ORDER do
			if Tutorial.has(tutorial.steps, step) and not Tutorial.has(tutorial.sent, step) then
				tutorial.sent = bit32.bor(tutorial.sent, Tutorial.bit(step))
				tutorial.lastReport = os.clock()
				progressRequest:FireServer("tutorial", { kind = "step", step = i })
				break
			end
		end
		-- Poslední krok server uložil: tutoriál je dokončený.
		if os.clock() - tutorial.lastReport >= gap and not tutorial.doneSent and Tutorial.finished(tutorial.server) then
			tutorial.doneSent = true
			tutorial.lastReport = os.clock()
			progressRequest:FireServer("tutorial", { kind = "done" })
		end
	end
	local step = Tutorial.current(input, tutorial.steps)
	local text = if step then tutorialLine(step) else nil
	if current then
		tutorialView:showOutside(nil, nil, dt)
		current.showTutorial(step, text, dt)
	else
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		tutorialView:pointAt(nil, dt)
		tutorialView:closeAt(nil)
		tutorialView:showOutside(text, if root then root.Position else nil, dt)
	end
end)

player:GetAttributeChangedSignal("TableId"):Connect(update)
player:GetAttributeChangedSignal("Side"):Connect(update)
task.spawn(update)
