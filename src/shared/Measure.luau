--!strict
-- Měření hry bez Roblox API (mereni-hry): rozhoduje, co a kdy poslat do AnalyticsService.
-- Trychtýř první hry jen u hráče s prázdným postupem, každý krok nejvýš jednou a jen po předchozím.
-- Události partie s poli jen z Config.MEASURE (obtížnost, soupeř, fáze). Nic osobního.
-- Posílá env.send; na serveru MeasureService (pcall, nic ve Studiu), v testech jen zápis.
local Config = require("./Config")

local Measure = {}

-- kind "step": number = číslo kroku, name = název kroku; kind "event": number = hodnota, fields = pole.
export type Send = (player: any, kind: string, name: string, number: number, fields: { string }) -> ()
export type Env = { send: Send, now: () -> number }

export type Measure = {
	joined: (player: any, fresh: boolean) -> (),
	seated: (player: any) -> (),
	ships: (player: any, count: number, full: boolean) -> (),
	fired: (player: any, hit: boolean) -> (),
	started: (player: any, level: number, vsComputer: boolean) -> (),
	finished: (player: any, level: number, vsComputer: boolean) -> (),
	left: (player: any, level: number, vsComputer: boolean, phase: string) -> (),
	mistakes: (player: any, count: number, level: number) -> (),
	album: (player: any) -> (),
	tutorial: (player: any, ending: string, origin: string) -> (),
	removing: (player: any) -> (),
}

type Entry = { fresh: boolean, step: number, games: number, lastAlbum: number }

local M = Config.MEASURE

local function levelField(level: number): string
	return M.levels[level] or M.levels[1]
end

local function foeField(vsComputer: boolean): string
	return if vsComputer then M.foes.computer else M.foes.player
end

function Measure.new(env: Env): Measure
	local entries: { [any]: Entry } = {}

	local function entryOf(player: any): Entry
		local e = entries[player]
		if not e then
			e = { fresh = false, step = 0, games = 0, lastAlbum = -math.huge }
			entries[player] = e
		end
		return e
	end

	-- Výpadek měření nesmí zastavit hru: chyba odeslání se spolkne.
	local function send(player: any, kind: string, name: string, number: number, fields: { string })
		pcall(env.send, player, kind, name, number, fields)
	end

	-- Krok n jen u nového hráče a jen hned po kroku n - 1.
	local function step(player: any, n: number)
		local e = entries[player]
		if e and e.fresh and e.step == n - 1 then
			e.step = n
			send(player, "step", M.steps[n], n, {})
		end
	end

	local function event(player: any, name: string, value: number, fields: { string })
		send(player, "event", name, value, fields)
	end

	local m = {} :: Measure

	function m.joined(player: any, fresh: boolean)
		local e = entryOf(player)
		e.fresh = fresh
		step(player, 1)
	end

	function m.seated(player: any)
		step(player, 2)
	end

	function m.ships(player: any, count: number, full: boolean)
		if count >= 1 then
			step(player, 3)
		end
		if full then
			step(player, 4)
		end
	end

	function m.fired(player: any, hit: boolean)
		step(player, 5)
		if hit then
			step(player, 6)
		end
	end

	function m.started(player: any, level: number, vsComputer: boolean)
		local e = entryOf(player)
		e.games += 1
		event(player, M.events.start, 1, { levelField(level), foeField(vsComputer) })
		if e.games >= 2 then
			step(player, 8)
		end
	end

	function m.finished(player: any, level: number, vsComputer: boolean)
		event(player, M.events.finish, 1, { levelField(level), foeField(vsComputer) })
		step(player, 7)
	end

	function m.left(player: any, level: number, vsComputer: boolean, phase: string)
		local field = M.phases[phase]
		if field then
			event(player, M.events.left, 1, { levelField(level), foeField(vsComputer), field })
		end
	end

	-- Počet chybných výsledků za partii (už ověřený v TableMatch). 0 se neposílá.
	function m.mistakes(player: any, count: number, level: number)
		if count > 0 then
			event(player, M.events.mistakes, count, { levelField(level) })
		end
	end

	function m.album(player: any)
		local e = entryOf(player)
		local now = env.now()
		if now - e.lastAlbum >= M.albumCooldown then
			e.lastAlbum = now
			event(player, M.events.album, 1, {})
		end
	end

	-- Konec tutoriálu (ověřený v ProfileCore): jak skončil a odkud se spustil. Neznámé kódy se nepošlou.
	function m.tutorial(player: any, ending: string, origin: string)
		local e, o = M.tutorialEnds[ending], M.tutorialOrigins[origin]
		if e and o then
			event(player, M.events.tutorial, 1, { e, o })
		end
	end

	function m.removing(player: any)
		entries[player] = nil
	end

	return m
end

return Measure
