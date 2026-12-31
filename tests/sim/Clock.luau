--!strict
-- Virtuální hodiny simulace: čas běží jen přes advance, odložené úlohy se spouští v pořadí času.
local Clock = {}
Clock.__index = Clock

type Job = { at: number, seq: number, fn: () -> () }
type Fields = { time: number, seq: number, jobs: { Job }, day: number }
export type Clock = typeof(setmetatable({} :: Fields, Clock))

-- day: den v UTC (os.time() // 86400), výchozí 30. 12. 2026 (řada denního úkolu 5).
function Clock.new(day: number?): Clock
	local default = os.time({ year = 2026, month = 12, day = 30, hour = 12 } :: any) // 86400
	return setmetatable({ time = 1000, seq = 0, jobs = {}, day = day or default } :: Fields, Clock)
end

function Clock.now(self: Clock): number
	return self.time
end

function Clock.today(self: Clock): number
	return self.day
end

function Clock.delay(self: Clock, seconds: number, fn: () -> ())
	self.seq += 1
	table.insert(self.jobs, { at = self.time + math.max(0, seconds), seq = self.seq, fn = fn })
end

-- Posune čas o seconds a spustí všechno, co mezitím mělo proběhnout (i nově naplánované).
function Clock.advance(self: Clock, seconds: number)
	local target = self.time + seconds
	while true do
		local best: number? = nil
		for i, job in self.jobs do
			if job.at <= target then
				local b = if best then self.jobs[best] else nil
				if not b or job.at < b.at or (job.at == b.at and job.seq < b.seq) then
					best = i
				end
			end
		end
		if not best then
			break
		end
		local job = table.remove(self.jobs, best) :: Job
		self.time = math.max(self.time, job.at)
		job.fn()
	end
	self.time = target
end

-- Kolik úloh čeká (pro test hodin).
function Clock.pending(self: Clock): number
	return #self.jobs
end

return Clock
