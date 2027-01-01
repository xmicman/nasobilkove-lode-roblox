--!strict
-- Hrot kruhové šipky na tlačítku Otočit: dvě čárky, které se potkají ve špičce a tvoří „>“.
-- Bez Roblox API, testuje se v Lune. Roblox otáčí prvek vždy kolem jeho středu (AnchorPoint
-- na to nemá vliv), proto se počítá střed každé čárky tak, aby jeden její konec ležel ve špičce.
-- Souřadnice jsou díly čtvercového rámečku, y roste dolů, Rotation ve stupních po směru hodinek.

export type Bar = { x: number, y: number, rotation: number }

local ArrowHead = {}

-- Špička (tipX, tipY), délka čárky length. Hrot míří doprava (otáčení po směru hodinových ručiček
-- na horním konci kruhu): horní čárka vede ze špičky doleva nahoru, dolní doleva dolů.
function ArrowHead.bars(tipX: number, tipY: number, length: number): { Bar }
	local out: { Bar } = {}
	for _, rotation in { 45, -45 } do
		local a = math.rad(rotation)
		-- Konec čárky je střed + length/2 · (cos, sin); ten má ležet ve špičce.
		table.insert(out, {
			x = tipX - length / 2 * math.cos(a),
			y = tipY - length / 2 * math.sin(a),
			rotation = rotation,
		})
	end
	return out
end

return ArrowHead
