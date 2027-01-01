--!strict
-- Žebříček: tabule v zátoce (výhry a mince získané celkem ze všech serverů, OrderedDataStore)
-- a seznam hráčů na serveru (leaderstats). Řádky vybere Shared/Leaderboard. Server píše jen jména
-- a čísla (atributy Rows a BoardState), nadpisy a řádky v jazyce hráče skládá klient (WorldTexts).
-- Když úložiště nejde, tabule ukáže poslední známé pořadí a hra běží dál.

local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserService = game:GetService("UserService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Leaderboard = require(Shared:WaitForChild("Leaderboard"))
local LobbyLayout = require(Shared:WaitForChild("LobbyLayout"))
local SignStyle = require(Shared:WaitForChild("SignStyle"))
local SignBoard = require(script.Parent.SignBoard)

local LeaderboardService = {}

local BOARD_NAME = "Zebricek"
local TEXT = Color3.fromHex("ffffff")
local GOLD = Color3.fromHex("ffd23f")

local started = false
local warned = false
local winsStore: OrderedDataStore? = nil
local coinsStore: OrderedDataStore? = nil
-- Co už je v žebříčku zapsané, ať se nezapisuje znovu totéž.
local written: { [number]: { wins: number, coins: number } } = {}
local names: { [number]: string } = {}
local columns: { wins: { Leaderboard.Row }?, coins: { Leaderboard.Row }? } = { wins = nil, coins = nil }
local labels: { wins: TextLabel?, coins: TextLabel?, status: TextLabel? } = { wins = nil, coins = nil, status = nil }
local boardGui: SurfaceGui? = nil

-- Jedno upozornění pro vývojáře, hráči nic nevidí.
local function warnOnce(err: any)
	if not warned then
		warned = true
		warn(`[LeaderboardService] Žebříček se teď nedá načíst nebo zapsat, zkusí se to znovu: {err}`)
	end
end

-- ---------- Seznam hráčů na serveru ----------

local function statValue(player: Player, name: string): IntValue
	local folder = player:FindFirstChild("leaderstats")
	if not folder then
		local f = Instance.new("Folder")
		f.Name = "leaderstats"
		f.Parent = player
		folder = f
	end
	local value = (folder :: Instance):FindFirstChild(name)
	if value and value:IsA("IntValue") then
		return value
	end
	local v = Instance.new("IntValue")
	v.Name = name
	v.Parent = folder
	return v
end

-- Výhry a mince získané celkem v seznamu hráčů vpravo nahoře.
function LeaderboardService.stats(player: Player, wins: number, earned: number)
	if player.Parent ~= Players then
		return
	end
	-- Pořadí sloupců podle vzniku: nejdřív výhry.
	statValue(player, Leaderboard.WINS).Value = wins
	statValue(player, Leaderboard.COINS).Value = earned
end

-- ---------- Zápis ----------

-- Po uložení postupu: zapíše výhry a mince získané celkem, jen když se změnily.
function LeaderboardService.saved(userId: number, wins: number, coins: number)
	local key = Leaderboard.keyOf(userId)
	local ws, cs = winsStore, coinsStore
	if not key or not ws or not cs then
		return
	end
	local last = written[userId]
	if last and last.wins == wins and last.coins == coins then
		return
	end
	task.spawn(function()
		local ok, err = pcall(function()
			if not last or last.wins ~= wins then
				ws:SetAsync(key, wins)
			end
			if not last or last.coins ~= coins then
				cs:SetAsync(key, coins)
			end
		end)
		if ok then
			written[userId] = { wins = wins, coins = coins }
		else
			warnOnce(err)
		end
	end)
end

-- ---------- Tabule ----------

local function label(parent: Instance, name: string, position: UDim2, size: UDim2, text: string, color: Color3): TextLabel
	local l = parent:FindFirstChild(name)
	if l and l:IsA("TextLabel") then
		return l
	end
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Position = position
	t.Size = size
	t.FontFace = Font.new(Config.FONT_TITLE.family, (Enum.FontWeight :: any)[Config.FONT_TITLE.weight])
	t.Text = text
	t.TextColor3 = color
	t.TextScaled = true
	t.TextWrapped = true
	t.Parent = parent
	return t
end

-- Obsah tabule v SurfaceGui: nadpis, dva sloupce s nadpisy a řádky.
local function fillGui(gui: SurfaceGui)
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0
	gui.AutoLocalize = false
	gui:SetAttribute("BoardState", "loading")
	CollectionService:AddTag(gui, Config.TAG_BOARD)
	boardGui = gui
	label(gui, "Nadpis", UDim2.fromScale(0.05, 0.03), UDim2.fromScale(0.9, 0.14), "", GOLD)
	label(gui, "VyhryNadpis", UDim2.fromScale(0.04, 0.19), UDim2.fromScale(0.44, 0.09), "", GOLD)
	label(gui, "MinceNadpis", UDim2.fromScale(0.52, 0.19), UDim2.fromScale(0.44, 0.09), "", GOLD)
	-- Dokud se žebříček nenačte, jedna věta přes celou tabuli místo sloupců.
	local status = label(gui, "Stav", UDim2.fromScale(0.05, 0.45), UDim2.fromScale(0.9, 0.12), "", TEXT)
	labels.status = status
	-- Sloupec: vlevo pořadí a jméno (dlouhé se zkrátí), vpravo čísla zarovnaná doprava (name .. "Cisla").
	local function column(name: string, x: number): TextLabel
		local function lines(n: string, w: number, align: Enum.TextXAlignment): TextLabel
			local l = label(gui, n, UDim2.fromScale(x, 0.3), UDim2.fromScale(w, 0.5), "", TEXT)
			l.TextScaled = false
			l.TextSize = 20 -- 10 řádků se vejde nad řádek Vlastni
			l.TextXAlignment = align
			l.TextYAlignment = Enum.TextYAlignment.Top
			l.TextTruncate = Enum.TextTruncate.AtEnd
			return l
		end
		lines(name .. "Cisla", 0.42, Enum.TextXAlignment.Right)
		return lines(name, 0.3, Enum.TextXAlignment.Left)
	end
	labels.wins = column("Vyhry", 0.04)
	labels.coins = column("Mince", 0.52)
end

-- Postaví tabuli ve stylu tabulí zátoky (SignBoard) s pohárem v medailonu na písku u stolu nebo
-- uprostřed zátoky, čelem k místu Start (LobbyLayout). Ručně postavenou jen použije.
local function buildBoard()
	local existing = Workspace:FindFirstChild(BOARD_NAME)
	if existing then
		local gui = existing:FindFirstChildWhichIsA("SurfaceGui", true)
		if gui then
			fillGui(gui)
		else
			warn("[LeaderboardService] Ve Workspace.Zebricek chybí SurfaceGui, tabule zůstane prázdná.")
		end
		return
	end
	-- Střed: ruční stůl GameTable, jinak prostřední ostrůvek zátoky.
	local anchor = Workspace:FindFirstChild("GameTable") or Workspace:FindFirstChild("Zatoka")
	if not anchor or not anchor:IsA("Model") then
		return
	end
	local center = anchor:GetPivot().Position
	local spot = LobbyLayout.build().board
	-- Písek je o 0,5 níž než podlaha stolu.
	local frame = CFrame.new(center.X + spot.x, center.Y - 0.5, center.Z + spot.z) * CFrame.Angles(0, spot.yaw, 0)
	local built = SignBoard.build("board", BOARD_NAME, frame, Workspace, "yellow")
	if built.medal then
		SignBoard.cup(built.medal)
	end
	local gui = built.guis[1]
	fillGui(gui)
	-- Zelený řádek s výsledkem hráče, který se dívá: text píše každý klient sám ze svých leaderstats.
	-- Pruh nad spodním rámem; vnitřní odsazení drží text uprostřed (TextScaled počítá i s místem pod řádkem).
	local mine = SignBoard.label(gui, "Vlastni", UDim2.fromScale(0.04, 0.81), UDim2.fromScale(0.92, 0.14), nil)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.2, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.Parent = mine
	mine.BackgroundTransparency = 0
	mine.BackgroundColor3 = Color3.fromHex(SignStyle.COLORS.mine)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = mine
end

local function render()
	local loaded = columns.wins ~= nil and columns.coins ~= nil
	local w, c, st = labels.wins, labels.coins, labels.status
	if w then
		w:SetAttribute("Rows", if loaded then HttpService:JSONEncode(columns.wins) else nil)
	end
	if c then
		c:SetAttribute("Rows", if loaded then HttpService:JSONEncode(columns.coins) else nil)
	end
	if st then
		st.Visible = not loaded
	end
	if boardGui then
		boardGui:SetAttribute("BoardState", if loaded then "ok" else "loading")
	end
end

-- ---------- Čtení ----------

local function readTop(store: OrderedDataStore): { Leaderboard.Entry }
	local pages = store:GetSortedAsync(false, Config.LEADERBOARD_SIZE)
	local out = {}
	for _, item in pages:GetCurrentPage() do
		table.insert(out, { key = item.key, value = item.value })
	end
	return out
end

-- Zobrazovaná jména pro čísla účtů, která ještě nezná.
local function loadNames(entries: { Leaderboard.Entry })
	local missing = {}
	for _, e in entries do
		local id = Leaderboard.idOf(e.key)
		if id and not names[id] and not table.find(missing, id) then
			table.insert(missing, id)
		end
	end
	if #missing == 0 then
		return
	end
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(missing)
	end)
	if ok and type(infos) == "table" then
		for _, info in infos do
			if type(info.Id) == "number" and type(info.DisplayName) == "string" then
				names[info.Id] = info.DisplayName
			end
		end
	end
end

local function refresh()
	local ws, cs = winsStore, coinsStore
	if not ws or not cs then
		return
	end
	local ok, err = pcall(function()
		local wins = readTop(ws)
		local coins = readTop(cs)
		loadNames(wins)
		loadNames(coins)
		columns.wins = Leaderboard.rows(wins, names)
		columns.coins = Leaderboard.rows(coins, names)
	end)
	if not ok then
		warnOnce(err)
	end
	render()
end

function LeaderboardService.start()
	if started then
		return
	end
	started = true
	buildBoard()
	render()
	local ok, err = pcall(function()
		winsStore = DataStoreService:GetOrderedDataStore(Config.LEADERBOARD_WINS)
		coinsStore = DataStoreService:GetOrderedDataStore(Config.LEADERBOARD_COINS)
	end)
	if not ok then
		warnOnce(err)
		return
	end
	task.spawn(function()
		while true do
			refresh()
			task.wait(Config.LEADERBOARD_REFRESH)
		end
	end)
end

return LeaderboardService
