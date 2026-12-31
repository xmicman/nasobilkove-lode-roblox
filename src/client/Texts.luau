--!strict
-- Vstup ke všem textům pro hráče. Texty jsou v jazykových balíčcích lang/cs a lang/en se stejnými
-- klíči, Texts.X vrátí X z platného jazyka. Moduly si texty neukládají: statické popisky obnoví
-- po Texts.onChanged. Bez Roblox API, testuje se v Lune.
local cs, en
if script then
	cs = require((script :: any).Parent.lang.cs) :: any
	en = require((script :: any).Parent.lang.en) :: any
else
	cs = require("./lang/cs") :: any
	en = require("./lang/en") :: any
end

local packs: { [string]: any } = { cs = cs, en = en }
local current = "cs"
local listeners: { (string) -> () } = {}

local Texts = {}
Texts.packs = packs

-- Přepne jazyk („cs“, „en“). Při změně zavolá posluchače. Neznámý jazyk se nezmění.
function Texts.setLanguage(code: string)
	if not packs[code] or code == current then
		return
	end
	current = code
	for _, listener in listeners do
		listener(code)
	end
end

function Texts.language(): string
	return current
end

-- Posluchač změny jazyka; vrátí funkci, která ho zase odebere.
function Texts.onChanged(listener: (string) -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local i = table.find(listeners, listener)
		if i then
			table.remove(listeners, i)
		end
	end
end

setmetatable(Texts, {
	__index = function(_, key)
		return packs[current][key]
	end,
})

return (Texts :: any)
