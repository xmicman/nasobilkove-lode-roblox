--!strict
-- Úložiště postupu v paměti. failGet a failUpdate: kolik dalších načtení nebo uložení selže.
-- duringUpdate: jednorázový háček, který proběhne uprostřed uložení, než se zapíše (souběh načtení
-- a uložení). writes: kolik zápisů se povedlo pro každý klíč.
local Store = {}
Store.__index = Store

type Fields = {
	data: { [string]: any },
	failGet: number,
	failUpdate: number,
	gets: number,
	updates: number,
	writes: { [string]: number },
	duringUpdate: (() -> ())?,
}
export type Store = typeof(setmetatable({} :: Fields, Store))

local function copy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = copy(x)
	end
	return out
end

function Store.new(): Store
	return setmetatable({ data = {}, failGet = 0, failUpdate = 0, gets = 0, updates = 0, writes = {} } :: Fields, Store)
end

function Store.get(self: Store, key: string): any
	self.gets += 1
	if self.failGet > 0 then
		self.failGet -= 1
		error("výpadek úložiště při načtení")
	end
	return copy(self.data[key])
end

function Store.update(self: Store, key: string, fn: (any) -> any)
	self.updates += 1
	if self.failUpdate > 0 then
		self.failUpdate -= 1
		error("výpadek úložiště při uložení")
	end
	local value = copy(fn(copy(self.data[key])))
	local hook = self.duringUpdate
	if hook then
		self.duringUpdate = nil
		hook()
	end
	self.data[key] = value
	self.writes[key] = (self.writes[key] or 0) + 1
end

-- Kolik zápisů se povedlo pro klíč.
function Store.writesFor(self: Store, key: string): number
	return self.writes[key] or 0
end

-- Co je opravdu uložené (kopie).
function Store.saved(self: Store, key: string): any
	return copy(self.data[key])
end

return Store
