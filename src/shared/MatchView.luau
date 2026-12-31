--!strict
-- Stav partie, který server posílá klientovi (MatchState). Bez Roblox API, testuje se v Lune.
-- Základem je jen GameLogic.view; přidávají se čísla a události bez poloh lodí soupeře.
local GameLogic = require("./GameLogic")
local MathUtils = require("./MathUtils")
local Progress = require("./Progress")

-- Událost z pohledu serveru: first a by jsou čísla hráčů v GameLogic.
export type RawEvent = {
	kind: "start" | "shot" | "error" | "placed" | "forfeit" | "foe_left" | "replaced",
	first: number?, -- start: kdo začíná
	by: number?, -- shot: kdo vystřelil, forfeit: komu propadl tah
	number: number?, -- shot: číslo, error: zadané číslo, pokud šlo přečíst
	code: string?, -- error: kód odmítnutí
}

export type Extras = {
	remaining: number?, -- zbývající sekundy rozmístění (i necelé)
	first: number?, -- hráč, který v souboji začínal
	event: RawEvent?,
	vsPlayer: boolean?, -- soupeř byl od začátku člověk (jinak počítač)
	foeReplaced: boolean?, -- za soupeře teď hraje počítač
	youReplaced: boolean?, -- za tebe teď hraje počítač (po propadnutích)
	waitingAgain: boolean?, -- klepl jsi na Hrát znovu a čeká se na soupeře
	turnWarning: boolean?, -- jsi na tahu dlouho, upozornění
	alone: boolean?, -- po konci: druhé sedadlo je prázdné, nabízí se Hrát s počítačem
	together: boolean?, -- po konci: na druhém sedadle sedí někdo nový, nabízí se Hrát spolu
	rewards: Progress.Gain?, -- co strana v partii získala, posílá se až po konci
}

export type IdleReason = "alone" | "busy" | "together"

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
	elseif event.kind == "forfeit" then
		return { kind = "forfeit", by = who(event.by, side) }
	elseif event.kind == "foe_left" then
		return { kind = "foe_left" }
	elseif event.kind == "replaced" then
		return { kind = "replaced" }
	end
	return nil
end

function MatchView.build(state: GameLogic.State, side: number, extras: Extras): Payload
	local payload = GameLogic.view(state, side)
	payload.foe = if extras.vsPlayer then "player" else "computer"
	payload.foeReplaced = extras.foeReplaced == true
	payload.youReplaced = extras.youReplaced == true
	payload.waitingAgain = extras.waitingAgain == true and state.phase == "finished"
	payload.turnWarning = extras.turnWarning == true and payload.yourTurn == true
	payload.alone = extras.alone == true and state.phase == "finished"
	payload.together = extras.together == true and state.phase == "finished"
	-- Odměny až po konci partie: objevy se pojmenují až tady.
	local rewards = extras.rewards
	if state.phase == "finished" and rewards then
		local cards = {}
		for _, n in rewards.cards do
			table.insert(cards, { number = n, rarity = MathUtils.rarity(n) })
		end
		payload.rewards = { coins = rewards.coins, cards = cards, finds = table.clone(rewards.finds), daily = rewards.daily }
	end
	if state.phase == "placing" and extras.remaining then
		payload.secondsLeft = math.max(0, math.ceil(extras.remaining))
	end
	if state.phase ~= "placing" then
		payload.first = who(extras.first, side)
	end
	payload.event = eventFor(extras.event, side)
	return payload
end

-- Lodě před startem (lode-hned-po-usednuti): jen vlastní lodě hráče, který pohled dostane.
export type Draft = {
	ships: { { string } },
	event: RawEvent?,
}

-- Hráč sedí u stolu a nehraje. reason: sám (Hrát s počítačem), čeká na konec cizí partie (busy),
-- nebo může hrát spolu s hráčem, který právě dohrál s počítačem (together).
-- draft: hráč smí před startem pokládat lodě (placing = true) a tohle jsou jeho lodě.
function MatchView.idle(level: number, canStart: boolean, reason: IdleReason?, waitingAgain: boolean?, draft: Draft?): Payload
	local payload: Payload = {
		phase = "idle",
		tableLevel = level,
		canStart = canStart,
		reason = reason or "alone",
		waitingAgain = waitingAgain == true,
		placing = draft ~= nil,
	}
	if draft then
		payload.ships = draft.ships
		payload.event = eventFor(draft.event, 1)
	end
	return payload
end

return MatchView
