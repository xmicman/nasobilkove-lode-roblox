--!strict
-- Jméno postavy počítače u stolu. Vybere se, když stranu začne hrát počítač, a do konce partie
-- se nemění. Nad hlavou postavy je s „(AI)“, aby bylo jasné, že nejde o hráče.
local ComputerCaptain = {}

ComputerCaptain.NAMES = {
	"Kapitán Kosatka",
	"Admirálka Racková",
	"Kormidelník Delfín",
	"Námořnice Medúza",
	"Lodivod Krab",
	"Kapitánka Velryba",
	"Plavčík Tuleň",
	"Navigátorka Chobotnice",
}

ComputerCaptain.SUFFIX = " (AI)"

-- random: jako Random:NextInteger(a, b).
function ComputerCaptain.pick(random: (number, number) -> number): string
	return ComputerCaptain.NAMES[random(1, #ComputerCaptain.NAMES)]
end

function ComputerCaptain.display(name: string): string
	return name .. ComputerCaptain.SUFFIX
end

return ComputerCaptain
