--!strict
-- Stav partie, který server posílá klientovi (MatchState). Bez Roblox API, testuje se v Lune.
-- Základem je jen GameLogic.view; přidávají se čísla a události bez poloh lodí soupeře.
local GameLogic = require("./GameLogic")

-- Událost z pohledu serveru: first a by jsou čísla hráčů v GameLogic.
export type RawEvent = {
	kind: "start" | "shot" | "error" | "placed",
	first: number?, -- start: kdo začíná
	by: number?, -- shot: kdo vystřelil
	number: number?, -- shot: číslo, error: zadané číslo, pokud šlo přečíst
	code: string?, -- error: kód odmítnutí
}

export type Extras = {
	remaining: number?, -- zbývající sekundy rozmístění (i necelé)
	first: number?, -- hráč, který v souboji začínal
	event: RawEvent?,
}

export type Payload = { [string]: any }

local MatchView = {}

local function who(player: number?, side: number): string?
	if player == nil then
		return nil
	end
	return if player == side then "you" else "foe"
end

-- Převede událost na pohled strany side. Neznámou událost vynechá.
local function eventFor(event: RawEvent?, side: number): { [string]: any }?
	if not event then
		return nil
	end
	if event.kind == "start" then
		return { kind = "start", first = who(event.first, side) }
	elseif event.kind == "shot" then
		return { kind = "shot", by = who(event.by, side), number = event.number }
	elseif event.kind == "error" then
		return { kind = "error", code = event.code, number = event.number }
	elseif event.kind == "placed" then
		return { kind = "placed" }
	end
	return nil
end

function MatchView.build(state: GameLogic.State, side: number, extras: Extras): Payload
	local payload = GameLogic.view(state, side)
	payload.foe = "computer"
	if state.phase == "placing" and extras.remaining then
		payload.secondsLeft = math.max(0, math.ceil(extras.remaining))
	end
	if state.phase ~= "placing" then
		payload.first = who(extras.first, side)
	end
	payload.event = eventFor(extras.event, side)
	return payload
end

-- Hráč sedí u stolu a nehraje.
function MatchView.idle(level: number, canStart: boolean): Payload
	return { phase = "idle", tableLevel = level, canStart = canStart }
end

return MatchView
