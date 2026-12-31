--!strict
-- Odznaky objevů (FindBadges). Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local FindBadges = require("../src/shared/FindBadges")
local Rewards = require("../src/shared/Rewards")

return function(expect: (string, any, any) -> ())
	local data = serde.decode("json", fs.readFile("tests/scenare.json"))
	for _, c in data.odznaky.konec do
		expect(`odznaky: {c.nazev}`, FindBadges.list(c.objevy), c.odznaky)
	end

	-- Každý objev má odznak, barvy i značky se neopakují.
	local colors, marks = {}, {}
	for _, id in FindBadges.ORDER do
		local badge = FindBadges.BADGES[id]
		expect(`odznaky: {id} má odznak`, badge ~= nil, true)
		if badge then
			local key = table.concat(badge.color, ",")
			expect(`odznaky: {id} vlastní barva`, colors[key], nil)
			expect(`odznaky: {id} vlastní značka`, marks[badge.mark], nil)
			colors[key] = true
			marks[badge.mark] = true
		end
	end
	expect("odznaky: šest odznaků", #FindBadges.ORDER, 6)
	local locked = table.concat(FindBadges.LOCKED.color, ",")
	expect("odznaky: šedý se nepodobá žádnému", colors[locked], nil)

	-- Objevy z výstřelů 36, 2 a 24 (zasáhne dvě lodě) mají všechny odznak.
	for _, id in Rewards.finds(36, {}, {}) do
		expect(`odznaky: objev {id} z 36 v pořadí`, table.find(FindBadges.ORDER, id) ~= nil, true)
	end
	for _, id in Rewards.finds(24, { "4,6", "6,4" }, { "6,5" }) do
		expect(`odznaky: objev {id} z 24 v pořadí`, table.find(FindBadges.ORDER, id) ~= nil, true)
	end
	expect("odznaky: nezískaný je šedý", FindBadges.badge("zrcadlo", false), FindBadges.LOCKED)
	expect("odznaky: získaný má svůj", FindBadges.badge("zrcadlo", true), FindBadges.BADGES.zrcadlo)
end
