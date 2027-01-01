--!strict
-- Řádky žebříčku: řazení a výběr. Bez Roblox API, testuje se v Lune.
-- Texty (nadpisy, formát čísel) skládá klient podle jazyka hráče (Texts.boardName, Texts.formatNumber).
-- Server (LeaderboardService) sem dá záznamy z OrderedDataStore a zobrazovaná jména.
local Config = require("./Config")

local Leaderboard = {}

-- Názvy sloupců v seznamu hráčů Robloxu: společné pro celý server, proto bez jazyka.
Leaderboard.WINS = "🏆"
Leaderboard.COINS = "💰" -- ne 🪙: to písmo Robloxu neumí nakreslit

export type Entry = { key: any, value: any }

-- Číslo účtu z klíče "u123", nebo nil (záporná čísla ze Studia, nesmysl).
function Leaderboard.idOf(key: any): number?
	if type(key) ~= "string" then
		return nil
	end
	local id = tonumber(string.match(key, "^u(%d+)$"))
	return if id and id > 0 then id else nil
end

-- Klíč pro zápis, nebo nil, když se hráč do žebříčku nezapisuje (Studio, host).
function Leaderboard.keyOf(userId: number): string?
	if type(userId) ~= "number" or userId <= 0 or userId ~= math.floor(userId) then
		return nil
	end
	return `u{userId}`
end

-- Platné záznamy seřazené od nejvyššího čísla, nejvýš LEADERBOARD_SIZE. Bez nul a cizích klíčů.
function Leaderboard.top(entries: { Entry }): { { id: number, value: number } }
	local out = {}
	for _, e in entries do
		local id = Leaderboard.idOf(e.key)
		local value = e.value
		if id and type(value) == "number" and value >= 1 then
			table.insert(out, { id = id, value = math.floor(value) })
		end
	end
	table.sort(out, function(a, b)
		if a.value ~= b.value then
			return a.value > b.value
		end
		return a.id < b.id
	end)
	while #out > Config.LEADERBOARD_SIZE do
		table.remove(out)
	end
	return out
end

export type Row = { name: string, value: number }

-- Řádky sloupce v pořadí: jméno ("" = neznámý účet) a číslo. names: zobrazovaná jména podle čísla účtu.
function Leaderboard.rows(entries: { Entry }, names: { [number]: string }): { Row }
	local out = {}
	for _, e in Leaderboard.top(entries) do
		table.insert(out, { name = names[e.id] or "", value = e.value })
	end
	return out
end

return Leaderboard
