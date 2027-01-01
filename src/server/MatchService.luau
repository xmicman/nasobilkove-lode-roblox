--!strict
-- Napojení partie u stolu (Shared/TableMatch) na Roblox: TableService, atributy hráče,
-- RemoteEventy, hodiny a náhodu. Logika je v TableMatch, aby šla testovat v simulaci (tests/sim).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TableMatch = require(Shared:WaitForChild("TableMatch"))
local MeasureService = require(script.Parent.MeasureService)
local ProfileService = require(script.Parent.ProfileService)
local TableService = require(script.Parent.TableService)

local MatchService = {}

local started = false

function MatchService.start()
	if started then
		return
	end
	started = true

	local remotes: Instance
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing then
		remotes = existing
	else
		local folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		remotes = folder
	end
	local function remote(name: string): RemoteEvent
		local found = remotes:FindFirstChild(name)
		if found and found:IsA("RemoteEvent") then
			return found
		end
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = remotes
		return event
	end
	local actionEvent = remote("MatchAction")
	local stateEvent = remote("MatchState")

	-- Měření a k němu začátek a konec partie pro tutoriál (ProfileService), aby ho dohraná partie ukončila.
	local base = MeasureService.get()
	local measure = table.clone(base)
	measure.started = function(player: any, level: number, vsComputer: boolean)
		base.started(player, level, vsComputer)
		ProfileService.matchStarted(player)
	end
	measure.finished = function(player: any, level: number, vsComputer: boolean)
		base.finished(player, level, vsComputer)
		ProfileService.matchFinished(player)
	end
	local core = TableMatch.new({
		now = os.clock,
		delay = function(seconds: number, fn: () -> ())
			task.delay(seconds, fn)
		end,
		newRandom = function(): (number, number) -> number
			local random = Random.new()
			return function(a: number, b: number): number
				return random:NextInteger(a, b)
			end
		end,
		-- Stůl a strana z atributů, ověřené proti tomu, kdo na sedadle opravdu sedí.
		seatOf = function(player: Player): (string?, number)
			local tableId = player:GetAttribute("TableId")
			local side = player:GetAttribute("Side")
			if type(tableId) ~= "string" or (side ~= 1 and side ~= 2) then
				return nil, 0
			end
			local s = side :: number
			if TableService.occupant(tableId, s) ~= player then
				return nil, 0
			end
			return tableId, s
		end,
		occupant = TableService.occupant,
		level = TableService.level,
		leave = function(player: Player)
			TableService.leave(player)
		end,
		connected = function(player: Player): boolean
			return player.Parent == Players
		end,
		send = function(player: Player, payload: { [string]: any }?)
			stateEvent:FireClient(player, payload)
		end,
		onStatus = TableService.setStatus,
		profile = {
			shot = ProfileService.shot,
			win = ProfileService.win,
			saveSoon = ProfileService.saveSoon,
		},
		measure = measure,
	})

	actionEvent.OnServerEvent:Connect(core.action)
	TableService.onChange(core.seatChanged)
	Players.PlayerRemoving:Connect(core.playerRemoving)
end

return MatchService
