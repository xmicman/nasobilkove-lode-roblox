--!strict
-- Zátoka s ostrůvky (LobbyLayout) a cedulka u stolu (TableSign).
-- Rozložení se kontroluje bez Robloxu: díly jako kvádry natočené kolem svislé osy.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local ComputerCaptain = require("../src/shared/ComputerCaptain")
local Config = require("../src/shared/Config")
local LobbyLayout = require("../src/shared/LobbyLayout")
local SpawnSpots = require("../src/shared/SpawnSpots")
local SignStyle = require("../src/shared/SignStyle")
local TableSign = require("../src/shared/TableSign")
local Texts = require("../src/client/Texts")

type Expect = (string, any, any) -> ()

-- Kvádr: střed (x, z), natočení yaw, poloviční rozměry (hx, hz) a výška od y0 do y1.
type Box = { name: string, x: number, z: number, yaw: number, hx: number, hz: number, y0: number, y1: number }

local rotate = LobbyLayout.rotate

local function box(name: string, spot: any, hx: number, hz: number, y0: number, y1: number): Box
	return { name = name, x = spot.x, z = spot.z, yaw = spot.yaw, hx = hx, hz = hz, y0 = y0, y1 = y1 }
end

-- Rohy kvádru v půdorysu.
local function corners(b: Box): { { number } }
	local out = {}
	for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local x, z = rotate(b.yaw, s[1] * b.hx, s[2] * b.hz)
		table.insert(out, { b.x + x, b.z + z })
	end
	return out
end

-- Překryv dvou natočených obdélníků v půdorysu (věta o oddělující ose) a výšek.
local function overlaps(a: Box, b: Box): boolean
	if a.y1 <= b.y0 or b.y1 <= a.y0 then
		return false
	end
	local ca, cb = corners(a), corners(b)
	for _, poly in { ca, cb } do
		for i = 1, 4 do
			local p, q = poly[i], poly[i % 4 + 1]
			local nx, nz = q[2] - p[2], p[1] - q[1]
			local function range(points: { { number } }): (number, number)
				local lo, hi = math.huge, -math.huge
				for _, c in points do
					local v = c[1] * nx + c[2] * nz
					lo, hi = math.min(lo, v), math.max(hi, v)
				end
				return lo, hi
			end
			local a0, a1 = range(ca)
			local b0, b1 = range(cb)
			if a1 <= b0 + 1e-6 or b1 <= a0 + 1e-6 then
				return false
			end
		end
	end
	return true
end

-- Protne úsečka p→q kvádr? Úsečka se převede do souřadnic kvádru a ořízne po osách.
local function hits(p: { number }, q: { number }, b: Box): boolean
	local function toLocal(v: { number }): { number }
		local x, z = rotate(-b.yaw, v[1] - b.x, v[3] - b.z)
		return { x, v[2], z }
	end
	local a, c = toLocal(p), toLocal(q)
	local t0, t1 = 0, 1
	local mins = { -b.hx, b.y0, -b.hz }
	local maxs = { b.hx, b.y1, b.hz }
	for axis = 1, 3 do
		local d = c[axis] - a[axis]
		if math.abs(d) < 1e-9 then
			if a[axis] < mins[axis] or a[axis] > maxs[axis] then
				return false
			end
		else
			local ta, tb = (mins[axis] - a[axis]) / d, (maxs[axis] - a[axis]) / d
			if ta > tb then
				ta, tb = tb, ta
			end
			t0, t1 = math.max(t0, ta), math.min(t1, tb)
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end

-- Díly tabule (SignStyle) jako kvádry na místě spot. Válce jako kvádry kolem nich.
local function signBoxes(name: string, kind: any, spot: any): { Box }
	local out = {}
	for _, p in SignStyle.pieces(kind) do
		local sx, sz = p.size[1], p.size[3]
		if p.shape == "Cylinder" and p.facing then
			sx, sz = p.size[2], p.size[1] -- kotouč osou dopředu: šířka = průměr
		end
		local x, z = rotate(spot.yaw, p.at[1], p.at[3])
		table.insert(out, {
			name = name,
			x = spot.x + x,
			z = spot.z + z,
			yaw = spot.yaw,
			hx = sx / 2,
			hz = sz / 2,
			y0 = p.at[2] - p.size[2] / 2,
			y1 = p.at[2] + p.size[2] / 2,
		})
	end
	return out
end

local function distance(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- Bod ostrůvku v jeho místních souřadnicích.
local function localTo(islet: any, x: number, z: number): (number, number)
	return rotate(-islet.yaw, x - islet.x, z - islet.z)
end

return function(expect: Expect)
	local lobby = Config.LOBBY
	local layout = LobbyLayout.build()

	-- ---------- Stoly ----------
	expect("lobby: 7 stolů", #layout.tables, 7)
	local perLevel = { 0, 0, 0 }
	local names = {}
	for _, t in layout.tables do
		perLevel[t.level] += 1
		names[t.name] = true
	end
	expect("lobby: tři lehké, dva střední a dva těžké stoly", perLevel, { 3, 2, 2 })
	expect("lobby: jména stolů", names, {
		StulLehky1 = true,
		StulLehky2 = true,
		StulLehky3 = true,
		StulStredni1 = true,
		StulStredni2 = true,
		StulTezky1 = true,
		StulTezky2 = true,
	})
	expect("lobby: 14 mol", #layout.molos, 14)
	expect("lobby: 7 cedulek", #layout.signs, 7)
	expect("lobby: 3 tabule obtížnosti", #layout.boards, 3)
	expect("lobby: 3 lávky", #layout.bridges, 3)

	-- Střední a Těžký ostrůvek zůstávají jako před změnou vic-lehkych-stolu (x, z, yaw, u ostrůvku měřítko).
	do
		local function r(v: number): number
			return math.round(v * 1000) / 1000 + 0
		end
		local function lehky(name: string): boolean
			return string.find(name, "Lehky", 1, true) ~= nil
		end
		local seen = {}
		local function add(kind: string, key: string, x: number, z: number, third: number)
			table.insert(seen, `{kind} {key} {r(x)} {r(z)} {r(third)}`)
		end
		for _, t in layout.tables do
			if not lehky(t.name) then
				add("stul", t.name, t.x, t.z, t.yaw)
			end
		end
		for _, m in layout.molos do
			if not lehky(m.table) then
				add("molo" .. m.side, m.table, m.x, m.z, m.yaw)
			end
		end
		for _, c in layout.signs do
			if not lehky(c.table) then
				add("cedulka", c.table, c.x, c.z, c.yaw)
			end
		end
		for _, b in layout.boards do
			if b.level > 1 then
				add("tabule", tostring(b.level), b.x, b.z, b.yaw)
			end
		end
		for _, b in layout.bridges do
			if b.level > 1 then
				add("lavka", tostring(b.level), b.x, b.z, b.length)
			end
		end
		for _, i in layout.islets do
			if i.level > 1 then
				add("ostruvek", tostring(i.level), i.x, i.z, i.scale)
			end
		end
		expect("lobby: Střední a Těžký beze změny", seen, {
			"stul StulStredni1 -13.5 -66 0",
			"stul StulStredni2 13.5 -66 0",
			"stul StulTezky1 66 -13.5 -1.571",
			"stul StulTezky2 66 13.5 -1.571",
			"molo1 StulStredni1 -24.5 -62.4 1.571",
			"molo2 StulStredni1 -24.5 -69.6 -1.571",
			"molo1 StulStredni2 24.5 -62.4 1.571",
			"molo2 StulStredni2 24.5 -69.6 -1.571",
			"molo1 StulTezky1 62.4 -24.5 0",
			"molo2 StulTezky1 69.6 -24.5 -3.142",
			"molo1 StulTezky2 62.4 24.5 0",
			"molo2 StulTezky2 69.6 24.5 -3.142",
			"cedulka StulStredni1 -5.75 -66 0",
			"cedulka StulStredni2 5.75 -66 0",
			"cedulka StulTezky1 66 -5.75 -1.571",
			"cedulka StulTezky2 66 5.75 -1.571",
			"tabule 2 0 -89 3.142",
			"tabule 3 89 0 1.571",
			"lavka 2 0 -30.16 34.32",
			"lavka 3 30.16 0 34.32",
			"ostruvek 2 0 -66 1.4",
			"ostruvek 3 66 0 1.4",
		})
	end

	-- Ostrůvek, na kterém stůl stojí, podle obtížnosti.
	local isletOf = {}
	for _, islet in layout.islets do
		isletOf[islet.level] = islet
	end
	expect("lobby: Lehký na západě", { math.round(isletOf[1].x) + 0, math.round(isletOf[1].z) + 0 }, { -isletOf[1].distance, 0 })
	expect("lobby: Střední na severu", { math.round(isletOf[2].x) + 0, math.round(isletOf[2].z) + 0 }, { 0, -lobby.distance })
	expect("lobby: Těžký na východě", { math.round(isletOf[3].x) + 0, math.round(isletOf[3].z) + 0 }, { lobby.distance, 0 })

	-- ---------- Na palubě ----------
	local half = Config.PLATE_SIZE / 2
	for _, t in layout.tables do
		local islet = isletOf[t.level]
		local deck = islet.deck
		-- Rohy stolu a obě židle (o půl židle dál než sedadlo).
		local points = {}
		for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
			local x, z = rotate(t.yaw, s[1] * 4, s[2] * 7.2)
			table.insert(points, { t.x + x, t.z + z })
		end
		for _, s in { 1, -1 } do
			local x, z = rotate(t.yaw, 0, s * (Config.CHAIR_DISTANCE + 1.3))
			table.insert(points, { t.x + x, t.z + z })
		end
		local inside = true
		for _, p in points do
			local lx, lz = localTo(islet, p[1], p[2])
			if distance(lx, lz, 0, 0) > deck then
				inside = false
			end
		end
		expect(`lobby: {t.name} i židle na palubě`, inside, true)
	end
	-- Molo na písku za okrajem paluby, uvnitř ohrady, za stolem naproti moři své strany.
	local tableOf = {}
	for _, t in layout.tables do
		tableOf[t.name] = t
	end
	for _, m in layout.molos do
		local t = tableOf[m.table]
		local islet = isletOf[t.level]
		local deck = islet.deck
		local h = 2.2 * lobby.moloScale
		local nearest, farthest = math.huge, 0
		for _, c in corners(box("molo", m, h, h, 0, 1)) do
			local lx, lz = localTo(islet, c[1], c[2])
			nearest = math.min(nearest, distance(lx, lz, 0, 0))
			farthest = math.max(farthest, distance(lx, lz, lobby.ring.x * islet.scale, lobby.ring.z * islet.scale))
		end
		expect(`lobby: molo {m.table}/{m.side} mimo okraj paluby`, nearest >= deck + 1, true)
		expect(`lobby: molo {m.table}/{m.side} uvnitř ohrady`, farthest <= lobby.ring.radius * islet.scale - 0.5, true)
		-- V souřadnicích stolu: molo u poloviny desky s mořem své strany, za okrajem desky.
		local mx, mz = rotate(-t.yaw, m.x - t.x, m.z - t.z)
		local seaZ = (if m.side == 1 then 1 else -1) * Config.PLATE_Z
		expect(`lobby: molo {m.table}/{m.side} naproti moři své strany`, math.abs(mz - seaZ) < 0.01, true)
		-- Za stolem na straně dál od chodníku: dál od konce lávky než stůl a za okrajem desky.
		local entryX, entryZ = rotate(islet.yaw, 0, deck)
		local ex, ez = islet.x + entryX, islet.z + entryZ
		local farther = distance(m.x, m.z, ex, ez) > distance(t.x, t.z, ex, ez) + 4
		expect(`lobby: molo {m.table}/{m.side} vně od stolu`, farther and math.abs(mx) - h > 4, true)
	end

	-- ---------- Nic se nepřekrývá ----------
	local solids: { Box } = {}
	for _, t in layout.tables do
		-- Stůl s židlemi.
		table.insert(solids, box(t.name, t, 4, Config.CHAIR_DISTANCE + 1.3, 0, 4.3))
	end
	for _, m in layout.molos do
		local h = 2.2 * lobby.moloScale
		table.insert(solids, box(`molo {m.table}/{m.side}`, m, h, h, 0, 2.5 * lobby.moloScale))
	end
	for _, b in layout.boards do
		for _, piece in signBoxes(`tabule {b.level}`, "level", b) do
			table.insert(solids, piece)
		end
	end
	for _, s in layout.signs do
		for _, piece in signBoxes(`cedulka {s.table}`, "small", s) do
			table.insert(solids, piece)
		end
	end
	-- Rozcestník: sloup a šipky (hrot natočený o 45° jako kvádr kolem něj).
	local post = layout.signpost
	local function pieceBox(name: string, p: any, yaw: number): Box
		local sx, sy = p.size[1], p.size[2]
		if p.roll then
			local d = (sx + sy) / math.sqrt(2)
			sx, sy = d, d
		end
		local x, z = rotate(yaw, p.at[1], p.at[3])
		return { name = name, x = post.x + x, z = post.z + z, yaw = yaw, hx = sx / 2, hz = p.size[3] / 2, y0 = p.at[2] - sy / 2, y1 = p.at[2] + sy / 2 }
	end
	local signpostBoxes: { Box } = {}
	for _, p in SignStyle.postPieces() do
		table.insert(signpostBoxes, pieceBox("rozcestník", p, 0))
	end
	for _, a in post.arrows do
		for _, p in SignStyle.arrowPieces(a.lift) do
			table.insert(signpostBoxes, pieceBox("rozcestník", p, a.yaw))
		end
	end
	for _, b in signpostBoxes do
		table.insert(solids, b)
	end
	local clash = {}
	for i = 1, #solids do
		for j = i + 1, #solids do
			if solids[i].name ~= solids[j].name and overlaps(solids[i], solids[j]) then
				table.insert(clash, `{solids[i].name} × {solids[j].name}`)
			end
		end
	end
	expect("lobby: nic se nepřekrývá", clash, {})
	-- Lávka a chodník k ní zůstanou volné.
	local blocked = {}
	for _, bridge in layout.bridges do
		local lane = box(`lávka {bridge.level}`, bridge, bridge.width / 2, bridge.length / 2, -1, 10)
		for _, s in solids do
			if overlaps(lane, s) then
				table.insert(blocked, `{lane.name} × {s.name}`)
			end
		end
	end
	expect("lobby: lávky volné", blocked, {})
	-- Volná cesta od lávky ke každému sedadlu (stůl s cílovou židlí cesta jen doplní k okraji).
	local paths = LobbyLayout.seatPaths(layout)
	local seats = {}
	for _, part in paths do
		local key = `{part.table}/{part.side}`
		seats[key] = (seats[key] or 0) + 1
	end
	local seatCount, tooLong = 0, {}
	for key, n in seats do
		seatCount += 1
		if n > 3 then
			table.insert(tooLong, key)
		end
	end
	expect("lobby: cesty ke 14 sedadlům, nejvýš tři úseky", { seatCount, tooLong }, { 14, {} })
	local stuck = {}
	for _, part in paths do
		local lane = box(`cesta {part.table}/{part.side}`, part, part.hx, part.hz, 0, 6)
		for _, s in solids do
			if s.name ~= part.table and overlaps(lane, s) then
				table.insert(stuck, `{lane.name} × {s.name}`)
			end
		end
		for _, wall in layout.walls do
			if overlaps(lane, box("stěna", wall, wall.length / 2, 0.3, -1, 15)) then
				table.insert(stuck, `{lane.name} × stěna`)
			end
		end
	end
	expect("lobby: cesty ke stolům volné", stuck, {})

	-- ---------- Rozcestník (rozcestnik) ----------
	do
		local data = serde.decode("json", fs.readFile("tests/scenare.json")).rozcestnik
		-- Každá šipka míří k lávce své obtížnosti (střed lávky z prostředního ostrůvku).
		local aims = {}
		for _, a in post.arrows do
			local bridge = nil
			for _, b in layout.bridges do
				if b.level == a.level then
					bridge = b
				end
			end
			local dx, dz = bridge.x - post.x, bridge.z - post.z
			local len = math.sqrt(dx * dx + dz * dz)
			local ax, az = rotate(a.yaw, 1, 0)
			aims[a.level] = (ax * dx + az * dz) / len >= math.cos(math.rad(data.odchylka))
		end
		expect("rozcestník: šipka ke každé lávce", aims, { true, true, true })
		-- Šipky nad hlavou a nad sebou bez překryvu (bez hrotů, ty míří jinam).
		local lowest, ranges = math.huge, {}
		for _, a in post.arrows do
			local lo, hi = math.huge, -math.huge
			for _, p in SignStyle.arrowPieces(a.lift) do
				local b = pieceBox("šipka", p, a.yaw)
				lowest = math.min(lowest, b.y0)
				if p.name ~= "Hrot" then
					lo, hi = math.min(lo, b.y0), math.max(hi, b.y1)
				end
			end
			table.insert(ranges, { lo, hi })
		end
		table.sort(ranges, function(p, q)
			return p[1] < q[1]
		end)
		local apart = true
		for i = 2, #ranges do
			apart = apart and ranges[i][1] >= ranges[i - 1][2]
		end
		expect("rozcestník: šipky nad hlavou", lowest >= data.spodek, true)
		expect("rozcestník: šipky se nepřekrývají", apart, true)
		local sloup = 0
		for _, p in SignStyle.postPieces() do
			sloup = math.max(sloup, p.at[2] + p.size[2] / 2)
		end
		expect("rozcestník: šipky nejsou nad vrcholem sloupu", ranges[#ranges][2] <= sloup, true)
		-- Místa příchodu daleko od sloupu.
		local near = math.huge
		for _, spot in SpawnSpots.layout() do
			near = math.min(near, distance(spot.x, spot.z, post.x, post.z))
		end
		expect("rozcestník: místa příchodu od sloupu", near >= data.odstup, true)
		-- Šipky i s hrotem končí uvnitř kružnice míst příchodu: nad cestou k lávkám nic nevisí.
		local farthest = 0
		for _, b in signpostBoxes do
			for _, c in corners(b) do
				farthest = math.max(farthest, distance(c[1], c[3] or c[2], post.x, post.z))
			end
		end
		expect("rozcestník: šipky nesahají nad místa příchodu", farthest <= Config.SPAWN_RADIUS - data.pred_mistem, true)
		-- Nejdelší nápis s hvězdami se vejde na šipku (odhad šířky písma 0,62 výšky).
		local a = Config.SIGNS.arrow
		local longest = 0
		for _, rows in data.nazvy do
			for _, row in rows do
				longest = math.max(longest, utf8.len(row[1]) + 1 + row[2])
			end
		end
		expect("rozcestník: nápis se vejde na šipku", a.textSize * 0.62 * longest <= a.length * 0.88, true)
		-- Vysoké díly modelu zátoky (strom, lampiony) mimo dosah šipek.
		local reach = Config.SIGNS.arrow.gap + Config.SIGNS.arrow.length + 2
		local model = serde.decode("json", fs.readFile("assets/models/zatoka.model.json"))
		local inReach = {}
		local function walk(node: any)
			local cf = node.properties and node.properties.CFrame
			if type(cf) == "table" and cf.CFrame then
				local p = cf.CFrame.position
				if p[2] > data.spodek - 1 and distance(p[1], p[3], post.x, post.z) < reach then
					table.insert(inReach, node.name)
				end
			end
			for _, child in node.children or {} do
				walk(child)
			end
		end
		walk(model)
		expect("rozcestník: strom a lampiony mimo dosah šipek", inReach, {})
		-- Výkon a texty.
		local parts = #SignStyle.postPieces() + #post.arrows * #SignStyle.arrowPieces(0)
		expect("rozcestník: nejvýš 24 dílů a 6 SurfaceGui", { parts <= data.dilu_nejvic, #post.arrows * 2 <= data.gui_nejvic }, { true, true })
		for lang, rows in data.nazvy do
			for level, row in rows do
				expect(`rozcestník {lang}: šipka {level}`, { Texts.packs[lang].LEVEL_NAMES[Config.TABLES[level].id], level }, row)
			end
		end
	end

	-- ---------- Tabule (tabule-v-zatoce) ----------
	do
		local data = serde.decode("json", fs.readFile("tests/scenare.json")).tabule
		-- Cedulky ani tabule nejsou nad deskou stolu (ani vysoko nad ní).
		local over = {}
		for _, t in layout.tables do
			local column = box(t.name, t, 4, Config.CHAIR_DISTANCE + 1.3, 0, 40)
			for _, s in solids do
				if s.name ~= t.name and (string.find(s.name, "^cedulka") or string.find(s.name, "^tabule")) and overlaps(column, s) then
					table.insert(over, `{s.name} nad {t.name}`)
				end
			end
		end
		expect("tabule: nic není nad deskou stolu", over, {})

		-- Z lávky a chodníku se cedulky a tabule obtížnosti nepřekrývají: obrys tabule (bez nohou)
		-- promítnutý z oka postavy nebo kamery leží nad obrysem cedulky, nebo vedle něj.
		local function outline(kind: any): (number, number, number)
			local half, low, high = 0, math.huge, -math.huge
			for _, p in SignStyle.pieces(kind) do
				if p.name ~= "Noha" and p.name ~= "Patka" then
					half = math.max(half, math.abs(p.at[1]) + p.size[1] / 2)
					low = math.min(low, p.at[2] - p.size[2] / 2)
					high = math.max(high, p.at[2] + p.size[2] / 2)
				end
			end
			return half, low, high
		end
		local signHalf, signLow, signHigh = outline("small")
		local boardHalf, boardLow, boardHigh = outline("level")
		local clashView = {}
		for _, islet in layout.islets do
			-- Cedulky ostrůvku v jeho místních souřadnicích (lávka přichází od +z).
			local own = {}
			for _, c in layout.signs do
				if tableOf[c.table].level == islet.level then
					local lx, lz = localTo(islet, c.x, c.z)
					table.insert(own, { x = lx, z = lz, name = c.table })
				end
			end
			for _, eye in data.oci do
				for _, vx in { -2, 0, 2 } do
					for vz = 3, islet.deck + 30, 1 do
						local d2 = vz - islet.boardZ
						local bx0, bx1 = (-boardHalf - vx) / d2, (boardHalf - vx) / d2
						local by0, by1 = (boardLow - eye) / d2, (boardHigh - eye) / d2
						for _, c in own do
							local d1 = vz - c.z - 0.3 -- oko před deskou cedulky
							local sx0, sx1 = (c.x - signHalf - vx) / d1, (c.x + signHalf - vx) / d1
							local sy0, sy1 = (signLow - eye) / d1, (signHigh - eye) / d1
							if sx0 < bx1 and bx0 < sx1 and sy0 < by1 and by0 < sy1 then
								table.insert(clashView, `oko {eye} v {vx},{vz} cedulka {c.name}`)
								break
							end
						end
					end
				end
			end
		end
		expect("tabule: z lávky se cedulky a tabule obtížnosti nepřekrývají", if #clashView > 0 then { clashView[1], #clashView } else {}, {})

		-- Tabule obtížnosti čelem k lávce, žebříček čelem k místu Start.
		local function faces(spot: any, tx: number, tz: number): boolean
			local fx, fz = -math.sin(spot.yaw), -math.cos(spot.yaw)
			local dx, dz = tx - spot.x, tz - spot.z
			return (fx * dx + fz * dz) / math.sqrt(dx * dx + dz * dz) > 0.99
		end
		local facing = {}
		for _, b in layout.boards do
			local islet = isletOf[b.level]
			facing[b.level] = faces(b, islet.x * 0.5, islet.z * 0.5) -- polovina cesty ke středu zátoky leží na lávce
		end
		expect("tabule: obtížnosti čelem k lávce", facing, { true, true, true })
		local model = serde.decode("json", fs.readFile("assets/models/zatoka.model.json"))
		local startAt = nil
		for _, child in model.children do
			if child.name == "Start" then
				startAt = child.properties.CFrame.CFrame.position
			end
		end
		expect("tabule: Config.LOBBY.start je místo Start v modelu", { lobby.start[1], lobby.start[2] }, { startAt[1], startAt[3] })
		expect("tabule: žebříček čelem ke startu", faces(layout.board, lobby.start[1], lobby.start[2]), true)

		-- Výkon: díly a SurfaceGui všech tabulí dohromady.
		local parts = #layout.boards * #SignStyle.pieces("level") + #SignStyle.pieces("board") + #layout.signs * #SignStyle.pieces("small")
		local guis = #layout.boards * SignStyle.guiCount("level") + SignStyle.guiCount("board") + #layout.signs * SignStyle.guiCount("small")
		expect("tabule: nejvýš 200 dílů a 24 SurfaceGui", { parts <= data.dilu_nejvic, guis <= data.gui_nejvic }, { true, true })
		expect("tabule: písmo nápisu 2,4 studu", SignStyle.TITLE_SIZE >= data.pismo, true)
		expect("tabule: nápis se vejde na šířku", SignStyle.TITLE_SIZE * 0.62 * 7 <= SignStyle.KINDS.level.width - 1, true)
		for code, color in data.lista do
			expect(`tabule: lišta cedulky {code}`, TableSign.color(code), color)
		end
		expect("tabule: barvy existují", { SignStyle.COLORS.green ~= nil, SignStyle.COLORS.yellow ~= nil, SignStyle.COLORS.gray ~= nil }, { true, true, true })
		for lang, rows in data.nazvy do
			for level, row in rows do
				local pack = Texts.packs[lang]
				expect(`tabule {lang}: obtížnost {level}`, { pack.LEVEL_NAMES[Config.TABLES[level].id], pack.levelCoins(Config.TABLES[level].coins) }, row)
			end
		end
		for lang, rows in data.mine do
			for _, row in rows do
				expect(`tabule {lang}: vlastní řádek {row[1]}/{row[2]}`, Texts.packs[lang].boardMine(row[1], row[2]), row[3])
			end
		end
	end
	-- Mola nestojí ve stěně ohrady.
	local inWall = {}
	for _, m in layout.molos do
		local h = 2.2 * lobby.moloScale
		for _, wall in layout.walls do
			if overlaps(box("molo", m, h, h, 0, 1), box("stěna", wall, wall.length / 2, 0.3, -1, 15)) then
				table.insert(inWall, `molo {m.table}/{m.side}`)
			end
		end
	end
	expect("lobby: mola mimo stěny", inWall, {})
	-- Lodě na obou molech stolu míří proti sobě.
	local moloYaw = {}
	for _, m in layout.molos do
		moloYaw[m.table .. "/" .. m.side] = m.yaw
	end
	for _, t in layout.tables do
		local diff = (moloYaw[t.name .. "/2"] - moloYaw[t.name .. "/1"]) % (2 * math.pi)
		expect(`lobby: lodě na molech {t.name} proti sobě`, math.abs(diff - math.pi) < 1e-6, true)
	end

	-- ---------- Lávky ----------
	for _, bridge in layout.bridges do
		local islet = isletOf[bridge.level]
		local ax, az = rotate(bridge.yaw, 0, bridge.length / 2)
		local bx, bz = rotate(bridge.yaw, 0, -bridge.length / 2)
		local nearCenter = distance(bridge.x + ax, bridge.z + az, 0, 0)
		local nearIslet = distance(bridge.x + bx, bridge.z + bz, islet.x, islet.z)
		expect(`lobby: lávka {bridge.level} začíná na prostřední palubě`, nearCenter < lobby.deckRadius, true)
		expect(`lobby: lávka {bridge.level} končí na palubě ostrůvku`, nearIslet < islet.deck, true)
	end

	-- Žádná stěna nevede přes lávku a kolem každé lávky jsou stěny z obou stran.
	local crossing = {}
	for _, wall in layout.walls do
		local w = box("stěna", wall, wall.length / 2, 0.3, -1, 15)
		for _, bridge in layout.bridges do
			local lane = box("lávka", bridge, bridge.width / 2 - 0.4, bridge.length / 2 + 2, -1, 15)
			if overlaps(w, lane) then
				table.insert(crossing, `{math.round(wall.x)},{math.round(wall.z)}`)
			end
		end
	end
	expect("lobby: stěny nepřekáží na lávkách", crossing, {})
	for _, bridge in layout.bridges do
		for _, sideU in { -1, 1 } do
			-- Bod nad vodou uprostřed lávky, kousek vedle ní: přes stěnu se do něj nesmí dojít z lávky.
			local ox, oz = rotate(bridge.yaw, sideU * (bridge.width / 2 + 1), 0)
			local cx, cz = bridge.x, bridge.z
			local guarded = false
			for _, wall in layout.walls do
				local w = box("stěna", wall, wall.length / 2, 0.3, -1, 15)
				if hits({ cx, 1, cz }, { cx + ox, 1, cz + oz }, w) then
					guarded = true
				end
			end
			expect(`lobby: lávka {bridge.level} má stěnu na straně {sideU}`, guarded, true)
		end
	end
	-- Ohrada ostrůvků nemá jiné mezery než lávky: z paluby se do vody nedojde.
	for i, ring in layout.rings do
		local holes = 0
		for k = 0, 71 do
			local a = 2 * math.pi * (k + 0.5) / 72
			local from = { ring.x, 1, ring.z }
			local to = { ring.x + (ring.radius + 1) * math.cos(a), 1, ring.z + (ring.radius + 1) * math.sin(a) }
			local stopped = false
			for _, wall in layout.walls do
				if hits(from, to, box("stěna", wall, wall.length / 2, 0.3, -1, 15)) then
					stopped = true
					break
				end
			end
			if not stopped then
				holes += 1
			end
		end
		-- Prostřední ostrůvek má tři lávky, ostatní jednu. Lávka 6 studů je na obvodu nejvýš 2 paprsky z 72.
		local bridges = if i == 1 then 3 else 1
		expect(`lobby: ohrada {i} bez děr`, holes <= bridges * 2, true)
	end

	-- ---------- Výhled od stolu ----------
	-- Kamera stojí ve směru CAMERA_OFFSET → CAMERA_TARGET od středu desky ve vzdálenosti 8 až 25
	-- a CameraController ji ještě trochu posune. Mezi kamerou a rohy desky nesmí nic být.
	local function v3(list: { number }): { number }
		return { list[1], list[2], list[3] }
	end
	local enemyFrom, enemyTo = v3(Config.CAMERA_OFFSET), v3(Config.CAMERA_TARGET)
	local ownFrom, ownTo = v3(Config.CAMERA_OWN_OFFSET), v3(Config.CAMERA_OWN_TARGET)
	local blockers: { Box } = {}
	for _, s in solids do
		if not string.find(s.name, "^Stul") then
			table.insert(blockers, s)
		end
	end
	local views = {}
	for _, t in layout.tables do
		for side = 1, 2 do
			for _, own in { false, true } do
				local from, to = if own then ownFrom else enemyFrom, if own then ownTo else enemyTo
				local dx, dy, dz = to[1] - from[1], to[2] - from[2], to[3] - from[3]
				local len = math.sqrt(dx * dx + dy * dy + dz * dz)
				dx, dy, dz = dx / len, dy / len, dz / len
				local cz = if own then Config.PLATE_Z else -Config.PLATE_Z
				local flip = if side == 2 then -1 else 1
				local function world(x: number, y: number, z: number): { number }
					local wx, wz = rotate(t.yaw, x * flip, z * flip)
					return { t.x + wx, y, t.z + wz }
				end
				for _, dist in { 8, 12, 16, 20, 25 } do
					for _, shift in { -3, 0, 3 } do
						local camera = world(shift, Config.PLATE_TOP - dy * dist, cz - dz * dist)
						for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
							local corner = world(c[1] * half, Config.PLATE_TOP, cz + c[2] * half)
							for _, b in blockers do
								if hits(camera, corner, b) then
									views[`{t.name}/{side}/{b.name}`] = true
								end
							end
							-- Jiný stůl.
							for _, other in layout.tables do
								if other ~= t then
									local ob = box(other.name, other, 4, Config.CHAIR_DISTANCE + 1.3, 0, 4.3)
									if hits(camera, corner, ob) then
										views[`{t.name}/{side}/{other.name}`] = true
									end
								end
							end
						end
					end
				end
			end
		end
	end
	local blockedViews = {}
	for k in views do
		table.insert(blockedViews, k)
	end
	table.sort(blockedViews)
	expect("lobby: od stolu je vidět celá deska", blockedViews, {})

	-- ---------- Okolí ----------
	-- Písek ostrůvku sahá nejvýš 24,5 · scale + 3 studů od středu (poloměr 23,6 a výběžky krát scale).
	local hills = {
		{ x = -15 + layout.lighthouseShift.x, z = -90 + layout.lighthouseShift.z, r = 18, name = "maják" },
		{ x = -105, z = -78, r = 20, name = "kopec na západě" },
		{ x = 30, z = 88, r = 17, name = "kopec na jihu" },
	}
	for _, islet in layout.islets do
		local sand = 24.5 * islet.scale + 3
		for _, hill in hills do
			local gap = distance(islet.x, islet.z, hill.x, hill.z) - sand - hill.r
			expect(`lobby: ostrůvek {islet.level} daleko od: {hill.name}`, gap > 5, true)
		end
		local gap = distance(islet.x, islet.z, 0, 0) - sand - 25.7
		expect(`lobby: mezi ostrůvkem {islet.level} a středem je voda`, gap > 3, true)
	end
	-- Tabule žebříčku stojí na písku středu, mimo lávky.
	local board = layout.board
	expect("lobby: tabule na písku", distance(board.x, board.z, lobby.ring.x, lobby.ring.z) < lobby.ring.radius - 2, true)
	local boardBox = box("tabule", board, 6, 0.5, 0, 10)
	local onBridge = false
	for _, bridge in layout.bridges do
		if overlaps(boardBox, box("lávka", bridge, bridge.width / 2 + 1, bridge.length / 2 + 2, -1, 10)) then
			onBridge = true
		end
	end
	expect("lobby: tabule mimo lávky", onBridge, false)

	-- ---------- Cedulka ----------
	local data = serde.decode("json", fs.readFile("tests/scenare.json"))
	for _, c in data.cedulka.stavy do
		local status: TableSign.Status = {
			seated = c.sedi,
			phase = c.faze,
			vsComputer = c.pocitac,
			placed = c.polozeno,
			bots = c.boti,
			names = c.jmena,
			stays = c.dosedi == true,
		}
		expect(`cedulka: {c.nazev}: text`, Texts.SIGN[TableSign.code(status)], c.text)
		expect(`cedulka: {c.nazev}: mola`, { TableSign.ships(status, 1), TableSign.ships(status, 2) }, c.mola)
		expect(`cedulka: {c.nazev}: postava`, TableSign.computerSeats(status), c.postava)
	end
	local function sample(placed: { number }, name: string): TableSign.Status
		return {
			seated = { true, false },
			phase = "placing",
			vsComputer = true,
			placed = { placed, {} },
			bots = { false, true },
			names = { "", name },
		}
	end
	expect(
		"cedulka: stejný stav, stejný podpis",
		TableSign.signature(sample({ 3, 2 }, "krab")),
		TableSign.signature(sample({ 2, 3 }, "krab"))
	)
	expect(
		"cedulka: jiná postava, jiný podpis",
		TableSign.signature(sample({}, "krab")) ~= TableSign.signature(sample({}, "tulen")),
		true
	)

	-- ---------- Jména postavy počítače ----------
	expect("postava: aspoň 8 jmen", #ComputerCaptain.KEYS >= 8, true)
	for code, pack in Texts.packs do
		local seen = {}
		for _, key in ComputerCaptain.KEYS do
			local name = pack.CAPTAINS[key]
			expect(`postava {code}: {key} má jméno`, type(name), "string")
			if type(name) == "string" then
				expect(`postava {code}: {name} bez mezery na kraji a bez (AI)`, name == string.gsub(name, "^%s+", "") and not string.find(name, "AI", 1, true), true)
				expect(`postava {code}: {name} jen jednou`, seen[name], nil)
				seen[name] = true
			end
		end
	end
	expect("postava: jméno s (AI)", Texts.packs.cs.captain("kosatka"), "Kapitán Kosatka (AI)")
	expect("postava: výběr ze seznamu", ComputerCaptain.pick(function(_a: number, b: number): number
		return b
	end), ComputerCaptain.KEYS[#ComputerCaptain.KEYS])
	expect("cedulka: volný stůl", TableSign.code(TableSign.free()), "free")
	for _, code in TableSign.CODES do
		for lang, pack in Texts.packs do
			expect(`cedulka {lang}: text pro {code}`, type(pack.SIGN[code]), "string")
		end
	end

	-- Místa pro příchod (plna-zatoka): na palubě prostředního ostrůvku, uvnitř ohrady, mimo strom
	-- a maják, každá dvě aspoň SPAWN_GAP od sebe.
	do
		local lobby = Config.LOBBY
		local spots = SpawnSpots.layout()
		local obstacles = {}
		local model = serde.decode("json", fs.readFile("assets/models/zatoka.model.json"))
		for _, group in model.children do
			if group.name == "Strom" or group.name == "Koruna" or group.name == "Majak" then
				local shift = if group.name == "Majak" then lobby.lighthouseShift else { 0, 0 }
				for _, part in group.children do
					local cf = part.properties and part.properties.CFrame
					if cf then
						local p = cf.CFrame.position
						table.insert(obstacles, { name = group.name, x = p[1] + shift[1], z = p[3] + shift[2] })
					end
				end
			end
		end
		local bad = {}
		for i, spot in spots do
			local fromCenter = distance(spot.x, spot.z, 0, 0)
			if fromCenter > lobby.deckRadius - 2 then
				table.insert(bad, `{i}: mimo palubu`)
			end
			if distance(spot.x, spot.z, lobby.ring.x, lobby.ring.z) > lobby.ring.radius - 2 then
				table.insert(bad, `{i}: mimo ohradu`)
			end
			for _, o in obstacles do
				if distance(spot.x, spot.z, o.x, o.z) < Config.SPAWN_GAP then
					table.insert(bad, `{i}: u {o.name}`)
				end
			end
			for j = i + 1, #spots do
				if distance(spot.x, spot.z, spots[j].x, spots[j].z) < Config.SPAWN_GAP then
					table.insert(bad, `{i} a {j} blízko`)
				end
			end
		end
		expect("příchod: 12 míst na palubě, mimo strom a maják, aspoň 3 study od sebe", { #spots, #obstacles > 0, bad }, { 12, true, {} })

		-- 11 obsazených: dvanáctý dostane jediné volné místo.
		local others = {}
		for i = 1, 11 do
			table.insert(others, spots[i + 1])
		end
		expect("příchod: s 11 postavami jediné volné místo", SpawnSpots.pick(spots, others), spots[1])

		-- 12 postav najednou: každá na jiném místě.
		local placed = {}
		for _ = 1, 12 do
			table.insert(placed, SpawnSpots.pick(spots, placed))
		end
		local closest = math.huge
		for i = 1, #placed do
			for j = i + 1, #placed do
				closest = math.min(closest, distance(placed[i].x, placed[i].z, placed[j].x, placed[j].z))
			end
		end
		expect("příchod: 12 postav po sobě aspoň 3 study od sebe", closest >= Config.SPAWN_GAP, true)

		-- Všechna místa obsazená: nová postava na místo nejdál od ostatních.
		local crowd = table.clone(spots)
		table.insert(crowd, { x = spots[1].x + 0.5, z = spots[1].z })
		table.remove(crowd, 5)
		table.insert(crowd, { x = spots[5].x + 2, z = spots[5].z })
		expect("příchod: plno, místo nejdál od ostatních", SpawnSpots.pick(spots, crowd), spots[5])
	end
end
