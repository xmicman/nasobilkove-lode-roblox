--!strict
-- Odesílání nastavení serveru: změna platí u klienta hned, serveru jde celé nastavení
-- nejvýš jednou za Config.SETTINGS_COOLDOWN. Rychlé přepínání tak skončí uloženým konečným stavem.
local Config = require("./Config")

local SettingsSync = {}

export type Settings = { effects: string, view: string, language: string, music: string }

export type Sync = {
	current: Settings, -- co platí u klienta
	changed: boolean, -- hráč už sám něco změnil (uložené ze serveru se pak nepřebírá)
	adopted: boolean, -- nastavení z načteného postupu už je převzaté
	pending: boolean, -- změna čeká na odeslání
	lastSent: number,
}

function SettingsSync.new(): Sync
	local d = Config.SETTINGS_DEFAULT
	return {
		current = { effects = d.effects, view = d.view, language = d.language, music = d.music },
		changed = false,
		adopted = false,
		pending = false,
		lastSent = -math.huge,
	}
end

-- Souhrn ze serveru. Vrátí true, když se má nastavení použít (převzaté z načteného postupu).
function SettingsSync.received(sync: Sync, settings: Settings?, loaded: boolean?): boolean
	if sync.adopted or sync.changed or not loaded or type(settings) ~= "table" then
		return false
	end
	sync.adopted = true
	sync.current = {
		effects = settings.effects,
		view = settings.view,
		language = settings.language or "auto",
		music = settings.music or "on",
	}
	return true
end

-- Hráč změnil jednu volbu.
function SettingsSync.change(sync: Sync, key: string, value: any)
	local next = table.clone(sync.current)
	;(next :: any)[key] = value
	sync.current = next
	sync.changed = true
	sync.pending = true
end

-- Co poslat serveru v čase now: nastavení, nebo nil (nic, nebo ještě neuplynul interval).
function SettingsSync.due(sync: Sync, now: number): Settings?
	if not sync.pending or now - sync.lastSent < Config.SETTINGS_COOLDOWN then
		return nil
	end
	sync.pending = false
	sync.lastSent = now
	return table.clone(sync.current)
end

-- Za kolik sekund od now se má zkusit due znovu (nil: nic nečeká).
function SettingsSync.wait(sync: Sync, now: number): number?
	if not sync.pending then
		return nil
	end
	return math.max(0, sync.lastSent + Config.SETTINGS_COOLDOWN - now)
end

return SettingsSync
