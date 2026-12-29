--!strict
-- Všechna čísla, která se můžou ladit, jsou jen tady.
return table.freeze({
	GRID_SIZE = 10,
	SHIP_LENGTHS = { 3, 2, 2 },
	PLACING_SECONDS = 90,
	HIT_COINS = 10,
	WIN_COINS = 50,
	DAILY_COINS = 100,
	DAILY_SHOTS = 3,
	WEEK_COINS = 300,
	-- Denní úkol: pořadí řad násobilky, den = počet dnů od 1. 1. 1970 v UTC.
	DAILY_ROWS = { 2, 5, 3, 4, 6, 9, 7, 8 },
	TABLES = {
		{ id = "lehky", name = "Lehký stůl", coins = 1, showNumbers = true, showSum = true },
		{ id = "stredni", name = "Střední stůl", coins = 2, showNumbers = false, showSum = true },
		{ id = "tezky", name = "Těžký stůl", coins = 3, showNumbers = false, showSum = false },
	},
})
