--!strict
-- Odznaky objevů jako data: pořadí, barva a značka. Kreslí je klient (BadgeView) z prvků
-- rozhraní, bez nahraných obrázků. Odznak má hráč právě tehdy, když má objev.
local FindBadges = {}

export type Mark = "mirror" | "square" | "three" | "stripe" | "neighbour" | "double" | "unknown"
export type Badge = { color: { number }, mark: Mark }

-- Pořadí v albu i na konci partie.
FindBadges.ORDER = { "zrcadlo", "ctverec", "trojice", "prouzek", "soused", "dvojity_zasah" }

FindBadges.BADGES = {
	zrcadlo = { color = { 64, 156, 255 }, mark = "mirror" },
	ctverec = { color = { 255, 159, 28 }, mark = "square" },
	trojice = { color = { 59, 178, 115 }, mark = "three" },
	prouzek = { color = { 180, 140, 255 }, mark = "stripe" },
	soused = { color = { 255, 107, 90 }, mark = "neighbour" },
	dvojity_zasah = { color = { 255, 210, 63 }, mark = "double" },
} :: { [string]: Badge }

-- Nezískaný objev: neprozradí barvu ani značku.
FindBadges.LOCKED = { color = { 120, 130, 140 }, mark = "unknown" } :: Badge

-- Získané objevy jako odznaky v pořadí ORDER, bez opakování a neznámých id.
function FindBadges.list(finds: any): { string }
	local have: { [string]: boolean } = {}
	if type(finds) == "table" then
		for _, id in finds do
			if type(id) == "string" then
				have[id] = true
			end
		end
	end
	local out = {}
	for _, id in FindBadges.ORDER do
		if have[id] then
			table.insert(out, id)
		end
	end
	return out
end

-- Odznak objevu, nebo šedý s otazníkem, když ho hráč nemá.
function FindBadges.badge(id: string, owned: boolean): Badge
	return if owned then FindBadges.BADGES[id] or FindBadges.LOCKED else FindBadges.LOCKED
end

return FindBadges
