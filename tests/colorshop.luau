--!strict
-- Nabídka barev v albu (ColorShop). Spouští je tests/run.luau.
local ColorShop = require("../src/client/ColorShop")

return function(expect: (string, any, any) -> ())
	local function view(summary: any): { string }
		local out = {}
		for _, c in ColorShop.cards(summary) do
			local note = if c.note ~= "" then ` · {c.note}` else ""
			table.insert(out, `{c.name}: {c.priceText} · {c.buttonText}{if c.enabled or c.action == "using" then "" else " (neaktivní)"}{note}`)
		end
		return out
	end
	expect("barvy: nový hráč", view({ coins = 0, colors = { "modre" }, color = "modre" }), {
		"Modré moře: Zdarma · Používáš",
		"Bonbony: 200 mincí · Koupit (neaktivní) · Ještě 200 mincí.",
		"Korálový útes: 600 mincí · Koupit (neaktivní) · Ještě 600 mincí.",
		"Perleť: 1500 mincí · Koupit (neaktivní) · Ještě 1500 mincí.",
	})
	expect("barvy: chybí 50 na Perleť", view({ coins = 1450, colors = { "modre" }, color = "modre" })[4], "Perleť: 1500 mincí · Koupit (neaktivní) · Ještě 50 mincí.")
	expect("barvy: chybí 1", view({ coins = 199, colors = { "modre" }, color = "modre" })[2], "Bonbony: 200 mincí · Koupit (neaktivní) · Ještě 1 mince.")
	expect("barvy: koupené Bonbony", view({ coins = 50, colors = { "modre", "bonbony" }, color = "bonbony" }), {
		"Modré moře: Zdarma · Použít",
		"Bonbony: Koupeno · Používáš",
		"Korálový útes: 600 mincí · Koupit (neaktivní) · Ještě 550 mincí.",
		"Perleť: 1500 mincí · Koupit (neaktivní) · Ještě 1450 mincí.",
	})
	expect("barvy: dost na Korálový útes", view({ coins = 700, colors = { "modre" }, color = "modre" })[3], "Korálový útes: 600 mincí · Koupit")
	expect("barvy: bez souhrnu nic nejde", view(nil)[2], "Bonbony: 200 mincí · Koupit (neaktivní)")
	expect("barvy: otázka", ColorShop.confirmText(ColorShop.cards({ coins = 700, colors = {}, color = "modre" })[3]), "Koupit Korálový útes za 600 mincí?")
end
