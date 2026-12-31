--!strict
-- Cedulka a mola u stolu bez Roblox API: co ukázat podle obsazení a stavu partie.
-- Server ji zjistí v TableMatch (onStatus), ve světě ji nastaví TableService.
-- Nikdy neprozradí jména ani polohu lodí, jen délky lodí, které už jsou na moři.
local Config = require("./Config")

local TableSign = {}

export type Phase = "none" | "placing" | "battle" | "finished"
export type Status = {
	seated: { boolean }, -- kdo sedí na Seat1 a Seat2
	phase: Phase, -- partie u stolu
	vsComputer: boolean, -- aspoň jednu stranu hraje počítač
	placed: { { number } }, -- délky lodí, které strana při rozmísťování už položila
	bots: { boolean }, -- za stranu hraje počítač
	names: { string }, -- jméno postavy počítače strany ("" bez počítače)
}

TableSign.TEXTS = {
	free = "Volno",
	waiting = "Čeká hráč. Přisedni si!",
	computer = "Hraje s počítačem",
	busy = "Hraje se",
}

function TableSign.free(): Status
	return {
		seated = { false, false },
		phase = "none",
		vsComputer = false,
		placed = { {}, {} },
		bots = { false, false },
		names = { "", "" },
	}
end

function TableSign.text(status: Status): string
	local count = (if status.seated[1] then 1 else 0) + (if status.seated[2] then 1 else 0)
	if count == 0 then
		return TableSign.TEXTS.free
	elseif count == 2 then
		return TableSign.TEXTS.busy
	elseif (status.phase == "placing" or status.phase == "battle") and status.vsComputer then
		return TableSign.TEXTS.computer
	end
	return TableSign.TEXTS.waiting
end

-- Délky lodí, které na molu strany zůstanou. Před partií a po ní jsou tam všechny,
-- při rozmísťování ubývají položené, v souboji je molo prázdné.
function TableSign.ships(status: Status, side: number): { number }
	if status.phase == "battle" then
		return {}
	end
	local left = table.clone(Config.SHIP_LENGTHS)
	if status.phase == "placing" then
		for _, length in status.placed[side] or {} do
			local i = table.find(left, length)
			if i then
				table.remove(left, i)
			end
		end
	end
	return left
end

-- Kde sedí postava počítače: jméno pro Seat1 a Seat2, "" kde nesedí. Sedí jen během rozmísťování
-- a souboje na straně, kterou hraje počítač a na které nesedí hráč.
function TableSign.computerSeats(status: Status): { string }
	local result = { "", "" }
	if status.phase == "placing" or status.phase == "battle" then
		for side = 1, 2 do
			if status.bots[side] and not status.seated[side] then
				result[side] = status.names[side] or ""
			end
		end
	end
	return result
end

-- Stejný stav dá stejný podpis: server pak cedulku a mola mění jen při opravdové změně.
function TableSign.signature(status: Status): string
	local parts = {
		tostring(status.seated[1]),
		tostring(status.seated[2]),
		status.phase,
		tostring(status.vsComputer),
	}
	for side = 1, 2 do
		local lengths = table.clone(status.placed[side] or {})
		table.sort(lengths)
		table.insert(parts, table.concat(lengths, ","))
	end
	for _, name in TableSign.computerSeats(status) do
		table.insert(parts, name)
	end
	return table.concat(parts, "|")
end

return TableSign
