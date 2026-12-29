--!strict
-- Texty pro děti: krátké, česky, nikdy nehodnotí dítě. Bez Roblox API.

local Texts = {
	LEAVE = "Odejít",
	-- Výzva, když ještě není zamířeno.
	AIM_PROMPT = "Klepni na políčko v moři soupeře.",
	AIM_PROMPT_MOUSE = "Klikni na políčko v moři soupeře.",
}

-- „6 × 5 = ?“
function Texts.equation(a: number, b: number): string
	return string.format("%d × %d = ?", a, b)
end

return Texts
