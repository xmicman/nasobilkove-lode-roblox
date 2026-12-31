--!strict
-- Texty ve světě v jazyce hráče: cedulky u stolů (atribut SignCode), stany na ostrůvcích,
-- tabule se žebříčkem (atributy BoardState a Rows) a jméno postavy počítače (atribut Captain).
-- Server posílá jen kódy, jména a čísla; text nastaví každý klient sám, proto ho každý hráč vidí
-- ve svém jazyce. Lokální změny se nereplikují. Automatický překlad Robloxu je vypnutý (AutoLocalize).
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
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
local function column(label: Instance)
	if not label:IsA("TextLabel") then
		return
	end
	local raw = label:GetAttribute("Rows")
	if type(raw) ~= "string" then
		label.Text = ""
		return
	end
	local ok, rows = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(rows) ~= "table" then
		label.Text = ""
		return
	end
	if #rows == 0 then
		label.Text = Texts.BOARD_NOBODY
		return
	end
	local lines = {}
	for rank, row in rows do
		local name = if type(row) == "table" and type(row.name) == "string" then row.name else ""
		local value = if type(row) == "table" and type(row.value) == "number" then row.value else 0
		table.insert(lines, Texts.boardRow(rank, name, value))
	end
	label.Text = table.concat(lines, "\n")
end

local function board(gui: Instance)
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

-- Stan „Stan<úroveň>“: dva štítky Popisek, vyšší je název stolu, nižší poznámka.
local function tent(model: Instance)
	local level = tonumber(string.match(model.Name, "^Stan(%d)$"))
	local info = if level then Config.TABLES[level] else nil
	if not info then
		return
	end
	local parts = {}
	for _, child in model:GetChildren() do
		if child.Name == "Popisek" and child:IsA("BasePart") then
			table.insert(parts, child)
		end
	end
	table.sort(parts, function(a: BasePart, b: BasePart): boolean
		return a.Position.Y > b.Position.Y
	end)
	local texts = { Texts.TABLE_NAMES[info.id], Texts.TENT_NOTES[info.id] }
	for i, part in parts do
		local label = part:FindFirstChildWhichIsA("TextLabel", true)
		if label and texts[i] then
			label.Text = texts[i]
		end
		local gui = part:FindFirstChildWhichIsA("SurfaceGui")
		if gui then
			gui.AutoLocalize = false
		end
	end
end

local function tents(): { Instance }
	local out = {}
	local cove = Workspace:FindFirstChild("Zatoka")
	local islets = cove and cove:FindFirstChild("Ostruvky")
	if islets then
		for _, child in islets:GetChildren() do
			if string.match(child.Name, "^Stan%d$") then
				table.insert(out, child)
			end
		end
	end
	return out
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
	for _, model in tents() do
		tent(model)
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
	-- Stany staví server při startu, klient se může připojit dřív i později.
	for _, model in tents() do
		tent(model)
	end
	-- Se streamingem dorazí štítky stanu až po modelu: text se dosadí při každém novém štítku.
	Workspace.DescendantAdded:Connect(function(item: Instance)
		noAutoLocalize(item)
		if item:IsA("TextLabel") then
			local model = item:FindFirstAncestorWhichIsA("Model")
			while model and not string.match(model.Name, "^Stan%d$") do
				model = model:FindFirstAncestorWhichIsA("Model")
			end
			if model then
				task.defer(tent, model)
			end
		end
	end)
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
