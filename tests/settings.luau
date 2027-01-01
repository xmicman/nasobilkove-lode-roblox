--!strict
-- Testy nastavení hráče (Progress a SettingsSync). Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local Progress = require("../src/shared/Progress")
local SettingsSync = require("../src/shared/SettingsSync")
local Language = require("../src/shared/Language")

return function(expect: (string, any, any) -> ())
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).nastaveni

	expect("nastavení: výchozí v Config", Config.SETTINGS_DEFAULT, data.vychozi)
	expect("nastavení: výchozí v Progress", Progress.defaultSettings(), data.vychozi)
	expect("nastavení: nový hráč", Progress.summary(Progress.new(), 1).settings, data.vychozi)
	expect("nastavení: bez zvuku", Progress.defaultSettings().sound, nil)

	for _, c in data.overeni do
		expect(`nastavení ověření: {c.nazev}`, Progress.settings(c.data), c.vysledek)
	end
	expect("nastavení ověření: nil", Progress.settings(nil), nil)

	for _, c in data.ulozene do
		local p = Progress.sanitize(c.data)
		local summary = Progress.summary(p, 1)
		expect(`nastavení uložené: {c.nazev}`, { summary.settings, summary.coins }, { c.nastaveni, c.mince })
	end

	for _, c in data.slouceni do
		local delta = Progress.new()
		delta.coins = c.zmeny.coins or 0
		delta.settings = Progress.settings(c.zmeny.settings)
		local merged = Progress.merge(Progress.sanitize(c.ulozeno), delta)
		expect(`nastavení sloučení: {c.nazev}`, Progress.summary(merged, 1).settings, c.nastaveni)
	end

	-- Odesílání: po každém klepnutí a pak v čase, který řekne wait.
	for _, c in data.klepnuti do
		local sync = SettingsSync.new()
		local sent = {}
		local function flush(now: number)
			local s = SettingsSync.due(sync, now)
			if s then
				table.insert(sent, { now, s })
			end
		end
		for i, tap in c.klepnuti do
			local now = tap[1]
			-- Čekající odeslání, které mělo proběhnout před tímto klepnutím.
			local w = SettingsSync.wait(sync, now)
			if w and w <= 0 then
				flush(now)
			end
			SettingsSync.change(sync, tap[2], tap[3])
			flush(now)
			local nextWait = SettingsSync.wait(sync, now)
			local due = if nextWait then now + nextWait else nil
			local nextTap = c.klepnuti[i + 1]
			if due and (not nextTap or due < nextTap[1]) then
				flush(due)
			end
		end
		expect(`nastavení odeslání: {c.nazev}`, sent, c.odeslano)
		expect(`nastavení odeslání: {c.nazev}, nic nečeká`, SettingsSync.wait(sync, 100), nil)
	end

	-- Jazyk
	local lang = serde.decode("json", fs.readFile("tests/scenare.json")).jazyk
	for _, c in lang.detect do
		expect(`jazyk detect: {c.nazev}`, Language.detect(c.roblox, c.system), c.jazyk)
	end
	for _, c in lang.resolve do
		expect(`jazyk resolve: {c.nazev}`, Language.resolve(c.volba, c.roblox, c.system), c.jazyk)
	end
	for _, c in lang.overeni do
		expect(`jazyk ověření: {c.nazev}`, Progress.settings(c.data), c.vysledek)
	end
	for _, c in lang.ulozene do
		expect(`jazyk uložení: {c.nazev}`, Progress.summary(Progress.sanitize(c.data), 1).settings, c.nastaveni)
	end
	do
		local sync = SettingsSync.new()
		SettingsSync.change(sync, "language", "en")
		expect("jazyk odeslání: volba se pošle", SettingsSync.due(sync, 0), { effects = "all", view = "grid", language = "en", music = "on" })
		local old = SettingsSync.new()
		SettingsSync.received(old, { effects = "fewer", view = "grid" } :: any, true)
		expect("jazyk převzetí: starší bez jazyka", old.current.language, "auto")
	end

	-- Převzetí uloženého nastavení ze serveru
	do
		local sync = SettingsSync.new()
		local fewer = { effects = "fewer", view = "table", language = "auto", music = "on" }
		expect("převzetí: nenačtený postup ne", SettingsSync.received(sync, fewer, false), false)
		expect("převzetí: načtený ano", { SettingsSync.received(sync, fewer, true), sync.current }, { true, fewer })
		expect("převzetí: jen jednou", SettingsSync.received(sync, { effects = "all", view = "grid", language = "auto" }, true), false)
		local changed = SettingsSync.new()
		SettingsSync.change(changed, "effects", "fewer")
		expect(
			"převzetí: hráč už změnil",
			{ SettingsSync.received(changed, { effects = "all", view = "table", language = "auto" }, true), changed.current },
			{ false, { effects = "fewer", view = "grid", language = "auto", music = "on" } }
		)
	end
end
