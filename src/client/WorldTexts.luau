--!strict
-- Texty ve světě v jazyce hráče: cedulky u stolů (atribut SignCode), tabule obtížností (atribut
-- Level modelu), tabule se žebříčkem (atributy BoardState a Rows, řádek Vlastni ze svých leaderstats)
-- a jméno postavy počítače (atribut Captain).
-- Server posílá jen kódy, jména a čísla; text nastaví každý klient sám, proto ho každý hráč vidí
-- ve svém jazyce. Lokální změny se nereplikují. Automatický překlad Robloxu je vypnutý (AutoLocalize).
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Leaderboard = require(Shared:WaitForChild("Leaderboard"))
local Texts = require(script.Parent.Texts)

local WorldTexts = {}

local started = false

local function sign(label: Instance)
	if label:IsA("TextLabel") then
		local code = label:GetAttribute("SignCode")
		label.Text = if type(code) == "string" then Texts.SIGN[code] or "" else ""
	end
end

local function captain(model: Instance)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local key = model:GetAttribute("Captain")
	if humanoid and type(key) == "string" then
		humanoid.DisplayName = Texts.captain(key)
	end
end

local function setText(gui: Instance, name: string, text: string)
	local label = gui:FindFirstChild(name)
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

-- Sloupec tabule: řádky z atributu Rows (JSON od serveru), prázdný = „Zatím nikdo.“
-- Pořadí a jména jdou do label, čísla do vedlejšího label.Name .. "Cisla" (zarovnaného doprava).
local function column(label: Instance)
	if not label:IsA("TextLabel") then
		return
	end
	local numbers = label.Parent and label.Parent:FindFirstChild(label.Name .. "Cisla")
	local function show(names: string, values: string)
		label.Text = names
		if numbers and numbers:IsA("TextLabel") then
			numbers.Text = values
		end
	end
	local raw = label:GetAttribute("Rows")
	if type(raw) ~= "string" then
		show("", "")
		return
	end
	local ok, rows = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(rows) ~= "table" then
		show("", "")
		return
	end
	if #rows == 0 then
		show(Texts.BOARD_NOBODY, "")
		return
	end
	local names, values = {}, {}
	for rank, row in rows do
		local name = if type(row) == "table" and type(row.name) == "string" then row.name else ""
		local value = if type(row) == "table" and type(row.value) == "number" then row.value else 0
		table.insert(names, Texts.boardName(rank, name))
		table.insert(values, Texts.formatNumber(value))
	end
	show(table.concat(names, "\n"), table.concat(values, "\n"))
end

-- Vlastní výhry a mince podle leaderstats hráče, který se dívá (jako v seznamu hráčů).
local function mineText(): string
	local stats = Players.LocalPlayer:FindFirstChild("leaderstats")
	local function value(name: string): number
		local v = stats and stats:FindFirstChild(name)
		return if v and v:IsA("IntValue") then v.Value else 0
	end
	return Texts.boardMine(value(Leaderboard.WINS), value(Leaderboard.COINS))
end

local function board(gui: Instance)
	setText(gui, "Vlastni", mineText())
	setText(gui, "Nadpis", Texts.BOARD_TITLE)
	setText(gui, "VyhryNadpis", Texts.BOARD_WINS)
	setText(gui, "MinceNadpis", Texts.BOARD_COINS)
	setText(gui, "Stav", Texts.BOARD_LOADING)
	for _, name in { "Vyhry", "Mince" } do
		local label = gui:FindFirstChild(name)
		if label then
			column(label)
		end
	end
end

-- Tabule obtížnosti a šipka rozcestníku: nápis (a u tabule násobek mincí) podle atributu Level modelu.
local function levelBoard(gui: Instance)
	local model = gui:FindFirstAncestorWhichIsA("Model")
	local level = model and model:GetAttribute("Level")
	local info = if type(level) == "number" then Config.TABLES[level] else nil
	if not info then
		return
	end
	local name = gui:FindFirstChild("Nazev", true)
	if name and name:IsA("TextLabel") then
		name.Text = Texts.LEVEL_NAMES[info.id] or ""
	end
	local coins = gui:FindFirstChild("Nasobek", true)
	if coins and coins:IsA("TextLabel") then
		coins.Text = Texts.levelCoins(info.coins)
	end
end

-- Všechny texty znovu (po změně jazyka).
function WorldTexts.refresh()
	for _, label in CollectionService:GetTagged(Config.TAG_SIGN) do
		sign(label)
	end
	for _, model in CollectionService:GetTagged(Config.TAG_CAPTAIN) do
		captain(model)
	end
	for _, gui in CollectionService:GetTagged(Config.TAG_BOARD) do
		board(gui)
	end
	for _, gui in CollectionService:GetTagged(Config.TAG_LEVEL_BOARD) do
		levelBoard(gui)
	end
	for _, gui in CollectionService:GetTagged(Config.TAG_SIGNPOST) do
		levelBoard(gui)
	end
end

-- Řádek Vlastni se obnoví při každé změně vlastních leaderstats.
local function watchStats()
	local player = Players.LocalPlayer
	local function update()
		for _, gui in CollectionService:GetTagged(Config.TAG_BOARD) do
			setText(gui, "Vlastni", mineText())
		end
	end
	local function hook(item: Instance)
		if item:IsA("IntValue") then
			item.Changed:Connect(update)
		end
	end
	local function stats(folder: Instance)
		folder.ChildAdded:Connect(function(item: Instance)
			hook(item)
			update()
		end)
		for _, item in folder:GetChildren() do
			hook(item)
		end
		update()
	end
	player.ChildAdded:Connect(function(item: Instance)
		if item.Name == "leaderstats" then
			stats(item)
		end
	end)
	local existing = player:FindFirstChild("leaderstats")
	if existing then
		stats(existing)
	end
end

local function noAutoLocalize(item: Instance)
	if item:IsA("LayerCollector") then
		item.AutoLocalize = false
	end
end

-- Značka: text hned, po změně atributů a jednou navíc once (posluchače uvnitř).
local function watch(tag: string, apply: (Instance) -> (), attributes: { string }, once: ((Instance) -> ())?)
	local function add(item: Instance)
		apply(item)
		if once then
			task.spawn(once, item)
		end
		for _, attribute in attributes do
			item:GetAttributeChangedSignal(attribute):Connect(function()
				apply(item)
			end)
		end
	end
	for _, item in CollectionService:GetTagged(tag) do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
end

function WorldTexts.start()
	if started then
		return
	end
	started = true
	watch(Config.TAG_SIGN, sign, { "SignCode" })
	watch(Config.TAG_CAPTAIN, captain, { "Captain" })
	watch(Config.TAG_BOARD, board, { "BoardState" }, function(gui: Instance)
		-- Sloupce může server vytvořit až po značce.
		-- Řádek Vlastni má jen tabule postavená serverem, ruční ho mít nemusí: čeká se na něj zvlášť.
		task.spawn(function()
			if gui:WaitForChild("Vlastni", 10) then
				setText(gui, "Vlastni", mineText())
			end
		end)
		for _, name in { "Nadpis", "Vyhry", "Mince" } do
			gui:WaitForChild(name, 10)
		end
		for _, name in { "Vyhry", "Mince" } do
			local label = gui:FindFirstChild(name)
			if label then
				label:GetAttributeChangedSignal("Rows"):Connect(function()
					column(label)
				end)
			end
		end
		board(gui)
	end)
	-- Tabule obtížností: štítky můžou se streamingem dorazit až po SurfaceGui.
	watch(Config.TAG_LEVEL_BOARD, levelBoard, {}, function(gui: Instance)
		gui:WaitForChild("Nazev", 10)
		local row = gui:WaitForChild("Radek", 10)
		if row then
			row:WaitForChild("Nasobek", 10)
		end
		levelBoard(gui)
	end)
	-- Šipky rozcestníku: nápis obtížnosti jako na tabuli (Nazev, atribut Level modelu šipky).
	watch(Config.TAG_SIGNPOST, levelBoard, {}, function(gui: Instance)
		if gui:WaitForChild("Radek", 10) and gui:FindFirstChild("Radek"):WaitForChild("Nazev", 10) then
			levelBoard(gui)
		end
	end)
	watchStats()
	Workspace.DescendantAdded:Connect(noAutoLocalize)
	for _, item in Workspace:GetDescendants() do
		noAutoLocalize(item)
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	playerGui.DescendantAdded:Connect(noAutoLocalize)
	for _, item in playerGui:GetDescendants() do
		noAutoLocalize(item)
	end
end

return WorldTexts
