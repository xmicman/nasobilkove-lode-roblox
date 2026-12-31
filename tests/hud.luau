--!strict
-- Rozložení Odejít a Nastavení (src/client/HudLayout, zadání viditelne-odejit) na obrazovkách
-- ze scenare.json (sekce hud). Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local HudLayout = require("../src/client/HudLayout")

type Rect = HudLayout.Rect

return function(expect: (string, any, any) -> ())
	local data = serde.decode("json", fs.readFile("tests/scenare.json")).hud
	local rules = data.pravidla
	local pad = Config.FLAT_PADDING
	local MIN_PANEL_SIDE = 300 -- jako BoardFlat

	for _, s in data.obrazovky do
		local name = s.nazev
		local w, screenH, top = s.w, s.h, s.top
		local h = screenH - top
		local leave: Rect, settings: Rect
		if s.telefon then
			local r = HudLayout.phone({ w = w, h = h, top = top, pad = pad, minPanelSide = MIN_PANEL_SIDE, need = s.need })
			leave, settings = r.leave, r.settings
			-- Mřížka stejně velká jako s řádkem dole (dřívější výpočet v BoardFlat).
			local old = if w >= h
				then math.min(h - 2 * pad, w - MIN_PANEL_SIDE - 3 * pad)
				else math.min(w - 2 * pad, h - s.need - HudLayout.PHONE_ROW - 4 * pad)
			expect(`hud {name}: mřížka stejně velká`, r.board.w, old)
			for _, b in { leave, settings } do
				expect(`hud {name}: tlačítko mimo mřížku`, HudLayout.overlaps(b, r.board), false)
				expect(`hud {name}: tlačítko mimo panel`, HudLayout.overlaps(b, r.panel), false)
			end
			expect(`hud {name}: panel na obrazovce`, r.panel.y + r.panel.h <= screenH and r.panel.h > 0, true)
			if w >= h then
				expect(`hud {name}: panel stejně vysoký`, r.panel.h, h - 3 * pad - HudLayout.PHONE_ROW)
			end
			-- Mimo stůl na stejném místě (v ScreenGui pod lištou).
			local off = HudLayout.offTable(w, h, true, pad)
			expect(`hud {name}: Nastavení mimo stůl na stejném místě`, { off.x, off.y + top }, { settings.x, settings.y })
		else
			local r = HudLayout.desktop(w, top)
			leave, settings = r.leave, r.settings
			-- U stolu v rohu (seznam hráčů je skrytý), mimo stůl ve stejné výšce vlevo od seznamu.
			expect(`hud {name}: Nastavení u stolu v rohu`, settings.x + settings.w, w - HudLayout.MARGIN)
			local off = HudLayout.offTable(w, h, false, pad)
			expect(`hud {name}: Nastavení mimo stůl ve stejné výšce`, off.y + top, settings.y)
			expect(`hud {name}: Nastavení mimo stůl vlevo od seznamu hráčů`, off.x + off.w <= w - HudLayout.PLAYER_LIST_W, true)
		end
		expect(`hud {name}: Nastavení je čtverec`, settings.w, settings.h)
		for label, b in { Odejit = leave, Nastaveni = settings } do
			expect(`hud {name}: {label} aspoň {rules.nejmensi} bodů`, math.min(b.w, b.h) >= rules.nejmensi, true)
			expect(`hud {name}: {label} pod lištou a na obrazovce`, b.y >= top and b.x >= 0 and b.x + b.w <= w and b.y + b.h <= screenH, true)
			local low = b.y + b.h > screenH * (1 - rules.rohVyska)
			local side = b.x < w * rules.rohSirka or b.x + b.w > w * (1 - rules.rohSirka)
			expect(`hud {name}: {label} mimo dolní roh`, low and side, false)
		end
		expect(`hud {name}: Odejít a Nastavení nejsou vedle sebe`, HudLayout.gap(leave, settings) >= rules.mezera, true)
		expect(`hud {name}: Odejít vlevo, Nastavení vpravo`, leave.x < settings.x, true)
	end
end
