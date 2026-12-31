--!strict
-- Prázdné moře na stolech, u kterých hráč nesedí: obě desky ukážou vodní mřížku s čísly
-- na okrajích v podobě stolu (živé moře nebo radar) a ve zvolené barvě hráče.
-- Je to jen ozdoba: nic neví o partii, takže na něm nejsou lodě ani značky výstřelů.
-- U stolu, kde hráč sedí, se skryje a moře kreslí Board3D. Skryje se tam i cedulka stolu,
-- aby nebyla v záběru (jen u tohoto hráče, ostatní ji vidí dál).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SeaTheme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SeaTheme"))
local SeaSurface = require(script.Parent.SeaSurface)

-- Natočení popisků jako u strany 1 v Board3D.
local TURN = CFrame.Angles(0, -math.pi / 2, 0)

type Entry = {
	model: Model,
	folder: Folder,
	seas: { SeaSurface.SeaSurface },
	level: number?,
	connections: { RBXScriptConnection },
}

type Fields = {
	entries: { [Model]: Entry },
	color: string?,
	seated: string?, -- jméno stolu, u kterého hráč sedí
	connections: { RBXScriptConnection },
}

local IdleSea = {}
IdleSea.__index = IdleSea

export type IdleSea = typeof(setmetatable({} :: Fields, IdleSea))

local function isTable(model: Instance): boolean
	if not model:IsA("Model") then
		return false
	end
	local one = model:FindFirstChild("Zidle1")
	local two = model:FindFirstChild("Zidle2")
	return one ~= nil and one:FindFirstChild("Seat1") ~= nil and two ~= nil and two:FindFirstChild("Seat2") ~= nil
end

local function levelOf(model: Model): number?
	local value = model:GetAttribute("Level")
	return if type(value) == "number" then value else nil
end

function IdleSea._theme(self: IdleSea, entry: Entry): SeaTheme.Theme
	return SeaTheme.forLevel(entry.level, self.color)
end

function IdleSea._show(self: IdleSea, entry: Entry)
	local here = self.seated == entry.model.Name
	entry.folder.Parent = if here then nil else Workspace
	local sign = entry.model:FindFirstChild("Cedulka")
	if sign then
		for _, item in sign:GetDescendants() do
			if item:IsA("BasePart") then
				item.LocalTransparencyModifier = if here then 1 else 0
			elseif item:IsA("SurfaceGui") then
				item.Enabled = not here
			end
		end
	end
end

function IdleSea._add(self: IdleSea, model: Model)
	if self.entries[model] then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "PrazdneMore"
	local entry: Entry = { model = model, folder = folder, seas = {}, level = levelOf(model), connections = {} }
	local pivot = model:GetPivot()
	for board = 1, 2 do
		table.insert(entry.seas, SeaSurface.new(folder, pivot, board, TURN, self:_theme(entry), true))
	end
	table.insert(
		entry.connections,
		model:GetAttributeChangedSignal("Level"):Connect(function()
			entry.level = levelOf(model)
			for _, sea in entry.seas do
				sea:setTheme(self:_theme(entry))
			end
		end)
	)
	table.insert(
		entry.connections,
		model.AncestryChanged:Connect(function()
			if not model:IsDescendantOf(Workspace) then
				self:_remove(model)
			end
		end)
	)
	self.entries[model] = entry
	self:_show(entry)
end

function IdleSea._remove(self: IdleSea, model: Model)
	local entry = self.entries[model]
	if not entry then
		return
	end
	self.entries[model] = nil
	for _, c in entry.connections do
		c:Disconnect()
	end
	for _, sea in entry.seas do
		sea:destroy()
	end
	entry.folder:Destroy()
end

function IdleSea.new(): IdleSea
	local self = setmetatable({ entries = {}, color = nil, seated = nil, connections = {} } :: Fields, IdleSea)
	local function consider(child: Instance)
		-- Stůl může přijít po částech (streaming, stavba serverem), proto chvíli počkat na židle.
		task.spawn(function()
			for _ = 1, 20 do
				if not child:IsDescendantOf(Workspace) then
					return
				end
				if isTable(child) then
					self:_add(child :: Model)
					return
				end
				task.wait(0.5)
			end
		end)
	end
	for _, child in Workspace:GetChildren() do
		consider(child)
	end
	table.insert(self.connections, Workspace.ChildAdded:Connect(consider))
	return self
end

-- Zvolená barva moře hráče (nil = Modré moře).
function IdleSea.setColor(self: IdleSea, color: string?)
	if self.color == color then
		return
	end
	self.color = color
	for _, entry in self.entries do
		for _, sea in entry.seas do
			sea:setTheme(self:_theme(entry))
		end
	end
end

-- Stůl, u kterého hráč sedí (nil = nesedí nikde).
function IdleSea.setSeated(self: IdleSea, tableId: string?)
	self.seated = tableId
	for _, entry in self.entries do
		self:_show(entry)
	end
end

return IdleSea
