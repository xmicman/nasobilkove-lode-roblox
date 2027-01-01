--!strict
-- Rozložení zátoky bez Roblox API: prostřední ostrůvek se startem a tabulí žebříčku a kolem něj
-- tři ostrůvky obtížností spojené lávkami. Na každém je tabule obtížnosti a dva stoly (na Lehkém tři),
-- u každé židle molo a u každého stolu cedulka. Vrací jen čísla ve studech vůči středu zátoky (výška 0 = paluba),
-- server podle nich klonuje modely a testy kontrolují, že se nic nepřekrývá.
--
-- Natočení yaw je v radiánech jako CFrame.Angles(0, yaw, 0): místní bod (x, z) leží ve světě
-- na (x cos yaw + z sin yaw, -x sin yaw + z cos yaw).
local Config = require("./Config")

local LobbyLayout = {}

export type Spot = { x: number, z: number, yaw: number }
-- Ostrůvek i s rozměry, které může v Config.LOBBY.islets přepsat (deck = poloměr paluby).
export type Islet = {
	x: number,
	z: number,
	yaw: number,
	level: number,
	scale: number,
	distance: number,
	deck: number,
	tables: number,
	tableX: number,
	moloX: number,
	signX: number,
	boardZ: number,
	backZ: number,
	backSignX: number,
}
-- Lávka: střed, místní osa Z vede podél lávky ke středu zátoky.
export type Bridge = { x: number, z: number, yaw: number, level: number, length: number, width: number }
-- Neviditelná stěna: střed, místní osa X vede podél stěny.
export type Wall = { x: number, z: number, yaw: number, length: number }
-- Tabule obtížnosti: přední strana (místní -Z jako u Part) míří k lávce.
export type Board = { x: number, z: number, yaw: number, level: number }
-- Stůl: strana 1 sedí na místní +Z (ke středu zátoky), stejně jako u stolu GameTable.
export type TablePlan = { x: number, z: number, yaw: number, name: string, level: number }
export type Molo = { x: number, z: number, yaw: number, table: string, side: number }
-- Cedulka: deska kolmo na místní osu Z, text z obou stran.
export type Sign = { x: number, z: number, yaw: number, table: string }
export type Ring = { x: number, z: number, radius: number }
-- Rozcestník: sloup v (x, z), šipka ke každé obtížnosti. Šipka míří podél místní +X natočené o yaw
-- (rotate(yaw, 1, 0) je směr k lávce), spodní hrana lift.
export type Arrow = { level: number, yaw: number, lift: number }
export type Signpost = { x: number, z: number, arrows: { Arrow } }
-- Úsek volné cesty k sedadlu: obdélník se středem (x, z), natočením yaw a polovičními rozměry hx, hz.
export type PathPart = { x: number, z: number, yaw: number, hx: number, hz: number, table: string, side: number }

export type Layout = {
	islets: { Islet },
	bridges: { Bridge },
	walls: { Wall },
	boards: { Board },
	tables: { TablePlan },
	molos: { Molo },
	signs: { Sign },
	rings: { Ring },
	board: Spot,
	signpost: Signpost,
	lighthouseShift: { x: number, z: number },
}

local function rotate(yaw: number, x: number, z: number): (number, number)
	local c, s = math.cos(yaw), math.sin(yaw)
	return x * c + z * s, -x * s + z * c
end
LobbyLayout.rotate = rotate

-- Natočení, při kterém přední strana (místní -Z) v bodě (x, z) míří k bodu (tx, tz).
function LobbyLayout.facing(x: number, z: number, tx: number, tz: number): number
	return math.atan2(-(tx - x), -(tz - z))
end

-- Místní bod ostrůvku do souřadnic zátoky.
local function place(islet: Islet, x: number, z: number): (number, number)
	local wx, wz = rotate(islet.yaw, x, z)
	return islet.x + wx, islet.z + wz
end

-- Jméno stolu: StulLehky1, StulStredni2 …
function LobbyLayout.tableName(level: number, index: number): string
	local id: string = Config.TABLES[level].id
	return "Stul" .. string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2) .. index
end

-- Stůl index na ostrůvku v místních souřadnicích: střed, natočení vůči ostrůvku a směr „ven“
-- (místní x stolu, na které straně jsou mola). Stoly 1 a 2 stojí vlevo a vpravo od chodníku,
-- stůl 3 na ose za nimi natočený o čtvrt otáčky: strana 1 na místním +x ostrůvku, mola dál od lávky.
local function tableSpot(islet: Islet, index: number): (number, number, number, number)
	if index <= 2 then
		local sideX = if index == 1 then -1 else 1
		return sideX * islet.tableX, 0, 0, sideX
	end
	return 0, islet.backZ, math.pi / 2, 1
end

-- Volná cesta od lávky ke každému sedadlu. Ke stolům 1 a 2 po ose chodníku od okraje paluby k řadě
-- židle a pak napříč k okraji stolu (dva úseky). Ke stolu 3 po chodníku před stůl, napříč k řadě
-- židle a podél k židli (tři úseky).
function LobbyLayout.seatPaths(layout: Layout): { PathPart }
	local lobby = Config.LOBBY
	local half: number = lobby.pathWidth / 2
	local out: { PathPart } = {}
	local function add(islet: Islet, x0: number, x1: number, z0: number, z1: number, name: string, side: number)
		local cx, cz = place(islet, (x0 + x1) / 2, (z0 + z1) / 2)
		table.insert(out, {
			x = cx,
			z = cz,
			yaw = islet.yaw,
			hx = math.abs(x1 - x0) / 2,
			hz = math.abs(z1 - z0) / 2,
			table = name,
			side = side,
		})
	end
	for _, islet in layout.islets do
		for index = 1, islet.tables do
			local name = LobbyLayout.tableName(islet.level, index)
			local tx, tz = tableSpot(islet, index)
			for side = 1, 2 do
				local sign = if side == 1 then 1 else -1
				if index <= 2 then
					local z = sign * Config.CHAIR_DISTANCE
					-- Po chodníku: od okraje paluby až za řadu židle (o půl šířky, aby se úseky potkaly).
					add(islet, -half, half, islet.deck, z - half, name, side)
					-- Napříč ke stolu (k okraji desky).
					add(islet, 0, tx - (if tx > 0 then 4 else -4), z - half, z + half, name, side)
				else
					local row = tz + 4 + half -- řada před deskou stolu
					local x = sign * Config.CHAIR_DISTANCE
					add(islet, -half, half, islet.deck, row - half, name, side)
					add(islet, 0, x + sign * half, row - half, row + half, name, side)
					add(islet, x - half, x + half, row + half, tz, name, side)
				end
			end
		end
	end
	return out
end

-- Průsečíky přímky p + t·d (d jednotkový) s kružnicí. Vrací menší a větší t, nebo nil.
local function crossCircle(px: number, pz: number, dx: number, dz: number, ring: Ring): (number?, number?)
	local ox, oz = px - ring.x, pz - ring.z
	local b = ox * dx + oz * dz
	local c = ox * ox + oz * oz - ring.radius * ring.radius
	local disc = b * b - c
	if disc < 0 then
		return nil, nil
	end
	local root = math.sqrt(disc)
	return -b - root, -b + root
end

-- Část úsečky a→b uvnitř obdélníku lávky (rozšířeného o margin podél), jako interval t v 0..1.
local function clipToBridge(ax: number, az: number, bx: number, bz: number, bridge: Bridge): (number?, number?)
	-- Do souřadnic lávky: u napříč, v podél.
	local function toLocal(x: number, z: number): (number, number)
		return rotate(-bridge.yaw, x - bridge.x, z - bridge.z)
	end
	local au, av = toLocal(ax, az)
	local bu, bv = toLocal(bx, bz)
	local t0, t1 = 0, 1
	local halfU, halfV = bridge.width / 2, bridge.length / 2 + 2
	for _, axis in { { au, bu, halfU }, { av, bv, halfV } } do
		local a, b, half = axis[1], axis[2], axis[3]
		local d = b - a
		if math.abs(d) < 1e-9 then
			if math.abs(a) >= half then
				return nil, nil
			end
		else
			local ta, tb = (-half - a) / d, (half - a) / d
			if ta > tb then
				ta, tb = tb, ta
			end
			t0, t1 = math.max(t0, ta), math.min(t1, tb)
		end
	end
	if t0 >= t1 then
		return nil, nil
	end
	return t0, t1
end

local function addWall(walls: { Wall }, ax: number, az: number, bx: number, bz: number)
	local dx, dz = bx - ax, bz - az
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 0.2 then
		return
	end
	table.insert(walls, {
		x = (ax + bx) / 2,
		z = (az + bz) / 2,
		yaw = math.atan2(-dz, dx),
		length = length,
	})
end

-- Ohrada po obvodu kružnice z kusů nejvýš wallPiece, s mezerami tam, kudy vedou lávky.
local function ringWalls(walls: { Wall }, ring: Ring, bridges: { Bridge })
	local lobby = Config.LOBBY
	local count = math.ceil(2 * math.pi * ring.radius / lobby.wallPiece)
	for i = 0, count - 1 do
		local a0, a1 = 2 * math.pi * i / count, 2 * math.pi * (i + 1) / count
		local ax, az = ring.x + ring.radius * math.cos(a0), ring.z + ring.radius * math.sin(a0)
		local bx, bz = ring.x + ring.radius * math.cos(a1), ring.z + ring.radius * math.sin(a1)
		-- Kusy úsečky mimo všechny lávky.
		local pieces = { { 0, 1 } }
		for _, bridge in bridges do
			local c0, c1 = clipToBridge(ax, az, bx, bz, bridge)
			if c0 and c1 then
				local rest = {}
				for _, piece in pieces do
					if c1 <= piece[1] or c0 >= piece[2] then
						table.insert(rest, piece)
					else
						if c0 > piece[1] then
							table.insert(rest, { piece[1], c0 })
						end
						if c1 < piece[2] then
							table.insert(rest, { c1, piece[2] })
						end
					end
				end
				pieces = rest
			end
		end
		for _, piece in pieces do
			addWall(
				walls,
				ax + (bx - ax) * piece[1],
				az + (bz - az) * piece[1],
				ax + (bx - ax) * piece[2],
				az + (bz - az) * piece[2]
			)
		end
	end
end

function LobbyLayout.build(): Layout
	local lobby = Config.LOBBY
	local layout: Layout = {
		islets = {},
		bridges = {},
		walls = {},
		boards = {},
		tables = {},
		molos = {},
		signs = {},
		rings = {},
		board = { x = Config.LEADERBOARD_SPOT[1], z = Config.LEADERBOARD_SPOT[2], yaw = 0 },
		signpost = { x = 0, z = 0, arrows = {} },
		lighthouseShift = { x = lobby.lighthouseShift[1], z = lobby.lighthouseShift[2] },
	}
	-- Žebříček je čelem k místu Start (přední strana míří k němu).
	layout.board.yaw = LobbyLayout.facing(layout.board.x, layout.board.z, lobby.start[1], lobby.start[2])

	local centerRing: Ring = { x = lobby.ring.x, z = lobby.ring.z, radius = lobby.ring.radius }
	table.insert(layout.rings, centerRing)

	for _, plan in lobby.islets do
		local yaw = math.rad(plan.yaw)
		local level: number = plan.level
		local distance: number = plan.distance or lobby.distance
		local scale: number = plan.scale or lobby.scale
		-- Střed zátoky leží v místních souřadnicích ostrůvku na (0, distance).
		local ox, oz = rotate(yaw, 0, distance)
		local islet: Islet = {
			x = -ox,
			z = -oz,
			yaw = yaw,
			level = level,
			scale = scale,
			distance = distance,
			deck = lobby.deckRadius * scale,
			tables = plan.tables or lobby.tables,
			tableX = plan.tableX or lobby.tableX,
			moloX = plan.moloX or lobby.moloX,
			signX = plan.signX or lobby.signX,
			boardZ = plan.boardZ or lobby.boardZ,
			backZ = plan.backZ or 0,
			backSignX = plan.backSignX or 0,
		}
		table.insert(layout.islets, islet)

		-- Lávka od okraje prostřední paluby k okraji paluby ostrůvku.
		local fromCenter = lobby.deckRadius - lobby.bridgeOverlap
		local fromIslet = islet.deck - lobby.bridgeOverlap
		local length = distance - fromCenter - fromIslet
		local bx, bz = place(islet, 0, fromIslet + length / 2)
		table.insert(layout.bridges, {
			x = bx,
			z = bz,
			yaw = yaw,
			level = level,
			length = length,
			width = lobby.bridgeWidth,
		})

		-- Tabule obtížnosti čelem k lávce (místní +Z ostrůvku), tedy otočená o půl otáčky.
		local tx, tz = place(islet, 0, islet.boardZ)
		table.insert(layout.boards, { x = tx, z = tz, yaw = yaw + math.pi, level = level })

		for index = 1, islet.tables do
			local name = LobbyLayout.tableName(level, index)
			local lx, lz, turnTable, out = tableSpot(islet, index)
			local x, z = place(islet, lx, lz)
			local tableYaw = yaw + turnTable
			table.insert(layout.tables, { x = x, z = z, yaw = tableYaw, name = name, level = level })
			for side = 1, 2 do
				-- Molo za stolem (místní x stolu směrem ven), naproti polovině desky s mořem své strany.
				local dx, dz = rotate(turnTable, out * (islet.moloX - islet.tableX), (if side == 1 then 1 else -1) * Config.PLATE_Z)
				local mx, mz = place(islet, lx + dx, lz + dz)
				-- Lodě na obou molech stolu míří proti sobě: molo strany 2 je otočené o půl otáčky.
				local turn = if side == 1 then math.pi / 2 else -math.pi / 2
				table.insert(layout.molos, { x = mx, z = mz, yaw = tableYaw + turn, table = name, side = side })
			end
			-- Cedulka čelem k lávce: u stolů 1 a 2 nad krajem chodníku, u stolu 3 vedle židle strany 1.
			local sx, sz
			if index <= 2 then
				sx, sz = place(islet, out * islet.signX, 0)
			else
				sx, sz = place(islet, islet.backSignX, lz)
			end
			table.insert(layout.signs, { x = sx, z = sz, yaw = yaw, table = name })
		end

		local rx, rz = place(islet, lobby.ring.x * scale, lobby.ring.z * scale)
		table.insert(layout.rings, { x = rx, z = rz, radius = lobby.ring.radius * scale })
	end

	-- Ohrady s mezerami pro lávky a po stranách lávek stěny od ohrady k ohradě.
	for _, ring in layout.rings do
		ringWalls(layout.walls, ring, layout.bridges)
	end
	for i, bridge in layout.bridges do
		local isletRing = layout.rings[i + 1]
		-- Směr od středu zátoky k ostrůvku.
		local dx, dz = rotate(bridge.yaw, 0, -1)
		local ux, uz = rotate(bridge.yaw, 1, 0)
		for _, sideU in { -1, 1 } do
			local half = sideU * bridge.width / 2
			local px, pz = ux * half, uz * half -- přímka podél lávky, posunutá ke kraji
			local _, out = crossCircle(px, pz, dx, dz, centerRing)
			local into = crossCircle(px, pz, dx, dz, isletRing)
			if out and into then
				local t0, t1 = out - 1, into + 1
				addWall(layout.walls, px + dx * t0, pz + dz * t0, px + dx * t1, pz + dz * t1)
			end
		end
	end
	-- Rozcestník uprostřed kružnice míst příchodu: šipka ze středu k ostrůvku (a jeho lávce).
	local arrow = Config.SIGNS.arrow
	for _, islet in layout.islets do
		local dx, dz = islet.x - layout.signpost.x, islet.z - layout.signpost.z
		table.insert(layout.signpost.arrows, { level = islet.level, yaw = math.atan2(-dz, dx), lift = arrow.lifts[islet.level] })
	end
	return layout
end

return LobbyLayout
