--!strict
-- Měření hry (mereni-hry): Shared/Measure rozhoduje, co poslat, tady se to pošle do AnalyticsService.
-- Jen na serveru. Ve Studiu se nic neposílá. Každé volání v novém vlákně a v pcall: výpadek měření
-- nesmí zastavit ani zdržet hru. Žádná jména ani ID, do polí jdou jen kódy z Config.MEASURE.
-- Na jakou otázku která událost odpovídá: docs/mereni.md.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Measure = require(Shared:WaitForChild("Measure"))

local MeasureService = {}

local FIELD_KEYS = {
	Enum.AnalyticsCustomFieldKeys.CustomField01.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField02.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField03.Name,
}

local warned = false

local function send(player: Player, kind: string, name: string, number: number, fields: { string })
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		local ok, err = pcall(function()
			if kind == "step" then
				AnalyticsService:LogOnboardingFunnelStepEvent(player, number, name)
			else
				local custom: { [string]: string } = {}
				for i, value in fields do
					local key = FIELD_KEYS[i]
					if key then
						custom[key] = value
					end
				end
				AnalyticsService:LogCustomEvent(player, name, number, custom)
			end
		end)
		if not ok and not warned then
			warned = true
			warn(`[MeasureService] Měření se nepovedlo, hra běží dál: {err}`)
		end
	end)
end

local core = Measure.new({ send = send, now = os.clock })

-- Jedno jádro pro celou hru (MatchService, ProfileService).
function MeasureService.get(): Measure.Measure
	return core
end

Players.PlayerRemoving:Connect(function(player: Player)
	core.removing(player)
end)

return MeasureService
