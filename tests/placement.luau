--!strict
-- Testy rozmístění po klepnutí a nápovědy. Spouští je tests/run.luau.
local Hints = require("../src/shared/Hints")
local Placement = require("../src/shared/Placement")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

return function(expect: (string, any, any) -> ())
	local function keys(set: { [string]: boolean }): { string }
		local out = {}
		for k in set do
			table.insert(out, k)
		end
		table.sort(out)
		return out
	end

	-- Položení lodě u kraje: posune se dovnitř
	local ships, code = Placement.tap({}, 5, 9, false)
	expect("loď na [5,9]", { ships, code }, { { { "5,8", "5,9", "5,10" } }, "placed" })
	expect("další délka 2", Placement.nextLength(ships), 2)

	-- Křížky kolem lodě na [5,5] a [5,6]
	local small = { { "5,5", "5,6" } }
	local want = {}
	for x = 4, 6 do
		for y = 4, 7 do
			if not (x == 5 and (y == 5 or y == 6)) then
				table.insert(want, `{x},{y}`)
			end
		end
	end
	table.sort(want)
	expect("křížky kolem [5,5]–[5,6]", keys(Placement.blocked(small)), want)
	local same, why = Placement.tap(small, 6, 7, true)
	expect("na [6,7] loď nesmí", { #same, why }, { 1, "blocked" })

	-- Zvednutí lodě
	local lifted, how = Placement.tap({ { "5,8", "5,9", "5,10" }, { "1,1", "1,2" } }, 5, 10, false)
	expect("zvednutí lodě", { lifted, how }, { { { "1,1", "1,2" } }, "lifted" })
	expect("po zvednutí chybí trojka", Placement.nextLength(lifted), 3)

	-- Plná flotila a špatné vstupy
	local full = { { "1,1", "1,2", "1,3" }, { "3,1", "3,2" }, { "5,1", "5,2" } }
	expect("plná flotila", select(2, Placement.tap(full, 9, 9, false)), "full")
	expect("plná flotila bez křížků", keys(Placement.blocked(full)), {})
	expect("mimo mřížku", select(2, Placement.tap({}, 11, 1, false)), "bad")
	expect("desetinné číslo", select(2, Placement.tap({}, 2.5, 1, false)), "bad")
	expect("text místo čísla", select(2, Placement.tap({}, "2" :: any, 1, false)), "bad")
	expect("směr není boolean", select(2, Placement.tap({}, 2, 1, 1 :: any)), "bad")

	-- Nápověda
	expect("6 × 5 po sloupci", Hints.sum(6, 5, false), { count = 6, size = 5, byRows = true })
	expect("6 × 5 po řádku", Hints.sum(6, 5, true), { count = 5, size = 6, byRows = false })
	expect("soused [4,6] u [4,7]", Hints.neighbour(4, 7, { "4,6" }), { n = 24, d = 4 })
	expect("soused [4,8] u [4,7]", Hints.neighbour(4, 7, { "4,8" }), { n = 32, d = -4 })
	expect("soused [5,7] u [4,7]", Hints.neighbour(4, 7, { "5,7" }), { n = 35, d = -7 })
	expect("bez souseda", Hints.neighbour(4, 7, { "6,6" }), nil)

	-- Náhled ukazuje přesně to, co položí klepnutí (všech 100 políček, oba směry, různé stavy).
	local states = {
		{},
		{ { "5,5", "5,6", "5,7" } },
		{ { "1,1", "1,2", "1,3" }, { "5,5", "5,6" } },
		{ { "1,1", "1,2", "1,3" }, { "3,1", "3,2" }, { "5,1", "5,2" } },
	}
	local mismatch = {}
	for si, ships in states do
		for row = 1, 10 do
			for col = 1, 10 do
				for _, vertical in { false, true } do
					local preview = Placement.preview(ships, row, col, vertical)
					local after, code = Placement.tap(ships, row, col, vertical)
					local same = if preview == nil
						then code == "lifted" or code == "full"
						elseif preview.ok then code == "placed" and table.concat(after[#after], ";") == table.concat(preview.cells, ";")
						else code == "blocked"
					if not same then
						table.insert(mismatch, `{si}:[{row},{col}] {vertical}`)
					end
				end
			end
		end
	end
	expect("náhled odpovídá položení", mismatch, {})
	expect("náhled mimo mřížku", Placement.preview({}, 0, 3, false), nil)

	-- Přetažení položené lodě (presunuti-lodi)
	for _, c in serde.decode("json", fs.readFile("tests/scenare.json")).presun.pripady do
		local from = { row = c.z[1], col = c.z[2] }
		local to = { row = c.na[1], col = c.na[2] }
		local moved, moveCode = Placement.move(c.lode, from, to, c.svisle)
		expect(`přesun: {c.nazev}`, { moved, moveCode }, { c.vysledek, c.kod })
		local preview = Placement.movePreview(c.lode, from, to, c.svisle)
		if c.kod == "bad" then
			expect(`přesun náhled: {c.nazev}`, preview, nil)
		else
			expect(`přesun náhled: {c.nazev}`, preview and preview.ok, c.kod ~= "blocked")
		end
	end
	expect("přesun: data místo tabulky", { Placement.move({ { "1,1" } }, "1,1", nil, true) }, { { { "1,1" } }, "bad" })
	expect("směr lodě", { Placement.isVertical({ "2,2", "3,2" }), Placement.isVertical({ "2,2", "2,3" }) }, { true, false })
end
