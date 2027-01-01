--!strict
-- English language pack: short texts for children that never judge the child. Same keys and types
-- as cs.luau (tests/lang.luau). No Roblox API and no require, tested in Lune. Entry point is Texts.

local L = {
	LEAVE = "Leave",
	LEAVE_CONFIRM = "Leave now? The game will end.",
	LEAVE_YES = "Leave",
	LEAVE_NO = "Stay",
	VIEW_3D = "3D table",
	VIEW_GRID = "Grid",
	SETTINGS = "Settings",
	SETTINGS_EFFECTS = "Effects",
	EFFECTS_ALL = "all",
	EFFECTS_FEWER = "fewer",
	SETTINGS_MUSIC = "Music",
	MUSIC_ON = "on",
	MUSIC_OFF = "off",
	SETTINGS_VIEW = "View",
	AIM_PROMPT = "Tap a square in your opponent's sea.",
	AIM_PROMPT_MOUSE = "Click a square in your opponent's sea.",

	-- Start
	START = "Play the computer",
	START_HINT = "Play against the computer.",
	-- Two players
	TOGETHER = "Play together",
	TOGETHER_HINT = "You can play together. Both tap Play together.",
	BUSY = "A game is on here. Wait until it ends.",
	WAIT_AGAIN = "Waiting for your opponent.",
	TURN_WARNING = "Your turn. Pick a square and fire.",
	FORFEIT_YOU = "Your opponent's turn now.",
	FORFEIT_FOE = "Your opponent didn't fire. Your turn!",
	FOE_LEFT = "Your opponent left. The computer plays for them.",
	FOE_REPLACED = "The computer now plays for your opponent.",
	REPLACED = "The computer now plays for you.",

	-- Placing
	PLACE_PROMPT = "Tap your sea to place a ship.",
	PLACE_PROMPT_MOUSE = "Click your sea to place a ship.",
	SHIPS_READY_START = "Your ships are ready. Tap Play.",
	SHIPS_READY_START_MOUSE = "Your ships are ready. Click Play.",
	FOE_SEA_LATER = "You will shoot here when the game starts.",
	PLACED = "Ship placed. Place the next one.",
	ALL_PLACED = "All ships are hidden. Tap Done.",
	LIFTED = "Ship lifted. Put it somewhere else.",
	ROTATE = "Turn",
	RANDOM = "Random",
	RESTART_PLACING = "Start over",
	UNDO_SHIP = "Take ship back",
	READY = "Done",
	WAITING = "Ships are hidden. Starting soon.",

	-- Battle
	YOU_START = "You start! Aim and fire.",
	YOU_START_TAP = "You start!",
	FOE_STARTS = "The computer starts.",
	FOE_STARTS_PLAYER = "Your opponent starts.",
	YOUR_TURN = "Your turn. Aim, or type a number.",
	PICK_CELL = "Pick a square.",
	FOE_TURN = "The computer is aiming…",
	FOE_TURN_PLAYER = "Your opponent is aiming…",
	SHOT_FLYING = "Shot flying…",
	FOE_FLYING = "The computer's shot is flying…",
	FOE_FLYING_PLAYER = "Your opponent's shot is flying…",
	NOW_YOU = "Your turn!",
	DELETE = "Delete",
	FIRE = "Fire",
	OWN_SEA = "My sea",
	BACK_TO_FIRE = "Back to firing",
	OWN_SEA_INFO = "Your ships. Go back to fire.",
	WRONG_ANSWER = "Not that one, try again.",
	SUNK = "Ship sunk!",
	FOE_SUNK = "They sank your ship!",
	WATER = "Just water.",
	SUPER_BOMB = "Super bomb!",

	-- End
	WON = "You won!",
	LOST = "The computer won this time.",
	LOST_PLAYER = "Your opponent won this time.",
	AGAIN = "Play again",

	-- Album and rewards
	ALBUM = "Album",
	CLOSE = "Close",
	ALBUM_CARDS = "Cards",
	TAB_COLORS = "Sea colors",
	COLOR_NAMES = {
		modre = "Blue sea",
		bonbony = "Candy",
		koral = "Coral reef",
		perlet = "Pearl",
	} :: { [string]: string },
	FREE = "Free",
	OWNED = "Bought",
	BUY = "Buy",
	USE = "Use",
	USING = "In use",
	BACK = "Back",
	ALBUM_FINDS = "Finds",
	UNKNOWN_FIND = "?",
	DAILY_DONE = "Today's task is done.",
	FIND_NAMES = {
		zrcadlo = "Mirror",
		ctverec = "Square",
		trojice = "Triple",
		prouzek = "Stripe",
		soused = "Neighbour",
		dvojity_zasah = "Double hit",
	} :: { [string]: string },
	FIND_DESCRIPTIONS = {
		zrcadlo = "3 × 8 is the same as 8 × 3.",
		ctverec = "Fire a number where you multiply the same numbers, like 5 × 5.",
		trojice = "Uncover exactly three squares with one number.",
		prouzek = "Fire 2, 3, 5 or 7.",
		soused = "After a hit, hit the ship right next to it.",
		dvojity_zasah = "Hit ships in two places with one number.",
	} :: { [string]: string },
	RARITY = {
		bezna = "common",
		neobvykla = "uncommon",
		epicka = "epic",
		legendarni = "legendary",
	} :: { [string]: string },
}

-- "6 × 5 = ?", the question mark can be a number being typed.
function L.equation(a: number, b: number, result: string?): string
	return string.format("%d × %d = %s", a, b, result or "?")
end

local function plural(n: number, one: string, many: string): string
	return if n == 1 then `1 {one}` else `{n} {many}`
end

-- Repeated sum: "6 rows of 5" and "5 + 5 + 5 + 5 + 5 + 5".
function L.sumLabel(count: number, size: number, byRows: boolean): string
	local groups = if byRows then plural(count, "row", "rows") else plural(count, "column", "columns")
	return `{groups} of {size}`
end
function L.sumTerms(count: number, size: number): string
	local terms = table.create(count, tostring(size))
	return table.concat(terms, " + ")
end

-- Sum with result: "6 + 6 + 6 + 6 = 24".
function L.sumResult(count: number, size: number): string
	return `{L.sumTerms(count, size)} = {count * size}`
end

function L.why(n: number): string
	return `Why is {n} here?`
end

-- Second line of "Fire 24": how many squares the number hits (1 to 4).
function L.reach(count: number): string
	return if count == 1 then "hits 1 square" else `hits {count} squares`
end
L.USED = "already tried"

function L.fireNumber(n: number | string): string
	return `{L.FIRE} {n}`
end

-- "from neighbour 24: 24 + 4", when subtracting "from neighbour 32: 32 − 4".
function L.neighbour(n: number, d: number): string
	return `from neighbour {n}: {n} {if d > 0 then "+" else "−"} {math.abs(d)}`
end

function L.secondsLeft(seconds: number): string
	return `{seconds} s left`
end

local function isPlayer(foe: string?): boolean
	return foe == "player"
end

function L.foeStarts(foe: string?): string
	return if isPlayer(foe) then L.FOE_STARTS_PLAYER else L.FOE_STARTS
end

function L.foeTurn(foe: string?): string
	return if isPlayer(foe) then L.FOE_TURN_PLAYER else L.FOE_TURN
end

function L.foeFlying(foe: string?): string
	return if isPlayer(foe) then L.FOE_FLYING_PLAYER else L.FOE_FLYING
end

function L.lost(foe: string?): string
	return if isPlayer(foe) then L.LOST_PLAYER else L.LOST
end

-- First part of the shot message: "You fired number 24." The result is added on impact.
function L.shotStart(byYou: boolean, n: number, foe: string?): string
	local who = if byYou then "You fired" elseif isPlayer(foe) then "Your opponent fired" else "The computer fired"
	return `{who} number {n}.`
end

function L.shot(byYou: boolean, n: number, hits: number, sunk: number, foe: string?): string
	local result = if hits > 0 then plural(hits, "hit", "hits") .. "!" else L.WATER
	local parts = { L.shotStart(byYou, n, foe), result }
	if sunk > 0 then
		table.insert(parts, if byYou then L.SUNK else L.FOE_SUNK)
	end
	return table.concat(parts, " ")
end

function L.shotCount(you: number, foeCount: number, foe: string?): string
	local name = if isPlayer(foe) then "opponent" else "computer"
	return `Shots: you {you}, {name} {foeCount}.`
end

-- "1 coin", "3 coins", "0 coins".
function L.coins(n: number): string
	return plural(n, "coin", "coins")
end

-- "50 more coins." (how many are missing for a color, no judging)
function L.missing(n: number): string
	return `{L.coins(n)} more.`
end

function L.confirmBuy(name: string, price: number): string
	return `Buy {name} for {L.coins(price)}?`
end

function L.daily(row: number, count: number, needed: number, done: boolean): string
	if done then
		return L.DAILY_DONE
	end
	return `Today: fire {needed} different numbers from the {row} times table. You have {count} of {needed}.`
end

-- Album badges under the big number.
L.STAT_DAYS = "days done"
L.STAT_WINS = "wins"

-- Album: why a card is rare.
L.RARITY_PLACES = { legendarni = 1, epicka = 2, neobvykla = 3, bezna = 4 } :: { [string]: number }
L.CARD_EXAMPLES = "Where it is in the table:"

function L.albumIntro(have: number, total: number): string
	return `Hit a ship with a number to get its card. You have {have} of {total}.`
end

function L.places(count: number): string
	return plural(count, "place", "places")
end

-- Summary: "legendary (only 1 place)", "common (4 places)".
function L.rarityWithPlaces(rarity: string): string
	local count = L.RARITY_PLACES[rarity]
	local name = L.RARITY[rarity] or ""
	if not count then
		return name
	end
	return if count == 1 then `{name} (only 1 place)` else `{name} ({L.places(count)})`
end

-- Card detail: "49 is in only 1 place in the table. That's why it's legendary."
function L.cardWhy(n: number, count: number, rarity: string): string
	local where = if count == 1 then "in only 1 place" else `in {count} places`
	return `{n} is {where} in the table. That's why it's {L.RARITY[rarity] or rarity}.`
end

function L.cardLocked(n: number): string
	return `Hit a ship with {n} to get this card.`
end

-- Example in the card detail, always without "=".
function L.cardExample(a: number, b: number): string
	return `{a} × {b}`
end

-- Rewards from the game for the end banner. "" means show nothing.
function L.rewards(r: any): string
	if type(r) ~= "table" then
		return ""
	end
	local parts = {}
	local daily = if type(r.daily) == "number" then r.daily else 0
	local coins = (if type(r.coins) == "number" then r.coins else 0) + daily
	local cards = if type(r.cards) == "table" then r.cards else {}
	local finds = if type(r.finds) == "table" then r.finds else {}
	if coins > 0 then
		table.insert(parts, "+" .. L.coins(coins))
	end
	if #cards == 1 then
		local c = cards[1]
		table.insert(parts, `New card: {c.number}, {L.rarityWithPlaces(c.rarity)}`)
	elseif #cards > 1 then
		table.insert(parts, `{#cards} new cards`)
	end
	if #finds > 0 then
		local list = {}
		for _, f in finds do
			table.insert(list, L.FIND_NAMES[f] or f)
		end
		table.insert(parts, (if #finds == 1 then "Find: " else "Finds: ") .. table.concat(list, ", "))
	end
	if daily > 0 then
		table.insert(parts, "Daily task done")
	end
	return table.concat(parts, " · ")
end

-- Rejected action. A number outside the table is explained by L.whyMissing, here nil.
function L.error(code: string, n: number?, foe: string?): string?
	if code == "repeated" and n then
		return `You already tried {n}, pick another number.`
	elseif code == "bad_number" then
		return "Type a number from 1 to 100."
	elseif code == "not_your_turn" then
		return if isPlayer(foe) then "Wait a moment, your opponent is playing." else "Wait a moment, the computer is playing."
	elseif code == "blocked" then
		return "The ship doesn't fit here, it would touch another. Try another place or direction."
	elseif code == "full" then
		return "You have all your ships. Tap a ship to move it."
	elseif code == "not_ready" then
		return "Place all your ships first."
	end
	return nil
end

-- ---------- Language choice ----------
L.SETTINGS_LANGUAGE = "Language"
L.LANGUAGE_NAMES = { cs = "Čeština", en = "English" } :: { [string]: string }

-- ---------- Texts in the world ----------
L.TABLE_NAMES = { lehky = "Easy table", stredni = "Medium table", tezky = "Hard table" } :: { [string]: string }
-- Difficulty board on the islet: title and coin multiplier next to the coin icon.
L.LEVEL_NAMES = { lehky = "Easy", stredni = "Medium", tezky = "Hard" } :: { [string]: string }
function L.levelCoins(coins: number): string
	return `× {coins}`
end
L.SIGN = {
	free = "Free",
	waiting = "A player is waiting. Sit down!",
	computer = "Playing the computer",
	busy = "Game on",
} :: { [string]: string }
L.CAPTAINS = {
	kosatka = "Captain Orca",
	rackova = "Admiral Gull",
	delfin = "Helmsman Dolphin",
	meduza = "Sailor Jellyfish",
	krab = "Pilot Crab",
	velryba = "Captain Whale",
	tulen = "Deckhand Seal",
	chobotnice = "Navigator Octopus",
} :: { [string]: string }

function L.captain(key: string): string
	return `{L.CAPTAINS[key] or L.CAPTAINS.kosatka} (AI)`
end

L.BOARD_TITLE = "Leaderboard"
L.BOARD_WINS = "Wins"
L.BOARD_COINS = "Coins"
L.BOARD_LOADING = "Loading the leaderboard."
L.BOARD_NOBODY = "Nobody yet."
L.BOARD_UNKNOWN = "Player"
-- Green row at the bottom of the leaderboard: the viewing player's own result (their leaderstats).
function L.boardMine(wins: number, coins: number): string
	return `🏆 {L.formatNumber(wins)}    💰 {L.formatNumber(coins)}`
end

-- 1240 → "1,240".
function L.formatNumber(n: number): string
	local s = tostring(math.floor(n))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	return (string.gsub(out, "^,", ""))
end

-- Board row on the left: "1. Name" (the number is in its own right-aligned column).
function L.boardName(rank: number, name: string): string
	return `{rank}. {if name ~= "" then name else L.BOARD_UNKNOWN}`
end

-- Why a number is not in the table. reason from MathUtils.missingReason: small == 1: the number is only 1 × n.
function L.whyMissing(reason: { number: number, small: number, big: number }): string
	local n, small, big = reason.number, reason.small, reason.big
	local why = if small == 1
		then `It's only 1 × {n}, and {n} is outside the table.`
		else `{small} × {big} would work, but {big} is outside the table.`
	return `Number {n} isn't in the 10 × 10 table! {why}`
end

-- First-game tutorial: always one short sentence, never the answer to a problem.
L.TUT_SIT = "Sit down at a table."
L.TUT_HIDE = "Hide your ships."
L.TUT_START = "Your ships are hidden. Tap Play."
L.TUT_READY = "Your ships are hidden. Tap Done."
L.TUT_PICK_EASY = "Pick a number."
L.TUT_PICK = "Tap a square to see a problem."
L.TUT_TYPE = "Work it out and type the number."
L.TUT_FIRE = "You hit every spot with this number."
L.TUT_ONCE = "This number is here only once."
L.TUT_HIT = "Hit! The ship goes on right next to it."
L.TUT_AGAIN = "Show me how to play"
L.TUT_CLOSE = "Close the help"

-- "One shot, 4 spots!" (n is 2 to 4; one spot uses TUT_ONCE).
function L.tutSpots(n: number): string
	return `One shot, {plural(n, "spot", "spots")}!`
end

return L
