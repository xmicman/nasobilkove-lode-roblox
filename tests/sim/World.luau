--!strict
-- Svět simulace: jeden stůl, sedadla, hráči a skutečné TableMatch a ProfileCore s náhražkami
-- Robloxu (virtuální hodiny, úložiště v paměti, deterministická náhoda).
local Clock = require("./Clock")
local Store = require("./Store")
local Client = require("./Client")
local TableMatch = require("../../src/shared/TableMatch")
local ProfileCore = require("../../src/shared/ProfileCore")

local World = {}
World.__index = World

export type Options = { level: number?, noStore: boolean?, seed: number?, day: number? }

type Fields = {
	clock: Clock.Clock,
	store: Store.Store,
	tableId: string,
	level: number,
	seats: { [number]: any },
	match: TableMatch.Core,
	profile: ProfileCore.Core,
	warnings: { string },
	board: { [number]: { wins: number, coins: number } }, -- co by se zapsalo do žebříčku
	seed: number,
	nextId: number,
}
export type World = typeof(setmetatable({} :: Fields, World))

-- Lineární kongruenční generátor: stejné semínko, stejná partie.
local function lcg(seed: number): (number, number) -> number
	local state = seed
	return function(a: number, b: number): number
		state = (state * 1103515245 + 12345) % 2147483648
		return a + (state // 65536) % (b - a + 1)
	end
end

function World.new(options: Options?): World
	local opts = options or {}
	local clock = Clock.new(opts.day)
	local store = Store.new()
	local self = setmetatable({
		clock = clock,
		store = store,
		tableId = "T1",
		level = opts.level or 1,
		seats = {},
		warnings = {},
		board = {},
		seed = opts.seed or 7,
		nextId = 0,
	} :: any, World) :: World

	self.profile = ProfileCore.new({
		store = if opts.noStore then nil else {
			get = function(key: string): any
				return store:get(key)
			end,
			update = function(key: string, fn: (any) -> any)
				store:update(key, fn)
			end,
		},
		key = function(player: any): string
			return `u{player.id}`
		end,
		now = function(): number
			return clock:now()
		end,
		today = function(): number
			return clock:today()
		end,
		delay = function(seconds: number, fn: () -> ())
			clock:delay(seconds, fn)
		end,
		spawn = function(fn: () -> ())
			fn()
		end,
		warn = function(message: string)
			table.insert(self.warnings, message)
		end,
		connected = function(player: any): boolean
			return player.connected
		end,
		send = function(player: any, summary: any)
			player.client:onProgress(summary)
		end,
		onSaved = function(player: any, state: any)
			self.board[player.id] = { wins = state.wins, coins = state.coins }
		end,
	})

	self.match = TableMatch.new({
		now = function(): number
			return clock:now()
		end,
		delay = function(seconds: number, fn: () -> ())
			clock:delay(seconds, fn)
		end,
		newRandom = function(): (number, number) -> number
			self.seed += 1
			return lcg(self.seed)
		end,
		seatOf = function(player: any): (string?, number)
			for side = 1, 2 do
				if self.seats[side] == player then
					return self.tableId, side
				end
			end
			return nil, 0
		end,
		occupant = function(tableId: string, side: number): any
			return if tableId == self.tableId then self.seats[side] else nil
		end,
		level = function(_tableId: string): number
			return self.level
		end,
		leave = function(player: any)
			self:stand(player)
		end,
		connected = function(player: any): boolean
			return player.connected
		end,
		send = function(player: any, payload: any)
			player.client:onState(payload)
		end,
		profile = {
			shot = self.profile.shot,
			win = self.profile.win,
			saveSoon = self.profile.saveSoon,
		},
	})
	return self
end

-- Nový hráč se připojí. id: stejné id = stejný účet (návrat po odpojení).
function World.join(self: World, name: string, id: number?): Client.Client
	self.nextId += 1
	local player = { name = name, id = id or self.nextId, connected = true, client = nil :: any }
	local client = Client.new(self, player)
	player.client = client
	self.profile.added(player)
	return client
end

function World.sit(self: World, client: Client.Client, side: number)
	assert(self.seats[side] == nil, `sedadlo {side} je obsazené`)
	self.seats[side] = client.player
	self.match.seatChanged(self.tableId, side, client.player)
end

function World.stand(self: World, player: any)
	for side = 1, 2 do
		if self.seats[side] == player then
			self.seats[side] = nil
			self.match.seatChanged(self.tableId, side, nil)
			player.client:onState(nil)
		end
	end
end

-- Hráč se odpojí: jako PlayerRemoving v Robloxu.
function World.quit(self: World, client: Client.Client)
	local player = client.player
	self.match.playerRemoving(player)
	self:stand(player)
	self.profile.removing(player)
	player.connected = false
end

-- Stav partie na serveru (jen pro kontrolu v testech).
function World.state(self: World): any
	local m = self.match.match(self.tableId)
	return if m then m.state else nil
end

function World.advance(self: World, seconds: number)
	self.clock:advance(seconds)
end

return World
