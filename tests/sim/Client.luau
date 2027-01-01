--!strict
-- Simulovaný hráč: posílá úkony jako klient a z každého stavu od serveru skládá zprávu stejně
-- jako Main.client. Info a tlačítka počítá MatchMessages, tedy stejný kód jako ve hře.
-- Efekty letu střel se nepřehrávají: zpráva k výstřelu platí hned (jako „Efekty: méně“).
local Config = require("../../src/shared/Config")
local MatchMessages = require("../../src/client/MatchMessages")

local Client = {}
Client.__index = Client

type Fields = {
	world: any,
	player: any,
	payload: any,
	vertical: boolean, -- směr příští lodě na tlačítku Otočit
	message: string?,
	summary: any,
	received: number, -- kolik stavů od serveru přišlo
	events: { any }, -- všechny události v pořadí
	viewingOwn: boolean, -- klepl na Moje moře (platí jen do konce tahu a nejvýš OWN_SEA_SECONDS)
	viewStart: number, -- virtuální čas klepnutí na Moje moře
}
export type Client = typeof(setmetatable({} :: Fields, Client))

function Client.new(world: any, player: any): Client
	return setmetatable({
		world = world,
		player = player,
		payload = nil,
		vertical = false,
		message = nil,
		summary = nil,
		received = 0,
		events = {},
		viewingOwn = false,
		viewStart = 0,
	} :: Fields, Client)
end

local function tapToFire(payload: any): boolean
	local level = Config.TABLES[if payload and payload.tableLevel then payload.tableLevel else 1]
	return level ~= nil and level.tapToFire == true
end

-- Jako Main.client apply: nová fáze smaže zprávu, událost dá novou zprávu.
function Client.onState(self: Client, payload: any)
	self.received += 1
	local before = if self.payload then self.payload.phase else nil
	self.payload = payload
	local now = if payload then payload.phase else nil
	if now ~= before then
		self.message = nil
	end
	local event = payload and payload.event
	if type(event) == "table" then
		table.insert(self.events, event)
		local text = MatchMessages.describe(payload, event, tapToFire(payload))
		if text then
			self.message = text
		end
	end
	-- Prohlížení vlastního moře platí jen na vlastním tahu, jinak se samo vypne.
	self.viewingOwn = self:isViewing()
end

-- Prohlíží teď vlastní moře? Jako ve hře: jen na vlastním tahu a nejvýš OWN_SEA_SECONDS.
function Client.isViewing(self: Client): boolean
	return MatchMessages.viewingOwn(self.payload, self:_ctx())
end

function Client.onProgress(self: Client, summary: any)
	self.summary = summary
end

function Client._ctx(self: Client): MatchMessages.Ctx
	return {
		tapToFire = tapToFire(self.payload),
		touch = true,
		effectBy = nil,
		message = self.message,
		hints = {},
		aimed = nil,
		fired = {},
		viewingOwn = self.viewingOwn,
		viewSeconds = if self.viewingOwn then self.world.clock:now() - self.viewStart else 0,
	}
end

-- Text v infu, jak by ho hráč viděl.
function Client.info(self: Client): string
	return MatchMessages.panel(self.payload, self:_ctx()).info
end

-- Viditelná tlačítka akcí jako „Hotovo“ nebo „Hotovo (neaktivní)“.
function Client.buttons(self: Client): { string }
	local ctx = self:_ctx()
	local out = {}
	for _, b in MatchMessages.buttons(self.payload, ctx, MatchMessages.panel(self.payload, ctx), self.vertical) do
		table.insert(out, MatchMessages.buttonLabel(b))
	end
	return out
end

-- Klepnutí na Otočit: jen klient, server se dozví směr až s položením lodě.
function Client.rotate(self: Client): boolean
	self.vertical = not self.vertical
	return self.vertical
end

-- Velký nápis na konci: nadpis, výstřely, odměny.
function Client.banner(self: Client): { string }
	local title, detail, rewards = MatchMessages.banner(self.payload)
	return { title, detail, rewards }
end

function Client.phase(self: Client): string?
	return if self.payload then self.payload.phase else nil
end

function Client.myTurn(self: Client): boolean
	return MatchMessages.myTurn(self.payload)
end

-- Klepnutí na Moje moře nebo Zpět na střelbu. Vrátí, zda teď prohlíží.
function Client.toggleOwn(self: Client): boolean
	local viewing = self:isViewing()
	if viewing or MatchMessages.canViewOwn(self.payload, self:_ctx()) then
		self.viewingOwn = not viewing
		self.viewStart = self.world.clock:now()
	end
	return self:isViewing()
end

-- Pošle úkon. Před ním uplyne pause sekund (výchozí 0,6 s, víc než limit četnosti výstřelů).
function Client.act(self: Client, action: any, data: any?, pause: number?)
	self.world:advance(pause or 0.6)
	self.world.match.action(self.player, action, data)
end

-- Nákup ("buy") nebo volba ("choose") barvy moře jako z alba. Vrátí kód ze serveru (nil = zahozeno).
function Client.color(self: Client, action: any, id: any, pause: number?): string?
	self.world:advance(pause or 0.6)
	return self.world.profile.color(self.player, action, id)
end

-- Změna nastavení jako ProgressRequest("settings", raw).
function Client.settings(self: Client, raw: any, pause: number?): boolean
	self.world:advance(pause or 0.6)
	return self.world.profile.settings(self.player, raw)
end

-- Hlášení tutoriálu jako ProgressRequest("tutorial", data).
function Client.tutorial(self: Client, data: any, pause: number?): boolean
	self.world:advance(pause or 0.6)
	return self.world.profile.tutorial(self.player, data)
end

-- Při prohlížení vlastního moře se jako ve hře nic nepošle.
function Client.fire(self: Client, n: any, pause: number?)
	if self:isViewing() then
		return
	end
	self:act("fire", { number = n }, pause)
end

return Client
