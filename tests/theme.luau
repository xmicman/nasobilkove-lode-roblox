--!strict
-- Vzhled rozhraní (zadání vzhled-ui): barvy UI jsou jen v UiTheme.
-- Povolené výjimky: moře, lodě, efekty a odznaky mají vlastní barvy.
local fs = require("@lune/fs")

local ALLOWED = {
	["UiTheme.luau"] = true,
	["SeaSurface.luau"] = true,
	["Board3D.luau"] = true,
	["ShotFx.luau"] = true,
	["EnvironmentController.luau"] = true,
	["BadgeView.luau"] = true,
	["BoardFlat.luau"] = true, -- jen barvy moře a lodí
	["ShipIcon.luau"] = true, -- jen barvy lodě
}

return function(expect: (string, any, any) -> ())
	local found: { string } = {}
	for _, file in fs.readDir("src/client") do
		if not ALLOWED[file] and string.match(file, "%.luau$") then
			local source = fs.readFile(`src/client/{file}`)
			local n = 0
			for line in string.gmatch(source .. "\n", "([^\n]*)\n") do
				n += 1
				if string.find(line, "Color3.", 1, true) and not string.match(line, "^%s*%-%-") then
					table.insert(found, `{file}:{n}`)
				end
			end
		end
	end
	table.sort(found)
	expect("barvy rozhraní jen v UiTheme", found, {})

	-- Šest druhů tlačítek, každý se dvěma barvami (nahoře a dole).
	local theme = fs.readFile("src/client/UiTheme.luau")
	local kinds = {}
	for name, a, b in string.gmatch(theme, "\n\t(%w+) = { hex%(\"(%x+)\"%), hex%(\"(%x+)\"%) }") do
		kinds[name] = { a, b }
	end
	expect("druhy tlačítek", kinds, {
		main = { "a4ec4e", "5fc52e" },
		helper = { "6cc4ff", "2f8fe0" },
		exit = { "f2675f", "c93a3a" },
		idle = { "727a8c", "4a5164" },
		off = { "5a6070", "434857" },
		coin = { "ffd84a", "f5a51d" },
	})
end
