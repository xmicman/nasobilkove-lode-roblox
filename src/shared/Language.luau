--!strict
-- Jazyk hry bez Roblox API: seznam jazyků a výchozí jazyk podle Robloxu a zařízení.
local Language = {}

Language.LIST = { "cs", "en" }

-- Čeština a slovenština → „cs“, jinak „en“. Stačí jeden z jazyků (Roblox, zařízení).
function Language.detect(robloxLocale: string?, systemLocale: string?): string
	for _, locale in { robloxLocale, systemLocale } do
		if type(locale) == "string" then
			local code = string.lower(string.sub(locale, 1, 2))
			if code == "cs" or code == "sk" then
				return "cs"
			end
		end
	end
	return "en"
end

-- Jazyk, který platí: ruční volba („cs“, „en“), jinak zjištěný.
function Language.resolve(choice: string?, robloxLocale: string?, systemLocale: string?): string
	if choice and table.find(Language.LIST, choice) then
		return choice
	end
	return Language.detect(robloxLocale, systemLocale)
end

return Language
