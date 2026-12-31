--!strict
-- Řádky žebříčku: řazení, výběr a texty. Bez Roblox API, testuje se v Lune.
-- Server (LeaderboardService) sem dá záznamy z OrderedDataStore a zobrazovaná jména.
local Config = require("./Config")

local Leaderboard = {}

Leaderboard.TITLE = "Žebříček"
Leaderboard.WINS = "Výhry"
Leaderboard.COINS = "Mince"
Leaderboard.LOADING = "Žebříček se načítá."
Leaderboard.NOBODY = "Zatím nikdo."
Leaderboard.UNKNOWN = "Hráč"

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

-- 1240 → "1 240".
function Leaderboard.format(n: number): string
	local s = tostring(math.floor(n))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	return (string.gsub(out, "^ ", ""))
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

-- Řádky sloupce: „1. Jméno  15“. names: zobrazovaná jména podle čísla účtu.
function Leaderboard.rows(entries: { Entry }, names: { [number]: string }): { string }
	local out = {}
	for rank, e in Leaderboard.top(entries) do
		table.insert(out, `{rank}. {names[e.id] or Leaderboard.UNKNOWN}  {Leaderboard.format(e.value)}`)
	end
	return out
end

-- Text sloupce pro tabuli: řádky, nebo věta, když je prázdný (nil = ještě se nenačetl).
function Leaderboard.column(rows: { string }?): string
	if rows == nil then
		return Leaderboard.LOADING
	elseif #rows == 0 then
		return Leaderboard.NOBODY
	end
	return table.concat(rows, "\n")
end

return Leaderboard
