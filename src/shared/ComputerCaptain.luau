--!strict
-- Postava počítače u stolu. Klíč jména se vybere, když stranu začne hrát počítač, a do konce partie
-- se nemění. Jméno podle jazyka hráče s „(AI)“ složí klient (Texts.captain), server posílá jen klíč.
local ComputerCaptain = {}

ComputerCaptain.KEYS = { "kosatka", "rackova", "delfin", "meduza", "krab", "velryba", "tulen", "chobotnice" }

-- random: jako Random:NextInteger(a, b).
function ComputerCaptain.pick(random: (number, number) -> number): string
	return ComputerCaptain.KEYS[random(1, #ComputerCaptain.KEYS)]
end

return ComputerCaptain
