--!strict
-- Rozložení Odejít a Nastavení (src/client/HudLayout, zadání viditelne-odejit) na obrazovkách
-- ze scenare.json (sekce hud). Spouští je tests/run.luau.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Config = require("../src/shared/Config")
local HudLayout = require("../src/client/HudLayout")
local ArrowHead = require("../src/client/ArrowHead")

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
			local barRight = s.lista or w
			local r = HudLayout.desktop(w, top, barRight)
			leave, settings = r.leave, r.settings
			-- Nastavení v řádku lišty u jejího pravého okraje, u stolu i mimo stůl na stejném místě.
			-- Seznam hráčů začíná pod lištou, takže ho Nastavení nepřekryje.
			expect(`hud {name}: Nastavení u pravého okraje lišty`, settings.x + settings.w, barRight - HudLayout.MARGIN)
			expect(`hud {name}: Nastavení v řádku lišty`, settings.y >= 0 and settings.y + settings.h <= top, true)
			expect(`hud {name}: Nastavení mimo tlačítka Robloxu vpravo`, settings.x + settings.w <= barRight, true)
			local off = HudLayout.offTable(w, h, false, pad, top, barRight)
			expect(`hud {name}: Nastavení mimo stůl na stejném místě`, { off.x, off.y + top }, { settings.x, settings.y })
		end
		expect(`hud {name}: Nastavení je čtverec`, settings.w, settings.h)
		for label, b in { Odejit = leave, Nastaveni = settings } do
			expect(`hud {name}: {label} aspoň {rules.nejmensi} bodů`, math.min(b.w, b.h) >= rules.nejmensi, true)
			-- Na počítači je Nastavení v řádku lišty, ostatní pod lištou.
			local below = s.telefon or label == "Odejit"
			expect(`hud {name}: {label} na obrazovce`, (not below or b.y >= top) and b.y >= 0 and b.x >= 0 and b.x + b.w <= w and b.y + b.h <= screenH, true)
			local low = b.y + b.h > screenH * (1 - rules.rohVyska)
			local side = b.x < w * rules.rohSirka or b.x + b.w > w * (1 - rules.rohSirka)
			expect(`hud {name}: {label} mimo dolní roh`, low and side, false)
		end
		expect(`hud {name}: Odejít a Nastavení nejsou vedle sebe`, HudLayout.gap(leave, settings) >= rules.mezera, true)
		expect(`hud {name}: Odejít vlevo, Nastavení vpravo`, leave.x < settings.x, true)
	end

	-- Hrot šipky na tlačítku Otočit: „>“, ne křížek. Roblox otáčí čárku kolem jejího středu,
	-- jeden konec každé čárky musí ležet ve špičce, druhé konce vlevo nad a pod ní.
	do
		local tipX, tipY, length = 0.6, 0.19, 0.2
		local ends = {}
		for _, bar in ArrowHead.bars(tipX, tipY, length) do
			local a = math.rad(bar.rotation)
			local dx, dy = length / 2 * math.cos(a), length / 2 * math.sin(a)
			local near = { bar.x + dx, bar.y + dy }
			local far = { bar.x - dx, bar.y - dy }
			table.insert(ends, {
				tip = math.abs(near[1] - tipX) < 1e-9 and math.abs(near[2] - tipY) < 1e-9,
				left = far[1] < tipX - 0.1,
				side = if far[2] < tipY then "nad" else "pod",
			})
		end
		expect("hrot šipky: dvě čárky se potkají ve špičce a tvoří >", ends, {
			{ tip = true, left = true, side = "nad" },
			{ tip = true, left = true, side = "pod" },
		})
	end
end
