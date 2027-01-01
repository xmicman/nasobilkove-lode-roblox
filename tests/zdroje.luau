--!strict
-- Kontrola zdrojů: písmo s českými písmeny a obsah, který funguje i ve webové verzi.
-- Spouští je tests/run.luau.
local fs = require("@lune/fs")
local Config = require("../src/shared/Config")

local function files(dir: string, out: { string })
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			files(path, out)
		elseif string.match(name, "%.luau$") then
			table.insert(out, path)
		end
	end
	return out
end

return function(expect: (string, any, any) -> ())
	local fredoka, local_content = {}, {}
	for _, path in files("src", {}) do
		local source = fs.readFile(path)
		if string.find(source, "FredokaOne", 1, true) then
			table.insert(fredoka, path)
		end
		-- rbxasset:// jsou soubory nainstalované aplikace. Výjimka: rodiny písem, ty stahuje Roblox.
		for found in string.gmatch(source, "rbxasset://[%w_/%.%-]+") do
			if not string.match(found, "^rbxasset://fonts/families/") then
				table.insert(local_content, `{path}: {found}`)
			end
		end
	end
	expect("zdroje: bez písma FredokaOne", fredoka, {})
	expect("zdroje: bez souborů aplikace", local_content, {})
	local cfg = Config :: any
	for _, name in { "fire", "smoke", "sparks" } do
		local id = cfg.PARTICLES and cfg.PARTICLES[name]
		expect(`zdroje: textura {name} z obsahu Robloxu`, type(id) == "string" and string.match(id, "^rbxassetid://%d+$") ~= nil, true)
	end
	for name, sound in cfg.SOUNDS do
		expect(`zdroje: zvuk {name} prázdný nebo z obsahu Robloxu`, sound.id == "" or string.match(sound.id, "^rbxassetid://%d+$") ~= nil, true)
	end

	-- Plná zátoka: stav partie jde jen hráči u stolu (FireClient), nikdy všem (cizí stoly nezatěžují).
	local broadcast, sends = {}, 0
	for _, path in files("src/server", {}) do
		local source = fs.readFile(path)
		if string.find(source, "FireAllClients", 1, true) then
			table.insert(broadcast, path)
		end
		for call in string.gmatch(source, "stateEvent:(%a+)") do
			if call == "FireClient" then
				sends += 1
			else
				table.insert(broadcast, `{path}: stateEvent:{call}`)
			end
		end
	end
	expect("zdroje: stav partie jen přes FireClient", { sends > 0, broadcast }, { true, {} })
end
