--!strict
-- Rozhodování u stolu bez Roblox API a bez hodin, testuje se v Lune:
-- co se stane, když hráč odejde, limit na tah a kdy začne partie dvou hráčů.
local Config = require("./Config")

local TableRules = {}

export type LeaveOutcome = "cancel" | "bot" | "keep"
export type TurnStep = "ok" | "warn" | "forfeit"

-- Hráč odešel od partie ve fázi phase. vsComputer: soupeřem byl od začátku počítač.
-- Rozmísťování a partie s počítačem se zruší, souboj dvou hráčů dohraje počítač, po konci se nic neruší.
function TableRules.onLeave(phase: string, vsComputer: boolean): LeaveOutcome
	if phase == "finished" then
		return "keep"
	elseif phase == "battle" and not vsComputer then
		return "bot"
	end
	return "cancel"
end

-- Stav tahu po elapsed sekundách bez výstřelu.
function TableRules.turnStep(elapsed: number): TurnStep
	if elapsed >= Config.TURN_WARN + Config.TURN_FORFEIT then
		return "forfeit"
	elseif elapsed >= Config.TURN_WARN then
		return "warn"
	end
	return "ok"
end

-- Po count propadnutích v partii: hraje dál hráč, nebo za něj počítač.
function TableRules.afterForfeit(count: number): "continue" | "bot"
	return if count >= Config.FORFEITS_TO_BOT then "bot" else "continue"
end

-- Začne partie dvou hráčů? seated: kolik sedadel je obsazených, hasMatch: stůl má partii
-- (i skončenou), wantAgain: kolik hráčů chce hrát znovu nebo spolu.
function TableRules.startTogether(seated: number, hasMatch: boolean, wantAgain: number): boolean
	if seated < 2 then
		return false
	end
	return not hasMatch or wantAgain >= 2
end

return TableRules
