--!strict
-- Nabídka barev moře v albu: co u každé barvy hráč vidí a co může udělat. Jen ze souhrnu
-- postupu od serveru, nic nemění; nákup i volbu ověří server. Bez Roblox API, testuje se v Lune.
-- Ve hře přes ReplicatedStorage, v Lune (testy) přes cesty v projektu.
local Config, Texts
if script then
	local Shared = (game :: any):GetService("ReplicatedStorage"):WaitForChild("Shared")
	Config = require(Shared:WaitForChild("Config")) :: any
	Texts = require((script :: any).Parent.Texts) :: any
else
	Config = require("../shared/Config") :: any
	Texts = require("./Texts") :: any
end

local ColorShop = {}

export type Card = {
	id: string,
	name: string,
	price: number,
	priceText: string, -- cena, „Zdarma“, nebo „Koupeno“
	action: string, -- "buy", "use", nebo "using"
	buttonText: string,
	enabled: boolean,
	note: string, -- pod tlačítkem: kolik mincí chybí, jinak ""
}

-- Karty barev v pořadí nabídky. summary: souhrn postupu (nil = ještě nepřišel).
function ColorShop.cards(summary: any): { Card }
	local coins = if summary and type(summary.coins) == "number" then summary.coins else 0
	local owned: { [string]: boolean } = { modre = true }
	for _, id in (if summary and type(summary.colors) == "table" then summary.colors else {}) do
		owned[id] = true
	end
	local chosen = if summary and type(summary.color) == "string" then summary.color else "modre"
	local out = {}
	for _, c in Config.SEA_COLORS do
		local card: Card = {
			id = c.id,
			name = Texts.COLOR_NAMES[c.id] or c.id,
			price = c.price,
			priceText = if c.price == 0 then Texts.FREE elseif owned[c.id] then Texts.OWNED else Texts.coins(c.price),
			action = "buy",
			buttonText = Texts.BUY,
			enabled = false,
			note = "",
		}
		if chosen == c.id then
			card.action, card.buttonText = "using", Texts.USING
		elseif owned[c.id] then
			card.action, card.buttonText, card.enabled = "use", Texts.USE, summary ~= nil
		else
			card.enabled = summary ~= nil and coins >= c.price
			if summary ~= nil and not card.enabled then
				card.note = Texts.missing(c.price - coins)
			end
		end
		table.insert(out, card)
	end
	return out
end

-- Otázka před nákupem.
function ColorShop.confirmText(card: Card): string
	return Texts.confirmBuy(card.name, card.price)
end

return ColorShop
