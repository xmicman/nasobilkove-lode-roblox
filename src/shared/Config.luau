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
	-- Stůl ve světě. Délky ve studech vůči středu stolu na podlaze (pivot modelu GameTable).
	-- Hráč na straně 1 sedí u kladné osy Z, na straně 2 u záporné (stůl otočený o 180°).
	TABLE_SPOT = { 0, -20 }, -- x, z, kam se postaví stůl, když ve Workspace žádný není
	CHAIR_DISTANCE = 8.8, -- jak daleko od středu stolu stojí židle
	SEAT_HEIGHT = 1.8, -- střed neviditelného sedadla nad podlahou židle
	CELL_STEP = 0.55, -- vzdálenost sousedních políček
	BOARD_LEFT = -3.025, -- x sloupce s čísly řádků u strany 1 (deska je souměrná, strana 2 je má o 11 kroků dál)
	BOARD_TOP = { -6.625, 0.575 }, -- z řádku s čísly sloupců na desce 1 a 2 u strany 1
	PLATE_TOP = 3.112, -- výška horní plochy desky s mřížkou
	CAMERA_OFFSET = { 0, 11.5, 5.5 }, -- kamera u sedícího hráče na straně 1
	CAMERA_TARGET = { 0, 3.1, -3 }, -- kam se kamera dívá (střed moře soupeře)
	CAMERA_SECONDS = 0.6, -- délka plynulého přesunu kamery
	CAMERA_BEHIND = 10, -- návrat kamery: kolik za záda postavy
	CAMERA_ABOVE = 4, -- návrat kamery: kolik nad postavu
	BAND_WIDTH = 0.9, -- šířka pruhu jako díl políčka
	BAND_HEIGHT = 0.01, -- tloušťka pruhu nad deskou
	MARKER_LIFT = 0.015, -- o kolik je značka nad deskou
	PICK_LIFT = 0.15, -- rovina pro klepnutí nad deskou jako díl políčka (vrchlík koule)
	DIM_TRANSPARENCY = 0.6, -- políčka mimo zamířený obdélník
	PHONE_SHORT_SIDE = 500, -- kratší strana obrazovky telefonu je pod touto hodnotou
	FLAT_PADDING = 4, -- okraj ploché mřížky v bodech
	TABLES = {
		{ id = "lehky", name = "Lehký stůl", coins = 1, showNumbers = true, showSum = true },
		{ id = "stredni", name = "Střední stůl", coins = 2, showNumbers = false, showSum = true },
		{ id = "tezky", name = "Těžký stůl", coins = 3, showNumbers = false, showSum = false },
	},
})
