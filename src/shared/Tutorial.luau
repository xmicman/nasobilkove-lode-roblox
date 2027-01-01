--!strict
-- Tutoriál v první partii (tutorial): který krok ukázat, kam ukázat a která políčka svítí.
-- Bez Roblox API, testuje se v Lune. Vstup skládá Tutorial.input jen z vlastních polí pohledu
-- (GameLogic.view / payload klienta) a z místního stavu klienta. Pole foe, lodě soupeře ani jeho
-- moře nečte (invariant F2). Partii nic neposílá, jen říká, co napsat a kam ukázat.
local Config = require("./Config")
local MathUtils = require("./MathUtils")
local Targets = require("./Targets")

local Tutorial = {}

local T = Config.TUTORIAL
Tutorial.ORDER = T.steps

-- Bit kroku v uloženém stavu (tutorialSteps).
function Tutorial.bit(step: string): number
	local i = table.find(T.steps, step)
	return if i then 2 ^ (i - 1) else 0
end

Tutorial.ALL = 2 ^ #T.steps - 1

function Tutorial.has(steps: number, step: string): boolean
	local b = Tutorial.bit(step)
	return b > 0 and (steps // b) % 2 == 1
end

export type Shot = { number: number, hit: { string }, sunk: { { string } } }

-- Místní stav klienta, který pohled nezná.
export type Local = {
	seated: boolean,
	aimed: boolean, -- míří na políčko moře soupeře
	typed: boolean, -- má napsanou aspoň jednu číslici (střední a těžký stůl)
	landed: number, -- kolik vlastních výstřelů už dopadlo (efekt skončil)
	firstAgo: number?, -- kolik sekund uplynulo od dopadu prvního vlastního výstřelu
	afterFirst: boolean, -- od dopadu prvního výstřelu hráč zamířil nebo začal další výstřel
}

export type Input = {
	seated: boolean,
	phase: string,
	easy: boolean, -- lehký stůl (střílí se klepnutím)
	ships: number,
	fleet: number,
	placing: boolean, -- před startem smí pokládat lodě
	canStart: boolean, -- je vidět Hrát s počítačem
	ready: boolean,
	yourTurn: boolean,
	aimed: boolean,
	typed: boolean,
	sent: number, -- vlastních výstřelů v partii (i letících)
	shots: { Shot }, -- vlastní výstřely, které už dopadly
	firstAgo: number?,
	afterFirst: boolean,
}

export type Step = {
	step: string,
	text: string, -- klíč textu v lang/cs a lang/en
	count: number?, -- počet míst u kroku mista
	target: string?, -- table, random, start, ready, foeSea, keypad, fire; nil = jen svícení
	glow: { string }, -- políčka moře soupeře, která svítí
}

-- Vstup z pohledu klienta. view je payload ze serveru (nebo nil, když hráč nesedí).
-- Čte jen vlastní pole: phase, tableLevel, yourTurn, ships, shots, ready, placing, canStart.
function Tutorial.input(view: { [string]: any }?, l: Local): Input
	local v = view or {}
	local level = if type(v.tableLevel) == "number" then v.tableLevel else 1
	local info = Config.TABLES[level] or Config.TABLES[1]
	local shots = if type(v.shots) == "table" then v.shots else {}
	local landed: { Shot } = {}
	for i = 1, math.min(l.landed, #shots) do
		local s = shots[i]
		table.insert(landed, { number = s.number, hit = s.hit or {}, sunk = s.sunk or {} })
	end
	return {
		seated = l.seated and view ~= nil,
		phase = if type(v.phase) == "string" then v.phase else "idle",
		easy = info.tapToFire == true,
		ships = if type(v.ships) == "table" then #v.ships else 0,
		fleet = #Config.SHIP_LENGTHS,
		placing = v.placing == true,
		canStart = v.canStart == true,
		ready = v.ready == true,
		yourTurn = v.yourTurn == true,
		aimed = l.aimed,
		typed = l.typed,
		sent = #shots,
		shots = landed,
		firstAgo = l.firstAgo,
		afterFirst = l.afterFirst,
	}
end

-- Index prvního dopadlého výstřelu, který zasáhl loď, nebo nil.
local function firstHit(input: Input): number?
	for i, s in input.shots do
		if #s.hit > 0 then
			return i
		end
	end
	return nil
end

local function battle(input: Input): boolean
	return input.seated and input.phase == "battle"
end

local function mistaOver(input: Input): boolean
	return input.firstAgo ~= nil and (input.firstAgo >= T.infoSeconds or input.afterFirst)
end

-- Kdy je krok splněný (i přeskočený): už se nemá ukázat.
local DONE: { [string]: (Input) -> boolean } = {
	sedni = function(i)
		return i.seated
	end,
	schovej = function(i)
		return i.seated and (i.ships >= i.fleet or i.phase == "battle" or i.phase == "finished")
	end,
	zacni = function(i)
		return i.seated and (i.phase == "battle" or i.phase == "finished" or (i.phase == "placing" and i.ready))
	end,
	vyber = function(i)
		return i.sent > 0 or (battle(i) and i.aimed)
	end,
	napis = function(i)
		return i.sent > 0 or (battle(i) and i.typed)
	end,
	vystrel = function(i)
		return i.sent > 0
	end,
	mista = mistaOver,
	trefa = function(i)
		local h = firstHit(i)
		return h ~= nil and i.sent > h
	end,
}

-- Kdy se krok ukáže (když ještě není splněný).
local SHOW: { [string]: (Input) -> boolean } = {
	sedni = function(i)
		return not i.seated
	end,
	schovej = function(i)
		return i.seated and i.ships < i.fleet and not i.ready
			and ((i.phase == "idle" and i.placing) or i.phase == "placing")
	end,
	zacni = function(i)
		return i.seated and i.ships >= i.fleet
			and ((i.phase == "idle" and i.canStart) or (i.phase == "placing" and not i.ready))
	end,
	vyber = function(i)
		return battle(i) and i.yourTurn and not i.aimed
	end,
	napis = function(i)
		return battle(i) and i.yourTurn and not i.easy and i.aimed and not i.typed
	end,
	vystrel = function(i)
		return battle(i) and i.yourTurn and (if i.easy then i.aimed else i.typed)
	end,
	mista = function(i)
		return battle(i) and i.firstAgo ~= nil and #i.shots >= 1
	end,
	trefa = function(i)
		local h = firstHit(i)
		return battle(i) and i.yourTurn and h ~= nil and i.sent == #i.shots and #Targets.follow(i.shots) > 0
	end,
}

-- Bity všech kroků, které jsou teď splněné. Přidávají se k uloženým (nic se neodebírá).
function Tutorial.completed(input: Input, steps: number): number
	local out = steps
	for _, step in T.steps do
		if not Tutorial.has(out, step) and DONE[step](input) then
			out += Tutorial.bit(step)
		end
	end
	return out
end

-- Krok, který se má teď ukázat, nebo nil. steps: už splněné kroky.
function Tutorial.current(input: Input, steps: number): Step?
	local done = Tutorial.completed(input, steps)
	for _, step in T.steps do
		if not Tutorial.has(done, step) and SHOW[step](input) then
			if step == "sedni" then
				return { step = step, text = "TUT_SIT", target = "table", glow = {} }
			elseif step == "schovej" then
				return { step = step, text = "TUT_HIDE", target = "random", glow = {} }
			elseif step == "zacni" then
				local idle = input.phase == "idle"
				return { step = step, text = if idle then "TUT_START" else "TUT_READY", target = if idle then "start" else "ready", glow = {} }
			elseif step == "vyber" then
				return { step = step, text = if input.easy then "TUT_PICK_EASY" else "TUT_PICK", target = "foeSea", glow = {} }
			elseif step == "napis" then
				return { step = step, text = "TUT_TYPE", target = "keypad", glow = {} }
			elseif step == "vystrel" then
				return { step = step, text = "TUT_FIRE", target = "fire", glow = {} }
			elseif step == "mista" then
				local cells = MathUtils.cellsFor(input.shots[1].number)
				return { step = step, text = if #cells == 1 then "TUT_ONCE" else "tutSpots", count = #cells, glow = cells }
			else
				return { step = step, text = "TUT_HIT", glow = Targets.follow(input.shots) }
			end
		end
	end
	return nil
end

-- Tutoriál je dokončený, když je splněný poslední krok (trefa).
function Tutorial.finished(steps: number): boolean
	return Tutorial.has(steps, "trefa")
end

return Tutorial
