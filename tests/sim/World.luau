--!strict
-- Svět simulace: stoly (výchozí T1), sedadla, hráči a skutečné TableMatch a ProfileCore s náhražkami
-- Robloxu (virtuální hodiny, úložiště v paměti, deterministická náhoda).
local Clock = require("./Clock")
local Store = require("./Store")
local Client = require("./Client")
local TableMatch = require("../../src/shared/TableMatch")
local TableSign = require("../../src/shared/TableSign")
local ProfileCore = require("../../src/shared/ProfileCore")
local Measure = require("../../src/shared/Measure")

local World = {}
World.__index = World

-- measure: "record" zapisuje události měření do sent, "fail" při každém odeslání vyhodí chybu.
export type Options = { level: number?, noStore: boolean?, seed: number?, day: number?, measure: string? }

-- Jedno odeslání měření (mereni-hry), jak by šlo do AnalyticsService.
export type Sent = { player: string, kind: string, name: string, number: number, fields: { string } }

type Fields = {
	clock: Clock.Clock,
	store: Store.Store,
	tableId: string,
	level: number,
	seats: { [number]: any }, -- sedadla stolu T1
	tables: { [string]: { [number]: any } }, -- sedadla podle stolu
	statuses: { [string]: any }, -- poslední stav cedulky a mol podle stolu (env.onStatus)
	statusCount: number, -- kolikrát přišel onStatus (podpis brání opakování stejného stavu)
	match: TableMatch.Core,
	profile: ProfileCore.Core,
	warnings: { string },
	board: { [number]: { wins: number, coins: number } }, -- co by se zapsalo do žebříčku
	seed: number,
	nextId: number,
	measure: Measure.Measure?,
	sent: { Sent },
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
		tables = {},
		statuses = {},
		statusCount = 0,
		warnings = {},
		board = {},
		seed = opts.seed or 7,
		nextId = 0,
		sent = {},
	} :: any, World) :: World
	if opts.measure then
		local fail = opts.measure == "fail"
		self.measure = Measure.new({
			send = function(player: any, kind: string, name: string, number: number, fields: { string })
				if fail then
					error("AnalyticsService nedostupná")
				end
				table.insert(self.sent, { player = player.name, kind = kind, name = name, number = number, fields = fields })
			end,
			now = function(): number
				return clock:now()
			end,
		})
	end
	local measure = self.measure
	self.tables[self.tableId] = self.seats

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
		onLoaded = if measure
			then function(player: any, fresh: boolean)
				measure.joined(player, fresh)
			end
			else nil,
		onTutorialEnd = if measure
			then function(player: any, ending: string, origin: string)
				measure.tutorial(player, ending, origin)
			end
			else nil,
	})
	-- Jako MatchService: začátek a konec partie jde kromě měření i do postupu (tutoriál). Bez měření
	-- se měří naprázdno, aby postup dostal začátek a konec partie vždy.
	local base = measure or Measure.new({
		send = function() end,
		now = function(): number
			return clock:now()
		end,
	})
	local matchMeasure = table.clone(base)
	local profile = self.profile
	matchMeasure.started = function(player: any, level: number, vsComputer: boolean)
		base.started(player, level, vsComputer)
		profile.matchStarted(player)
	end
	matchMeasure.finished = function(player: any, level: number, vsComputer: boolean)
		base.finished(player, level, vsComputer)
		profile.matchFinished(player)
	end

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
			for tableId, seats in self.tables do
				for side = 1, 2 do
					if seats[side] == player then
						return tableId, side
					end
				end
			end
			return nil, 0
		end,
		occupant = function(tableId: string, side: number): any
			local seats = self.tables[tableId]
			return if seats then seats[side] else nil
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
		onStatus = function(tableId: string, status: any)
			self.statuses[tableId] = status
			self.statusCount += 1
		end,
		profile = {
			shot = self.profile.shot,
			win = self.profile.win,
			saveSoon = self.profile.saveSoon,
		},
		measure = matchMeasure,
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

-- Postavy počítače u stolu: jméno pro Seat1 a Seat2, "" kde nesedí (jako TableService podle onStatus).
function World.computer(self: World, tableId: string?): { string }
	local status = self.statuses[tableId or self.tableId]
	return if status then TableSign.computerSeats(status) else { "", "" }
end

-- Hráč si sedne. tableId: jiný stůl než výchozí T1 (stejná obtížnost).
-- Na sedadlo s postavou počítače si jako v Robloxu nesedne, pak vrátí false.
function World.sit(self: World, client: Client.Client, side: number, tableId: string?): boolean
	local id = tableId or self.tableId
	local seats = self.tables[id]
	if not seats then
		seats = {}
		self.tables[id] = seats
	end
	assert(seats[side] == nil, `sedadlo {side} u stolu {id} je obsazené`)
	if self:computer(id)[side] ~= "" then
		return false
	end
	seats[side] = client.player
	self.match.seatChanged(id, side, client.player)
	return true
end

function World.stand(self: World, player: any)
	for tableId, seats in self.tables do
		for side = 1, 2 do
			if seats[side] == player then
				seats[side] = nil
				self.match.seatChanged(tableId, side, nil)
				player.client:onState(nil)
			end
		end
	end
end

-- Hráč se odpojí: jako PlayerRemoving v Robloxu.
function World.quit(self: World, client: Client.Client)
	local player = client.player
	self.match.playerRemoving(player)
	self:stand(player)
	self.profile.removing(player)
	if self.measure then
		self.measure.removing(player)
	end
	player.connected = false
end

-- Stav partie na serveru (jen pro kontrolu v testech).
function World.state(self: World, tableId: string?): any
	local m = self.match.match(tableId or self.tableId)
	return if m then m.state else nil
end

function World.advance(self: World, seconds: number)
	self.clock:advance(seconds)
end

return World
