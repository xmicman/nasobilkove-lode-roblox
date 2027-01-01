--!strict
-- Co hráč u stolu čte: výzva, zpráva k události, řádky infa, popisky a stav tlačítek a texty
-- velkého nápisu na konci. Bez Roblox API, testuje se v Lune a používá ho i simulace partie
-- (tests/sim). Main.client sem předá stav ze serveru (payload) a pár věcí z klienta (Ctx).
-- Ve hře přes ReplicatedStorage, v Lune (testy, simulace) přes cesty v projektu.
local Config, FindBadges, MathUtils, Placement, Texts
if script then
	local Shared = (game :: any):GetService("ReplicatedStorage"):WaitForChild("Shared")
	Config = require(Shared:WaitForChild("Config")) :: any
	FindBadges = require(Shared:WaitForChild("FindBadges")) :: any
	MathUtils = require(Shared:WaitForChild("MathUtils")) :: any
	Placement = require(Shared:WaitForChild("Placement")) :: any
	Texts = require((script :: any).Parent.Texts) :: any
else
	Config = require("../shared/Config") :: any
	FindBadges = require("../shared/FindBadges") :: any
	MathUtils = require("../shared/MathUtils") :: any
	Placement = require("../shared/Placement") :: any
	Texts = require("./Texts") :: any
end

local MatchMessages = {}

export type Ctx = {
	tapToFire: boolean, -- lehký stůl: výstřel klepnutím
	touch: boolean, -- dotyková obrazovka (jiná výzva než myš)
	effectBy: string?, -- běžící efekt výstřelu: "you" nebo "foe"
	effectNumber: number?, -- vystřelené číslo běžícího efektu
	message: string?, -- poslední zpráva k události
	hints: { string }, -- nápověda k zamířenému políčku
	aimed: number?, -- lehký stůl: číslo zamířeného políčka
	fired: { [number]: boolean }, -- čísla, která hráč už vystřelil
	viewingOwn: boolean?, -- hráč na svém tahu prohlíží vlastní moře
	viewSeconds: number?, -- jak dlouho už prohlíží
	tutorial: string?, -- věta tutoriálu: nahradí zprávu a výzvu (tutorial)
	notice: boolean?, -- message vysvětluje odmítnutý výstřel: má přednost před větou tutoriálu
}

export type Panel = {
	canStart: boolean,
	startText: string,
	startEnabled: boolean,
	againText: string,
	againEnabled: boolean,
	info: string,
	allPlaced: boolean,
	placingDone: boolean,
	shipLength: number?, -- loď, kterou položí příští klepnutí (nil = všechny leží)
	yourTurn: boolean,
	fireTitle: string,
	fireNote: string,
	canFire: boolean,
	canViewOwn: boolean, -- jde přepnout na vlastní moře (tlačítko Moje moře)
	viewingOwn: boolean, -- hráč prohlíží vlastní moře (tlačítko Zpět na střelbu)
}

-- ship: obrázek lodě na tlačítku Otočit (délka a směr na obrazovce).
export type Button = { name: string, text: string, enabled: boolean, ship: { length: number, vertical: boolean }? }

local function lastOf(list: any): any
	return if type(list) == "table" then list[#list] else nil
end

-- Soupeř: "computer", nebo "player". Když za druhého hráče dohrává počítač, texty mluví o počítači.
function MatchMessages.foeKind(payload: any): string?
	if payload and payload.foeReplaced then
		return "computer"
	end
	return if payload then payload.foe else nil
end

function MatchMessages.myTurn(payload: any): boolean
	return payload ~= nil and payload.phase == "battle" and payload.yourTurn == true and payload.youReplaced ~= true
end

-- Hráč smí mířit a střílet: je na tahu a žádná střela neletí.
function MatchMessages.canAct(payload: any, ctx: Ctx): boolean
	return MatchMessages.myTurn(payload) and ctx.effectBy == nil
end

-- Na vlastním tahu jde prohlížet vlastní moře: souboj, hráč je na tahu, za něj nehraje počítač
-- a žádná střela neletí. Jakmile to přestane platit, prohlížení se vypne (Main.client, simulace).
function MatchMessages.canViewOwn(payload: any, ctx: Ctx): boolean
	return MatchMessages.canAct(payload, ctx)
end

-- Prohlížení jen dokud platí canViewOwn a nejvýš OWN_SEA_SECONDS, pak zpět na střelbu.
function MatchMessages.viewingOwn(payload: any, ctx: Ctx): boolean
	return ctx.viewingOwn == true
		and (ctx.viewSeconds or 0) < Config.OWN_SEA_SECONDS
		and MatchMessages.canViewOwn(payload, ctx)
end

-- Výzva, když není co jiného říct.
function MatchMessages.prompt(payload: any, ctx: Ctx): string
	local p = if payload then payload.phase else nil
	-- Lehký stůl: co se děje a co dělat, říká během souboje tlačítko výstřelu. Info se neopakuje.
	if ctx.tapToFire and (ctx.effectBy or p == "battle") then
		return ""
	end
	if ctx.effectBy then
		return if ctx.effectBy == "you" then Texts.SHOT_FLYING else Texts.foeFlying(MatchMessages.foeKind(payload))
	end
	if p == "idle" then
		if payload.reason == "busy" then
			return Texts.BUSY
		elseif payload.reason == "together" then
			-- Ve dvou je důležitější, že musí klepnout oba.
			return if payload.waitingAgain then Texts.WAIT_AGAIN else Texts.TOGETHER_HINT
		elseif payload.placing then
			-- Před startem (lode-hned-po-usednuti): pokládej lodě, s celou flotilou klepni na Hrát.
			return MatchMessages.idlePrompt(payload, ctx.touch)
		end
		return Texts.START_HINT
	elseif p == "placing" then
		return if ctx.touch then Texts.PLACE_PROMPT else Texts.PLACE_PROMPT_MOUSE
	elseif p == "battle" then
		if payload.youReplaced then
			return Texts.REPLACED
		elseif not payload.yourTurn then
			return Texts.foeTurn(MatchMessages.foeKind(payload))
		end
		return Texts.YOUR_TURN
	elseif p == "finished" then
		return ""
	end
	return if ctx.touch then Texts.AIM_PROMPT else Texts.AIM_PROMPT_MOUSE
end

-- Pokládá hráč lodě? Při rozmísťování, nebo před startem (idle s placing).
function MatchMessages.placingShips(payload: any): boolean
	local p = if payload then payload.phase else nil
	return p == "placing" or (p == "idle" and payload.placing == true)
end

-- Výzva před startem podle položených lodí. touch: klepni, jinak klikni.
function MatchMessages.idlePrompt(payload: any, touch: boolean): string
	if Placement.nextLength(payload.ships or {}) == nil then
		return if touch then Texts.SHIPS_READY_START else Texts.SHIPS_READY_START_MOUSE
	end
	return if touch then Texts.PLACE_PROMPT else Texts.PLACE_PROMPT_MOUSE
end

-- Zpráva k události ze serveru. nil = nic neříkat. touch: dotyk (klepni), jinak myš (klikni), výchozí dotyk.
function MatchMessages.describe(payload: any, event: any, tapToFire: boolean, touch: boolean?): string?
	local kind = event.kind
	local foe = MatchMessages.foeKind(payload)
	if kind == "start" then
		if event.first ~= "you" then
			return Texts.foeStarts(foe)
		end
		return if tapToFire then Texts.YOU_START_TAP else Texts.YOU_START
	elseif kind == "shot" then
		local list = if event.by == "you" then payload.shots else payload.foeShots
		local shot = lastOf(list)
		if not shot then
			return nil
		end
		local text = Texts.shot(event.by == "you", shot.number, #shot.hit, #shot.sunk, foe)
		-- Výsledek partie ukazuje velký nápis (EndBanner), zpráva říká jen, co výstřel udělal.
		if payload.phase ~= "finished" and event.by == "foe" and payload.yourTurn then
			text ..= " " .. Texts.NOW_YOU
		end
		return text
	elseif kind == "placed" then
		if payload.phase == "idle" then
			-- Před startem není Hotovo: s celou flotilou výzva k Hrát, jinak k pokládání.
			return MatchMessages.idlePrompt(payload, touch ~= false)
		end
		if Placement.nextLength(payload.ships or {}) == nil then
			return Texts.ALL_PLACED
		end
		return nil
	elseif kind == "error" then
		if event.code == "not_in_table" and type(event.number) == "number" then
			return Texts.whyMissing(MathUtils.missingReason(event.number))
		end
		return Texts.error(event.code, event.number, foe)
	elseif kind == "forfeit" then
		return if event.by == "you" then Texts.FORFEIT_YOU else Texts.FORFEIT_FOE
	elseif kind == "foe_left" then
		return Texts.FOE_LEFT
	elseif kind == "replaced" then
		return Texts.REPLACED
	end
	return nil
end

-- Řádek limitu v okně Nastavení, ať okno zakryje cokoli: odpočet rozmísťování (seconds),
-- nebo upozornění na tah. Odpočet tahu se při souboji neukazuje.
function MatchMessages.limitLine(payload: any, ctx: Ctx, seconds: number?): string?
	local p = if payload then payload.phase else nil
	if p == "placing" and seconds then
		return Texts.secondsLeft(seconds)
	end
	if MatchMessages.canAct(payload, ctx) and payload.turnWarning then
		return Texts.TURN_WARNING
	end
	return nil
end

-- Řádky infa v pořadí, jak se ukážou.
function MatchMessages.infoLines(payload: any, ctx: Ctx): { string }
	local p = if payload then payload.phase else nil
	local lines = {}
	-- Dlouho na tahu (jen ve dvou): laskavé upozornění nad vším ostatním.
	if MatchMessages.canAct(payload, ctx) and payload.turnWarning then
		table.insert(lines, Texts.TURN_WARNING)
	end
	-- Prohlížení vlastního moře: jen upozornění na tah a co se děje, bez nápovědy k míření.
	if MatchMessages.viewingOwn(payload, ctx) then
		table.insert(lines, Texts.OWN_SEA_INFO)
		return lines
	end
	-- Tutoriál: jedna věta místo zprávy a výzvy. Přednost má jen vysvětlení odmítnutého výstřelu
	-- a běžící efekt výstřelu. Nápověda k zamířenému políčku zůstane pod větou.
	if ctx.tutorial and ctx.tutorial ~= "" and not ctx.effectBy and not (ctx.notice and ctx.message) then
		table.insert(lines, ctx.tutorial)
		for _, line in ctx.hints do
			table.insert(lines, line)
		end
		return lines
	end
	if ctx.effectBy and ctx.effectNumber then
		-- Hned po výstřelu první část zprávy, výsledek doplní konec efektu. Při letu střely soupeře
		-- zůstane nad ní výsledek hráčova výstřelu.
		if ctx.effectBy == "foe" and ctx.message then
			table.insert(lines, ctx.message)
		end
		table.insert(lines, Texts.shotStart(ctx.effectBy == "you", ctx.effectNumber, MatchMessages.foeKind(payload)))
	elseif ctx.message then
		table.insert(lines, ctx.message)
	end
	-- Za odešlého soupeře hraje počítač: připomínka po celý souboj (zpráva o odchodu se hned přepíše).
	if p == "battle" and payload.foeReplaced and ctx.message ~= Texts.FOE_LEFT then
		table.insert(lines, Texts.FOE_REPLACED)
	end
	if p == "finished" and payload.waitingAgain then
		table.insert(lines, Texts.WAIT_AGAIN)
	end
	-- Lodě jsou hotové, soupeř ještě rozmisťuje: jen čekání, žádná výzva k Hotovo.
	if p == "placing" and payload.ready == true then
		lines = { Texts.WAITING }
	end
	for _, line in ctx.hints do
		table.insert(lines, line)
	end
	if #lines == 0 then
		table.insert(lines, MatchMessages.prompt(payload, ctx))
	end
	return lines
end

-- Text, popisky a stav tlačítek panelu (MatchPanel.View bez rozložení a výpisu výstřelů).
function MatchMessages.panel(payload: any, ctx: Ctx): Panel
	local p = if payload then payload.phase else nil
	local canAct = MatchMessages.canAct(payload, ctx)
	local foe = MatchMessages.foeKind(payload)
	local aimed = ctx.aimed
	local waiting = payload ~= nil and payload.waitingAgain == true
	return {
		canStart = payload ~= nil and payload.canStart == true,
		-- Ve dvou se hraje spolu, kdo už klepl, čeká. Po odchodu soupeře se nabídne počítač.
		startText = if payload and payload.reason == "together" then Texts.TOGETHER else Texts.START,
		startEnabled = not waiting,
		againText = if payload and payload.together then Texts.TOGETHER
			elseif payload and payload.alone and payload.foe == "player" then Texts.START
			else Texts.AGAIN,
		againEnabled = not waiting,
		info = table.concat(MatchMessages.infoLines(payload, ctx), "\n"),
		allPlaced = p == "placing" and Placement.nextLength(payload.ships or {}) == nil,
		placingDone = p == "placing" and payload.ready == true,
		shipLength = if MatchMessages.placingShips(payload) then Placement.nextLength(payload.ships or {}) else nil,
		yourTurn = canAct,
		-- Lehký stůl: jedno tlačítko. Když hráč nemůže střílet, říká proč (letí střela, hraje soupeř).
		-- Jinak „Vystřelit 24“ a pod tím dosah, bez míření výzva vybrat políčko.
		fireTitle = if ctx.effectBy
			then (if ctx.effectBy == "you" then Texts.SHOT_FLYING else Texts.foeFlying(foe))
			elseif payload and payload.youReplaced then Texts.REPLACED
			elseif not canAct then Texts.foeTurn(foe)
			elseif aimed then Texts.fireNumber(aimed)
			else Texts.PICK_CELL,
		fireNote = if not aimed or not canAct then ""
			elseif ctx.fired[aimed] then Texts.USED
			else Texts.reach(#MathUtils.cellsFor(aimed)),
		canFire = canAct and aimed ~= nil and not ctx.fired[aimed] and not MatchMessages.viewingOwn(payload, ctx),
		canViewOwn = MatchMessages.canViewOwn(payload, ctx),
		viewingOwn = MatchMessages.viewingOwn(payload, ctx),
	}
end

-- Popis tlačítka pro testy a simulaci: „Hotovo (neaktivní)“, „Otočit (3 nastojato)“.
-- Slova o směru hráč nikdy nevidí, na tlačítku je obrázek lodě.
function MatchMessages.buttonLabel(b: Button): string
	local ship = if b.ship then ` ({b.ship.length} {if b.ship.vertical then "nastojato" else "naležato"})` else ""
	return `{b.text}{ship}{if b.enabled then "" else " (neaktivní)"}`
end

-- Viditelná tlačítka akcí podle fáze, jak je ukáže MatchPanel (pro testy a simulaci).
function MatchMessages.buttons(payload: any, ctx: Ctx, view: Panel, vertical: boolean?): { Button }
	local p = if payload then payload.phase else nil
	local out: { Button } = {}
	-- Před startem a po konci partie je Odejít v řádku s hlavní akcí (viditelne-odejit).
	local function shipButtons(withReady: boolean)
		table.insert(out, {
			name = "direction",
			text = Texts.ROTATE,
			enabled = view.shipLength ~= nil and not view.placingDone,
			ship = if view.shipLength then { length = view.shipLength, vertical = vertical == true } else nil,
		})
		table.insert(out, { name = "random", text = Texts.RANDOM, enabled = not view.placingDone })
		local anyShip = payload ~= nil and type(payload.ships) == "table" and #payload.ships > 0
		-- Bez lodí a po Hotovo nejsou vidět (skryta-neaktivni-tlacitka).
		if anyShip and not view.placingDone then
			table.insert(out, { name = "clear", text = Texts.RESTART_PLACING, enabled = true })
			table.insert(out, { name = "undo", text = Texts.UNDO_SHIP, enabled = true })
		end
		if withReady then
			table.insert(out, { name = "ready", text = Texts.READY, enabled = view.allPlaced and not view.placingDone })
		end
	end
	if p == "idle" then
		-- Před startem tlačítka pro lodě bez Hotovo (lode-hned-po-usednuti), pod nimi Hrát a Odejít.
		if payload.placing then
			shipButtons(false)
		end
		if view.canStart then
			table.insert(out, { name = "start", text = view.startText, enabled = view.startEnabled })
		end
		table.insert(out, { name = "leave", text = Texts.LEAVE, enabled = true })
	elseif p == "placing" then
		shipButtons(true)
	elseif p == "battle" and view.viewingOwn then
		table.insert(out, { name = "own", text = Texts.BACK_TO_FIRE, enabled = true })
	elseif p == "battle" then
		if view.canViewOwn then
			table.insert(out, { name = "own", text = Texts.OWN_SEA, enabled = true })
		end
		if ctx.tapToFire then
			table.insert(out, { name = "fire", text = view.fireTitle, enabled = view.canFire })
		else
			table.insert(out, { name = "fire", text = Texts.FIRE, enabled = view.yourTurn })
		end
	elseif p == "finished" then
		table.insert(out, { name = "again", text = view.againText, enabled = view.againEnabled })
		table.insert(out, { name = "leave", text = Texts.LEAVE, enabled = true })
	end
	return out
end

-- Texty velkého nápisu na konci partie: nadpis, počet výstřelů, odměny.
-- Čtvrtá hodnota: odznaky objevů získaných v partii v pořadí alba.
function MatchMessages.banner(payload: any): (string, string, string, { string })
	local foe = MatchMessages.foeKind(payload)
	local won = payload.won == true
	local shots = if type(payload.shots) == "table" then #payload.shots else 0
	local foeShots = if type(payload.foeShots) == "table" then #payload.foeShots else 0
	local finds = if type(payload.rewards) == "table" then payload.rewards.finds else nil
	return if won then Texts.WON else Texts.lost(foe),
		Texts.shotCount(shots, foeShots, foe),
		Texts.rewards(payload.rewards),
		FindBadges.list(finds)
end

return MatchMessages
