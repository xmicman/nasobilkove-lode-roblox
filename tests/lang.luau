--!strict
-- Jazykové balíčky (src/client/lang): stejné klíče a typy, nic prázdného, anglické případy ze
-- scenare.json (sekce jazyk) a přepínání v Texts. Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local MathUtils = require("../src/shared/MathUtils")
local Texts = require("../src/client/Texts")

type Expect = (string, any, any) -> ()

-- Stejné klíče a typy, rekurzivně. Chyby jako „en.SIGN.free: chybí“.
local function compare(a: any, b: any, path: string, out: { string })
	for key, value in a do
		local other = b[key]
		if other == nil then
			table.insert(out, `{path}.{key}: chybí`)
		elseif type(other) ~= type(value) then
			table.insert(out, `{path}.{key}: {type(value)} × {type(other)}`)
		elseif type(value) == "table" then
			compare(value, other, `{path}.{key}`, out)
		end
	end
end

-- Řetězce: neprázdné a bez „{“ nebo „}“ z nevyplněné šablony.
local function strings(t: any, path: string, out: { string })
	for key, value in t do
		if type(value) == "string" then
			if value == "" or string.find(value, "[{}]") then
				table.insert(out, `{path}.{key}: „{value}“`)
			end
		elseif type(value) == "table" then
			strings(value, `{path}.{key}`, out)
		end
	end
end

-- Volání funkce balíčku se vzorovými argumenty podle jména. Vrací výsledky (řetězce nebo nil).
local SAMPLES = { 0, 1, 2, 5, 21, 100 }
local function call(pack: any, name: string, n: number): { any }
	local f = pack[name]
	if name == "rewards" then
		return {
			f({ coins = n, daily = 0, cards = { { number = 49, rarity = "legendarni" } }, finds = { "zrcadlo" } }),
			f({ coins = 0, cards = { { number = 1, rarity = "bezna" }, { number = 2, rarity = "bezna" } }, finds = {} }),
		}
	elseif name == "whyMissing" then
		return { f(MathUtils.missingReason(13)), f(MathUtils.missingReason(22)) }
	elseif name == "error" then
		local out = {}
		for _, code in { "repeated", "bad_number", "not_your_turn", "blocked", "full", "not_ready" } do
			table.insert(out, f(code, n, "player"))
			table.insert(out, f(code, n, "computer"))
		end
		return out
	elseif name == "rarityReason" or name == "rarityWithPlaces" then
		return { f("legendarni"), f("bezna") }
	elseif name == "cardWhy" then
		return { f(49, 1, "legendarni"), f(24, 4, "bezna") }
	elseif name == "captain" then
		return { f("kosatka"), f("chobotnice") }
	elseif name == "boardRow" then
		return { f(1, "Ema", n), f(10, "", n) }
	elseif name == "confirmBuy" then
		return { f("X", n) }
	elseif name == "equation" then
		return { f(6, 5), f(6, 5, "3") }
	elseif name == "sumLabel" then
		return { f(n, 5, true), f(n, 5, false) }
	elseif name == "daily" then
		return { f(7, 1, 3, false), f(7, 3, 3, true) }
	elseif name == "shot" then
		return { f(true, 24, n, 0), f(false, 24, 0, 1, "player") }
	elseif name == "shotStart" then
		return { f(true, n), f(false, n, "player"), f(false, n, "computer") }
	elseif name == "shotCount" or name == "cardExample" or name == "albumIntro" or name == "neighbour" then
		return { f(n, 3, "player"), f(n, -3) }
	elseif name == "sumTerms" or name == "sumResult" then
		return { f(math.max(n, 1), 4) }
	end
	return { f(n, n, n) }
end

return function(expect: Expect)
	local cs, en = Texts.packs.cs, Texts.packs.en
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).jazyk

	-- Stejné klíče a typy v obou směrech.
	local diff = {}
	compare(cs, en, "en", diff)
	compare(en, cs, "cs", diff)
	expect("jazyk: stejné klíče a typy", diff, {})

	for code, pack in Texts.packs do
		local bad = {}
		strings(pack, code, bad)
		expect(`jazyk {code}: žádný text prázdný ani se šablonou`, bad, {})
		-- Funkce dají neprázdný text bez šablony pro vzorová čísla.
		local broken = {}
		for name, f in pack do
			if type(f) == "function" then
				for _, n in SAMPLES do
					local ok, results = pcall(call, pack, name, n)
					if not ok then
						table.insert(broken, `{name}({n}): {results}`)
						break
					end
					for _, r in results :: { any } do
						if r ~= nil and (type(r) ~= "string" or r == "" or string.find(r, "[{}]")) then
							table.insert(broken, `{name}({n}): „{r}“`)
						end
					end
				end
			end
		end
		expect(`jazyk {code}: funkce vrací text`, broken, {})
		-- Zpráva o výstřelu pro všech 42 čísel bez dvou rovnítek.
		local twice = {}
		for _, n in MathUtils.tableNumbers() do
			for _, text in { pack.shot(true, n, 2, 1), pack.shot(false, n, 0, 0, "player") } do
				local _, count = string.gsub(text, "=", "")
				if count >= 2 then
					table.insert(twice, text)
				end
			end
		end
		expect(`jazyk {code}: 42 zpráv bez dvou rovnítek`, { #MathUtils.tableNumbers(), twice }, { 42, {} })
		expect(`jazyk {code}: názvy jazyků ve svém jazyce`, pack.LANGUAGE_NAMES, { cs = "Čeština", en = "English" })
	end

	-- Anglické případy
	local a = data.anglicky
	for _, c in a.shot do
		expect(`jazyk en: zpráva {c.nazev}`, en.shot(c.vy, c.cislo, c.zasahy, c.potopene, c.soupen), c.text)
	end
	for _, c in a.mimo do
		expect(`jazyk en: mimo tabulku {c.cislo}`, en.whyMissing(MathUtils.missingReason(c.cislo)), c.text)
	end
	for _, c in a.mince do
		expect(`jazyk en: mince {c[1]}`, en.coins(c[1]), c[2])
	end
	for _, c in a.cisla do
		expect(`jazyk en: číslo {c[1]}`, en.formatNumber(c[1]), c[2])
	end
	-- Příklady stejné ve všech jazycích.
	expect("jazyk: příklad stejný", en.cardExample(5, 6), cs.cardExample(5, 6))
	expect("jazyk: rovnice stejná", en.equation(6, 5), cs.equation(6, 5))

	-- Přepínání v Texts
	local heard = {}
	local stop = Texts.onChanged(function(code: string)
		table.insert(heard, code)
	end)
	expect("přepínač: výchozí čeština", Texts.language(), "cs")
	Texts.setLanguage("en")
	expect("přepínač: anglicky", { Texts.language(), Texts.WATER, Texts.coins(2) }, { "en", "Just water.", "2 coins" })
	Texts.setLanguage("de")
	expect("přepínač: neznámý jazyk nic nezmění", Texts.language(), "en")
	Texts.setLanguage("en")
	Texts.setLanguage("cs")
	expect("přepínač: zpět česky", { Texts.language(), Texts.WATER }, { "cs", "Jen voda." })
	expect("přepínač: posluchač jen při změně", heard, { "en", "cs" })
	stop()
	Texts.setLanguage("en")
	expect("přepínač: odebraný posluchač mlčí", heard, { "en", "cs" })
	Texts.setLanguage("cs")
end
