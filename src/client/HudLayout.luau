--!strict
-- Kde leží tlačítka Odejít a Nastavení a na telefonu i mřížka a panel (zadání viditelne-odejit).
-- Čistý výpočet bez Roblox API, testuje ho tests/hud.luau. Souřadnice jsou body v ScreenGui
-- stolu (BoardFlat): top je spodní okraj lišty Robloxu, plocha pod ní má výšku h.
local HudLayout = {}

export type Rect = { x: number, y: number, w: number, h: number }

-- Rozměry v bodech (vzhled, ne herní pravidla).
HudLayout.MARGIN = 16 -- počítač a tablet: okraj od kraje obrazovky
HudLayout.TOP_GAP = 8 -- mezera pod lištou Robloxu
HudLayout.LEAVE_W = 170 -- počítač: Odejít s ikonou a nápisem
HudLayout.BUTTON_H = 56 -- počítač: výška Odejít a strana Nastavení
HudLayout.PHONE_ROW = 44 -- telefon: výška řádku s Odejít a Nastavením (dotyková plocha)
HudLayout.LEAVE_PHONE = 140 -- telefon: nejširší Odejít
HudLayout.SETTINGS = 44 -- počítač a tablet: Nastavení v řádku lišty Robloxu

export type Desktop = { leave: Rect, settings: Rect }

-- Počítač a tablet (rozložení pro počítač): Odejít vlevo pod lištou, Nastavení vpravo v řádku lišty
-- Robloxu (tabule-v-zatoce). Seznam hráčů začíná pod lištou, takže Nastavení nikdy nepřekryje.
-- top: výška lišty (lišta leží od 0 do top), barRight: pravý okraj volné části lišty
-- (GuiService.TopbarInset.Max.X, nil = šířka obrazovky). Bez lišty je Nastavení v pravém horním rohu.
function HudLayout.desktop(w: number, top: number, barRight: number?): Desktop
	local y = top + HudLayout.TOP_GAP
	local size = HudLayout.SETTINGS
	local right = barRight or w
	local settings = if top >= size
		then { x = right - HudLayout.MARGIN - size, y = math.floor((top - size) / 2), w = size, h = size }
		else { x = w - HudLayout.MARGIN - size, y = y, w = size, h = size }
	return {
		leave = { x = HudLayout.MARGIN, y = y, w = HudLayout.LEAVE_W, h = HudLayout.BUTTON_H },
		settings = settings,
	}
end

export type PhoneInput = {
	w: number,
	h: number,
	top: number,
	pad: number, -- okraj mřížky a panelu (Config.FLAT_PADDING)
	minPanelSide: number, -- na šířku: nejužší panel vpravo
	need: number, -- na výšku: kolik panel potřebuje pod mřížkou (příklady, info, akce)
}
export type Phone = { board: Rect, panel: Rect, row: Rect, leave: Rect, settings: Rect }

-- Řádek s Odejít vlevo a Nastavením vpravo.
local function row(x: number, y: number, width: number): (Rect, Rect, Rect)
	local h = HudLayout.PHONE_ROW
	local leaveW = math.min(HudLayout.LEAVE_PHONE, math.max(h, width - 2 * h - 88))
	return { x = x, y = y, w = width, h = h },
		{ x = x, y = y, w = leaveW, h = h },
		{ x = x + width - h, y = y, w = h, h = h }
end

-- Telefon: řádek s Odejít a Nastavením nahoře (na šířku nad panelem, na výšku nad mřížkou).
-- Mřížka i panel mají stejnou velikost jako s řádkem dole.
function HudLayout.phone(input: PhoneInput): Phone
	local w, h, top, pad = input.w, input.h, input.top, input.pad
	local rowH = HudLayout.PHONE_ROW
	if w >= h then
		local side = math.min(h - 2 * pad, w - input.minPanelSide - 3 * pad)
		local x = pad + side + pad
		local pw = w - x - pad
		local line, leave, settings = row(x, top + pad, pw)
		local panelY = top + pad + rowH + pad
		return {
			board = { x = pad, y = top + pad, w = side, h = side },
			panel = { x = x, y = panelY, w = pw, h = h - 3 * pad - rowH },
			row = line,
			leave = leave,
			settings = settings,
		}
	end
	local side = math.min(w - 2 * pad, h - input.need - rowH - 4 * pad)
	local line, leave, settings = row(pad, top + pad, w - 2 * pad)
	local boardY = top + pad + rowH + pad
	local panelY = boardY + side + pad
	return {
		board = { x = (w - side) / 2, y = boardY, w = side, h = side },
		panel = { x = pad, y = panelY, w = w - 2 * pad, h = top + h - panelY - pad },
		row = line,
		leave = leave,
		settings = settings,
	}
end

-- Mimo stůl na stejném místě jako u stolu. Souřadnice jsou v ScreenGui alba, které leží pod lištou:
-- na počítači je proto y záporné (tlačítko je v řádku lišty nad ním). top a barRight jako u desktop.
function HudLayout.offTable(w: number, h: number, phone: boolean, pad: number, top: number?, barRight: number?): Rect
	if phone then
		local size = HudLayout.PHONE_ROW
		return { x = w - pad - size, y = pad, w = size, h = size }
	end
	local t = top or 0
	local r = HudLayout.desktop(w, t, barRight).settings
	return { x = r.x, y = r.y - t, w = r.w, h = r.h }
end

-- Mezera mezi dvěma obdélníky (0, když se překrývají nebo dotýkají).
function HudLayout.gap(a: Rect, b: Rect): number
	local dx = math.max(0, math.max(a.x, b.x) - math.min(a.x + a.w, b.x + b.w))
	local dy = math.max(0, math.max(a.y, b.y) - math.min(a.y + a.h, b.y + b.h))
	return math.sqrt(dx * dx + dy * dy)
end

function HudLayout.overlaps(a: Rect, b: Rect): boolean
	return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

return HudLayout
