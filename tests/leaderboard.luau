--!strict
-- Řádky žebříčku. Spouští je tests/run.luau.
local Leaderboard = require("../src/shared/Leaderboard")

return function(expect: (string, any, any) -> ())
	local entries = {}
	local names = {}
	for i = 1, 15 do
		table.insert(entries, { key = `u{100 + i}`, value = i })
		names[100 + i] = `Hráč{i}`
	end
	local rows = Leaderboard.rows(entries, names)
	expect("žebříček: plná tabule má 10 řádků", #rows, 10)
	expect("žebříček: první a poslední", { rows[1], rows[10] }, { "1. Hráč15  15", "10. Hráč6  6" })
	expect(
		"žebříček: bez nul, Studia a nesmyslů",
		Leaderboard.rows({
			{ key = "u5", value = 3 },
			{ key = "u6", value = 0 },
			{ key = "u-1", value = 9 },
			{ key = "x", value = 9 },
			{ key = "u7", value = "9" },
		}, { [5] = "Ema" }),
		{ "1. Ema  3" }
	)
	expect("žebříček: neznámé jméno", Leaderboard.rows({ { key = "u8", value = 2 } }, {}), { "1. Hráč  2" })
	expect("žebříček: tisíce", { Leaderboard.format(5), Leaderboard.format(1240), Leaderboard.format(1234567) }, {
		"5",
		"1 240",
		"1 234 567",
	})
	expect("žebříček: shoda řadí podle účtu", Leaderboard.rows({ { key = "u9", value = 4 }, { key = "u3", value = 4 } }, {
		[3] = "A",
		[9] = "B",
	}), { "1. A  4", "2. B  4" })
	expect("žebříček: klíč", { Leaderboard.keyOf(42), Leaderboard.keyOf(-1), Leaderboard.keyOf(0) }, { "u42", nil, nil })
	expect("žebříček: sloupce", { Leaderboard.column(nil), Leaderboard.column({}), Leaderboard.column({ "1. A  4" }) }, {
		Leaderboard.LOADING,
		Leaderboard.NOBODY,
		"1. A  4",
	})
end
