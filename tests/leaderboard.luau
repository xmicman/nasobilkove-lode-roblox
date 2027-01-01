--!strict
-- Řádky žebříčku. Spouští je tests/run.luau.
local Leaderboard = require("../src/shared/Leaderboard")
local Texts = require("../src/client/Texts")

-- Řádky tak, jak je česky složí klient na tabuli: jméno vlevo a číslo vpravo, zde „jméno | číslo“.
local function texts(rows: { Leaderboard.Row }): { string }
	local out = {}
	for rank, r in rows do
		table.insert(out, `{Texts.packs.cs.boardName(rank, r.name)} | {Texts.packs.cs.formatNumber(r.value)}`)
	end
	return out
end

return function(expect: (string, any, any) -> ())
	local entries = {}
	local names = {}
	for i = 1, 15 do
		table.insert(entries, { key = `u{100 + i}`, value = i })
		names[100 + i] = `Hráč{i}`
	end
	local rows = texts(Leaderboard.rows(entries, names))
	expect("žebříček: plná tabule má 10 řádků", #rows, 10)
	expect("žebříček: první a poslední", { rows[1], rows[10] }, { "1. Hráč15 | 15", "10. Hráč6 | 6" })
	expect(
		"žebříček: bez nul, Studia a nesmyslů",
		texts(Leaderboard.rows({
			{ key = "u5", value = 3 },
			{ key = "u6", value = 0 },
			{ key = "u-1", value = 9 },
			{ key = "x", value = 9 },
			{ key = "u7", value = "9" },
		}, { [5] = "Ema" })),
		{ "1. Ema | 3" }
	)
	expect("žebříček: neznámé jméno", texts(Leaderboard.rows({ { key = "u8", value = 2 } }, {})), { "1. Hráč | 2" })
	expect("žebříček: tisíce", { Texts.packs.cs.formatNumber(5), Texts.packs.cs.formatNumber(1240), Texts.packs.cs.formatNumber(1234567) }, {
		"5",
		"1 240",
		"1 234 567",
	})
	expect("žebříček: shoda řadí podle účtu", texts(Leaderboard.rows({ { key = "u9", value = 4 }, { key = "u3", value = 4 } }, {
		[3] = "A",
		[9] = "B",
	})), { "1. A | 4", "2. B | 4" })
	expect("žebříček: klíč", { Leaderboard.keyOf(42), Leaderboard.keyOf(-1), Leaderboard.keyOf(0) }, { "u42", nil, nil })
	expect("žebříček: seznam hráčů bez jazyka", { Leaderboard.WINS, Leaderboard.COINS }, { "🏆", "💰" })
	-- 🪙 písmo Robloxu neumí (ikona-minci): nesmí být v textech ani v názvu sloupce.
	do
		local found = {}
		local function check(where: string, v: any)
			if type(v) == "string" and string.find(v, "🪙", 1, true) then
				table.insert(found, where)
			end
		end
		check("Leaderboard.COINS", Leaderboard.COINS)
		for lang, pack in Texts.packs do
			check(`{lang}.boardMine`, pack.boardMine(5, 120))
			for key, v in pack do
				check(`{lang}.{key}`, v)
			end
		end
		expect("žebříček: bez emoji 🪙", found, {})
	end

	-- Čísla ve zvláštním sloupci zarovnaném doprava, bez „Ty:“ v řádku hráče (ikona-minci).
	do
		local fs = require("@lune/fs")
		local server = fs.readFile("src/server/LeaderboardService.luau")
		local client = fs.readFile("src/client/WorldTexts.luau")
		expect("žebříček: čísla zarovnaná doprava", {
			string.find(server, 'lines(name .. "Cisla", 0.42, Enum.TextXAlignment.Right)', 1, true) ~= nil,
			string.find(client, 'FindFirstChild(label.Name .. "Cisla")', 1, true) ~= nil,
		}, { true, true })
		expect("žebříček: řádek hráče bez oslovení", { Texts.packs.cs.boardMine(5, 1240), Texts.packs.en.boardMine(5, 1240) }, {
			"🏆 5    💰 1 240",
			"🏆 5    💰 1,240",
		})
	end
end
