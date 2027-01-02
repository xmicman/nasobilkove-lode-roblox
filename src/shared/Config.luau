--!strict
-- Všechna čísla, která se můžou ladit, jsou jen tady.
return table.freeze({
	GRID_SIZE = 10,
	SHIP_LENGTHS = { 3, 2, 2 },
	PLACING_SECONDS = 90,
	HIT_COINS = 10,
	WIN_COINS = 50,
	DAILY_COINS = 100,
	DAILY_SHOTS = 3,
	WEEK_COINS = 300,
	-- Ukládání postupu hráče (DataStore). Změna názvu úložiště začne všem od nuly.
	PROFILE_STORE = "Progress_v1",
	PROFILE_SAVE_SECONDS = 60, -- nejpozději po kolika sekundách od změny se ukládá
	PROFILE_RETRY = 10, -- za kolik sekund zkusit znovu nepovedené načtení nebo uložení
	PROFILE_CLOSE_RETRY = 2, -- při vypínání serveru: za kolik sekund zkusit znovu nepovedené uložení
	PROFILE_CLOSE_SECONDS = 25, -- při vypínání serveru: jak dlouho nejvýš čekat na uložení (Roblox dává 30 s)
	-- Barvy moře za mince, v pořadí nabídky. Modré moře má každý od začátku.
	SEA_COLORS = {
		{ id = "modre", price = 0 },
		{ id = "bonbony", price = 200 },
		{ id = "koral", price = 600 },
		{ id = "perlet", price = 1500 },
	},
	PURCHASE_COOLDOWN = 0.5, -- nejkratší doba mezi dvěma nákupy jednoho hráče
	-- Nastavení hráče: výchozí hodnoty pro nového hráče i starší uložený postup. Zvuk v nastavení
	-- není, hlasitost si hráč řídí v nabídce Robloxu.
	-- effects: "all" (vše) | "fewer" (méně), view: "grid" (Mřížka) | "table" (3D stůl, jen dotykové).
	SETTINGS_DEFAULT = { effects = "all", view = "grid", language = "auto", music = "on" }, -- language: auto = podle Robloxu a zařízení
	ROTATE_SECONDS = 0.25, -- jak dlouho se otáčí loď na tlačítku Otočit (s méně efekty hned)
	SETTINGS_COOLDOWN = 0.5, -- nejkratší doba mezi dvěma změnami nastavení odeslanými serveru
	-- Žebříček (OrderedDataStore). Změna názvu začne žebříček od nuly.
	-- Značky (CollectionService) pro texty ve světě, které klient přeloží (WorldTexts).
	TAG_SIGN = "NasobilkoveCedulka",
	TAG_CAPTAIN = "NasobilkovyPocitac",
	TAG_BOARD = "NasobilkovaTabule",
	TAG_LEVEL_BOARD = "NasobilkovaTabuleObtiznosti", -- SurfaceGui tabule obtížnosti, atribut Level má její model
	TAG_SIGNPOST = "NasobilkovyRozcestnik", -- SurfaceGui šipky rozcestníku, atribut Level má model šipky
	LEADERBOARD_WINS = "Wins_v1",
	LEADERBOARD_COINS = "Coins_v1",
	LEADERBOARD_SIZE = 10,
	LEADERBOARD_REFRESH = 60, -- po kolika sekundách se tabule obnoví
	-- Tabule v zátoce: x, z ve studech od středu prostředního ostrůvku (u ručního stolu GameTable
	-- od středu stolu). Stojí na písku mimo lávky a je otočená ke středu.
	LEADERBOARD_SPOT = { -15, 12 },
	-- Tabule v zátoce jednoho stylu (SignStyle, SignBoard): barvy hex, rozměry ve studech.
	SIGNS = {
		colors = {
			face = "173a5c", -- plocha
			outline = "14182a", -- obrys písma a okraj medailonu
			text = "ffffff",
			frame = "d9843a", -- teplý oranžový dřevěný rám
			corner = "ffc928", -- žluté rohy
			foot = "1f8fe0", -- modré patky
			medal = "ffc928", -- žlutý medailon
			green = "5fd11f",
			blue = "1f8fe0",
			purple = "8b4fd8",
			yellow = "ffc928",
			gray = "8a93a6",
			mine = "2e9e3a", -- řádek s vlastním výsledkem na žebříčku
			coin = "ffc928",
			coinEdge = "c98a00", -- vnitřní kroužek mince
		},
		levelBars = { "green", "blue", "purple" }, -- horní lišta tabule obtížnosti 1, 2, 3
		-- Druhy tabulí: plocha width × height, spodní hrana lift nad zemí, rám, lišta, rohy,
		-- medailon (průměr), nohy (místní x) s patkami.
		level = { width = 12, height = 7, lift = 5, frame = 0.5, bar = 1, corner = 0.9, medal = 3.2, legs = { -4.5, 4.5 }, foot = 1.6, twoSided = false },
		board = { width = 12, height = 8, lift = 1.2, frame = 0.5, bar = 1, corner = 0.9, medal = 3.2, legs = { -4.5, 4.5 }, foot = 1.6, twoSided = false },
		small = { width = 6, height = 1.8, frame = 0.25, bar = 0.5, corner = 0.5, legs = { 0 }, foot = 1.2 },
		-- Rozcestník uprostřed prostředního ostrůvku (rozcestnik): sloup a šipka ke každé obtížnosti.
		-- Šipka: plocha length × height od gap za sloupem, spodní hrana lifts[obtížnost], hrot z kosočtverce.
		arrow = {
			length = 5.5, -- šipka i s hrotem končí uvnitř kružnice míst příchodu (SPAWN_RADIUS)
			height = 1.1,
			frame = 0.2,
			bar = 0.4,
			gap = 0.4,
			lifts = { 7, 8.7, 10.4 }, -- Lehký, Střední, Těžký; odstup víc než výška šipky s lištou
			post = 0.5, -- hrana sloupu
			top = 11.8, -- výška sloupu
			foot = 1.2, -- patka sloupu
			cap = 0.7, -- žlutá kostka na vrcholu
			textSize = 0.7, -- písmo nápisu na šipce ve studech
		},
		pixels = 50, -- SurfaceGui: bodů na stud
		titleSize = 2.4, -- písmo nápisu na tabuli obtížnosti (čitelné z konce lávky, asi 66 studů)
		subtitleSize = 1.6, -- mince a „× 2“ pod nápisem
		maxDistance = 120, -- SurfaceGui cedulek se dál nekreslí
	},
	-- Denní úkol: pořadí řad násobilky, den = počet dnů od 1. 1. 1970 v UTC.
	DAILY_ROWS = { 2, 5, 3, 4, 6, 9, 7, 8 },
	-- Stůl ve světě. Délky ve studech vůči středu stolu na podlaze (pivot modelu GameTable).
	-- Hráč na straně 1 sedí u kladné osy Z, na straně 2 u záporné (stůl otočený o 180°).
	COVE_SPOT = { 0, -20 }, -- x, z středu zátoky (prostřední ostrůvek), když ve Workspace žádná není
	CHAIR_DISTANCE = 8.8, -- jak daleko od středu stolu stojí židle
	SEAT_HEIGHT = 1.8, -- střed neviditelného sedadla nad podlahou židle
	CELL_STEP = 0.55, -- vzdálenost sousedních políček
	-- Mřížka 11 × 11 (čísla a moře) leží uprostřed desky, kolem je rám půl políčka.
	BOARD_LEFT = -2.75, -- x sloupce s čísly řádků u strany 1 (strana 2 je má o 10 kroků dál, na druhé straně)
	BOARD_TOP = { -6.35, 0.85 }, -- z řádku s čísly sloupců na desce 1 a 2 u strany 1
	PLATE_TOP = 3.112, -- výška horní plochy desky s mřížkou
	-- Kamera u sedícího hráče na straně 1. Body určují jen směr pohledu (sklon asi 60°),
	-- vzdálenost a posun dopočítá CameraController, aby deska ležela ve volné části obrazovky.
	CAMERA_OFFSET = { 0, 9.5, 2.5 }, -- pohled na moře soupeře: odkud
	CAMERA_TARGET = { 0, 3.1, -1 }, -- kam
	CAMERA_OWN_OFFSET = { 0, 9.5, 9.5 }, -- pohled na vlastní moře (rozmísťování, střílí soupeř)
	CAMERA_OWN_TARGET = { 0, 3.1, 6 },
	-- Zorný úhel kamery u stolu (svisle, stupně). Běžná kamera má 70.
	-- Deska mimo střed obrazovky (telefon na šířku: vlevo vedle panelu) se v perspektivě zkosí
	-- o úhel úměrný zornému úhlu, proto tam ještě užší: při 12° je zkosení asi 3° (při 70° asi 17°).
	CAMERA_FOV = 30,
	CAMERA_FOV_SIDE = 12,
	CAMERA_SIDE_OFFSET = 0.05, -- od jakého posunu středu volné plochy (podíl šířky) je deska „mimo střed“
	CAMERA_FILL = 1, -- jakou část volné plochy obrazovky deska zabere (deska je i s okrajovými čísly)
	-- Číslo na políčku moře: podíl výšky políčka a největší písmo, se zesvětlením roste.
	CELL_TEXT = {
		height = 0.74, -- výška čísla bez zesvětlení (podíl políčka)
		grow = 0.06, -- o kolik výška roste s každým stupněm zesvětlení
		surfaceMax = 38, -- největší písmo na 3D stole
		surfaceGrow = 5,
		flatMax = 22, -- největší písmo na ploché mřížce
		flatGrow = 3,
	},
	HALO_SIZE = 1.05, -- obrys políček posledního výstřelu jako díl políčka (hladina i telefon)
	HALO_BLINK = 0.3, -- délka jednoho bliknutí po dopadu v sekundách
	HALO_BLINKS = 3, -- kolikrát svatozář po dopadu blikne
	PLATE_SIZE = 6.6, -- strana desky s mřížkou
	PLATE_Z = 3.6, -- vzdálenost středu desky od středu stolu (moře soupeře u strany 1 je v -Z)
	CAMERA_SECONDS = 0.6, -- délka plynulého přesunu kamery
	CAMERA_BEHIND = 10, -- návrat kamery: kolik za záda postavy
	CAMERA_ABOVE = 4, -- návrat kamery: kolik nad postavu
	BAND_WIDTH = 0.9, -- šířka pruhu jako díl políčka
	BAND_HEIGHT = 0.01, -- tloušťka pruhu nad deskou
	MARKER_LIFT = 0.015, -- o kolik je dno lodi nad deskou (hladina leží pod ním)
	PICK_LIFT = 0.02, -- rovina pro klepnutí nad deskou jako díl políčka (hladina)
	DIM_TRANSPARENCY = 0.6, -- políčka mimo zamířený obdélník
	VALUE_LIFT = 0.33, -- dřív hodnota na kouli, hodnoty jsou teď na hladině; smaže se při úklidu
	SHIP_DECK = 0.36, -- výška paluby lodi jako díl políčka, značky a hodnoty na lodi leží nad ní
	SUNK_SHADE = 0.6, -- jas barev vraku potopené lodi (1 = beze změny)
	-- Moře na deskách (SeaSurface): hladina je jeden tenký díl se SurfaceGui nad každou deskou.
	SEA_LIFT = 0.006, -- o kolik je hladina nad deskou ve studech
	SEA_PIXELS = 100, -- body SurfaceGui na stud, určují ostrost čísel
	SEA_LIGHT = 0, -- jak moc světlo ve scéně ovlivní barvy hladiny (0 až 1)
	SEA_DRIFT_SECONDS = 7, -- jeden pomalý posun vlnek hladiny tam (a stejně dlouho zpátky)
	WRECK_TILT = 14, -- náklon vraku potopené lodi ve stupních
	WRECK_SINK = 0.12, -- o kolik studů vrak klesne
	FOE_SHIP_TRANSPARENCY = 0.5, -- lodě soupeře ukázané po konci partie
	PHONE_SHORT_SIDE = 500, -- kratší strana obrazovky telefonu je pod touto hodnotou
	FLAT_PADDING = 4, -- okraj ploché mřížky v bodech
	-- Partie
	BOT_DELAY = 4, -- za kolik sekund po předání tahu vystřelí počítač (po efektu, zdržení a přesunu kamery)
	OWN_SEA_SECONDS = 10, -- jak dlouho na vlastním tahu jde prohlížet vlastní moře, pak zpět na střelbu
	TURN_WARN = 60, -- partie dvou hráčů: po kolika sekundách bez výstřelu přijde upozornění
	TURN_FORFEIT = 60, -- za kolik dalších sekund tah propadne
	FORFEITS_TO_BOT = 3, -- po kolikátém propadnutí za hráče dohraje počítač
	FIRE_COOLDOWN = 0.5, -- nejkratší doba mezi dvěma výstřely jednoho hráče
	ACTION_COOLDOWN = 0.1, -- nejkratší doba mezi ostatními úkony hráče
	-- Měření hry přes AnalyticsService (Measure, MeasureService, docs/mereni.md). Jen kódy, žádné osobní údaje.
	MEASURE = {
		-- Trychtýř první hry (onboarding): krok i má název steps[i].
		steps = { "Prichod", "Usednuti", "PrvniLod", "VsechnyLode", "PrvniVystrel", "PrvniZasah", "DohranaPartie", "DruhaPartie" },
		events = {
			start = "ZacatekPartie",
			finish = "KonecPartie",
			left = "OdchodUprostred",
			mistakes = "ChybnyVysledek",
			album = "OtevreniAlba",
			tutorial = "Tutorial",
		},
		levels = { "Obtížnost - 1", "Obtížnost - 2", "Obtížnost - 3" },
		foes = { computer = "Soupeř - počítač", player = "Soupeř - hráč" },
		phases = { placing = "Fáze - rozmísťování", battle = "Fáze - souboj" },
		-- Událost Tutorial: jak skončil a odkud se spustil.
		tutorialEnds = { done = "Konec - dokončený", closed = "Konec - zavřený", unfinished = "Konec - nedokončený" },
		tutorialOrigins = { new = "Spuštění - nový hráč", again = "Spuštění - Nastavení" },
		maxMistakes = 200, -- nejvyšší počet chybných výsledků za partii, který server přijme
		albumCooldown = 10, -- otevření alba se měří nejvýš jednou za tolik sekund
		reportCooldown = 1, -- hlášení chybných výsledků od klienta nejdřív po tolika sekundách od předchozího
	},
	-- Tutoriál v první partii (tutorial): kroky v tomhle pořadí, krok i má v uloženém stavu bit 2^(i - 1).
	TUTORIAL = {
		steps = { "sedni", "schovej", "zacni", "vyber", "napis", "vystrel", "mista", "trefa" },
		infoSeconds = 4, -- jak dlouho po dopadu prvního výstřelu zůstane věta o počtu míst
		reportCooldown = 0.2, -- nejkratší doba mezi dvěma hlášeními tutoriálu od klienta
		arrowSize = 40, -- šipka na obrazovce v bodech
		bob = 6, -- o kolik bodů se šipka pohupuje (jen s Efekty „vše“)
		bobWorld = 0.4, -- o kolik studů se pohupuje šipka nad stolem
		bobPeriod = 1, -- perioda pohupování v sekundách
		tableHeight = 6, -- výška šipky nad středem stolu ve studech
		tableRefresh = 1, -- jak často se hledá nejbližší volný stůl (s)
		barWidth = 0.6, -- pruh s větou mimo stůl: nejvýš tolik šířky obrazovky
		closeTouch = 44, -- dotyková plocha křížku
		closeIcon = 20, -- viditelný křížek
		barTop = 100, -- pruh s větou mimo stůl: odstup od horního okraje pod ikonami Album a Nastavení
		barHeight = 52,
		gap = 6, -- mezera mezi hrotem šipky a cílem
	},
	-- Efekt výstřelu (ShotTimeline a ShotFx na klientovi), časy v sekundách od výstřelu.
	SHOT_FLIGHT = 1, -- let střely, pak dopad první dvojice a × b (a nejvýš b)
	SHOT_PAIR_GAP = 0.2, -- o kolik později dopadne druhá dvojice čísla (24: 3 × 8, pak 4 × 6)
	SHOT_MIRROR_GAP = 0.4, -- o kolik později dopadne zrcadlové políčko b × a
	SHOT_SETTLE = 0.6, -- jak dlouho po posledním dopadu efekt doběhne
	SHOT_END = 2.2, -- nejpozději tehdy efekt skončí a ukáže se zpráva
	CAPTAIN_STAY = 3, -- jak dlouho po konci partie sedí postava počítače (musí být víc než SHOT_END)
	SHOT_ARC = 2.5, -- výška oblouku letu ve studech
	CAMERA_HOLD = 1, -- jak dlouho po konci efektu kamera zůstane na moři, kam se střílelo
	SHOT_SHAKE = 0.2, -- otřes kamery při zásahu
	SHAKE_SIZE = 0.08, -- největší posun kamery při otřesu ve studech
	SINK_SECONDS = 1, -- potopení: loď se nakloní a klesne do polohy vraku
	SUPER_BOMB_SECONDS = 1, -- jak dlouho je nad stolem nápis „Super-bomba!“
	MISSILE_SIZE = 1, -- délka střely jako díl políčka
	DIAGONAL_FLASH = 0.3, -- záblesk políčka na úhlopříčce při dopadu
	CONFETTI_SECONDS = 3, -- jak dlouho po výhře padají konfety
	FOG_CLEAR = 1.2, -- za jak dlouho se mlha na začátku souboje rozestoupí
	-- Písmo nadpisů a tlačítek: rodina z obsahu Robloxu a řez (Enum.FontWeight). Musí mít česká písmena.
	FONT_TITLE = { family = "rbxasset://fonts/families/Nunito.json", weight = "Heavy" },
	-- Písmo rozhraní ve stylu Robloxu (UiTheme). Kdyby řez nebo česká písmena chyběly, dát sem FONT_TITLE.
	FONT_UI = { family = "rbxasset://fonts/families/Montserrat.json", weight = "Heavy" },
	PRESS_SCALE = 0.94, -- jak moc se tlačítko při stisku zmenší
	LEAVE_GAP = 12, -- mezera mezi Odejít a hlavní akcí (Hrát, Hrát znovu) v bodech
	-- Zvuky (SoundFx na klientovi). Prázdné id = zvuk se přeskočí, dokud se nenahraje vlastní.
	-- speed je PlaybackSpeed: nižší zní hlouběji (super-bomba se zástupnými zvuky).
	-- Textury částic nahrané na Roblox (kopie textur ze Studia), aby fungovaly i ve webové verzi.
	PARTICLES = {
		fire = "rbxassetid://108220801830795", -- plameny na zasaženém políčku
		smoke = "rbxassetid://74674468817806", -- kouř potápějící se lodi
		sparks = "rbxassetid://99036916687503", -- jiskry výbuchu
	},
	PARTICLE_PULSE = 0.1, -- plameny a kouř se vypouštějí po dávkách v tomto odstupu (webová verze neumí trvalé)
	SOUND_MAX_SAME = 2, -- kolik stejných zvuků smí hrát najednou
	SOUND_VOLUME = 0.6,
	-- Hudba (hudba, MusicPlan, Music): jen klient, skladby z Creator Store s licencí Robloxu.
	-- Prázdné id = skladba chybí, hra hraje bez ní.
	MUSIC = {
		bay = "1839223117", -- v zátoce (hráč nesedí): Future Victory (APM Music), vybral autor
		table = "1839736936", -- u stolu: Grab Your Sword (APM Music), bitevní nálada, vybral autor
		win = "1836077174", -- jednou po výhře: Triumphant And Ceremonial (APM Music), vybral autor
		volume = 0.3, -- hlasitost hudby (zvuky hry mají SOUND_VOLUME)
		winVolume = 0.45, -- hlasitost vítězné písničky
		fade = 1.5, -- prolnutí skladeb a ztišení po vypnutí v sekundách
		duck = 0.5, -- násobek hlasitosti během letu rakety a dopadu
	},
	SOUNDS = {
		launch = { id = "", speed = 1 }, -- odpal rakety
		launch_big = { id = "", speed = 1 }, -- odpal super-bomby
		splash = { id = "rbxassetid://105647052984959", speed = 1 }, -- dopad rakety do vody
		splash_big = { id = "rbxassetid://105647052984959", speed = 0.8 }, -- dopad super-bomby do vody
		boom = { id = "rbxassetid://114113877520325", speed = 1 }, -- zásah raketou
		boom_big = { id = "rbxassetid://114113877520325", speed = 0.8 }, -- zásah super-bombou
		sink = { id = "", speed = 1 }, -- potopení lodi
		fanfare = { id = "", speed = 1 }, -- nápis „Super-bomba!“
		tap = { id = "", speed = 1 }, -- klepnutí na políčko
		nope = { id = "", speed = 1 }, -- neplatný výstřel, neutrální tón
		horn = { id = "", speed = 1 }, -- začátek souboje
		win = { id = "", speed = 1 }, -- výhra
		lose = { id = "", speed = 1 }, -- prohra, klidná znělka
	},
	-- Okolí stolu (EnvironmentService na serveru, EnvironmentController na klientovi).
	-- Zátoka se čtyřmi ostrůvky (LobbyLayout). Délky ve studech, střed zátoky je pivot modelu Zatoka,
	-- výška 0 je paluba. Ostrůvek obtížnosti má místní osu +Z mířící po lávce ke středu.
	LOBBY = {
		-- yaw ve stupních: Lehký na západě, Střední na severu, Těžký na východě (od startu zleva doprava).
		-- Ostrůvek může přepsat distance, scale, tableX, moloX, signX a boardZ níže a mít víc stolů (tables).
		-- Třetí stůl stojí na ose za dvojicí, natočený napříč: střed v místním z = backZ, cedulka u jeho
		-- židle strany 1 v místním x = backSignX. Jeho mola jsou za ním (o moloX - tableX dál od lávky).
		islets = {
			{
				level = 1,
				yaw = 90,
				tables = 3,
				distance = 77,
				scale = 1.8,
				tableX = 17.4,
				moloX = 31.5,
				signX = 7.4,
				boardZ = -37,
				backZ = -16.5,
				backSignX = 14.5,
			},
			{ level = 2, yaw = 0 },
			{ level = 3, yaw = -90 },
		},
		tables = 2, -- stolů na ostrůvku, pokud ostrůvek neurčí jinak (nejvýš 3)
		distance = 66, -- vzdálenost středu ostrůvku obtížnosti od středu zátoky
		scale = 1.4, -- ostrůvek obtížnosti je zvětšený prostřední ostrůvek (písek a paluba)
		deckRadius = 14.2, -- poloměr paluby prostředního ostrůvku (u ostrůvku obtížnosti krát scale)
		ring = { x = 0, z = -2, radius = 23.2 }, -- ohrada na písku prostředního ostrůvku
		wallPiece = 6, -- nejdelší kus ohrady
		wallHeight = 16, -- výška neviditelných stěn (o 1 pod palubou až nad skok)
		bridgeWidth = 6, -- šířka lávky
		bridgeOverlap = 1.2, -- o kolik lávka zajede na palubu na obou koncích
		tableX = 13.5, -- stoly na ostrůvku: vzdálenost od osy lávky
		moloX = 24.5, -- mola za stolem na písku, každé naproti moři své strany: vzdálenost od osy lávky
		pathWidth = 4, -- šířka volné cesty od lávky ke každé židli
		moloScale = 1.5,
		boardZ = -23, -- tabule obtížnosti na konci ostrůvku naproti lávce, čelem k lávce
		start = { 0, 17.8 }, -- místo Start v modelu zátoky, k němu je čelem žebříček
		signX = 5.75, -- cedulka u stolu: střed desky od osy lávky, nad krajem chodníku mezi stoly (ne nad stolem)
		signY = 2.6, -- výška středu cedulky nad palubou: pod očima postavy, z lávky pod tabulí obtížnosti (ta je výš)
		lighthouseShift = { 0, -60 }, -- maják a jeho kopec se odsunou za Střední ostrůvek
	},
	-- Teplé barvy zátoky, kterou staví server (WorldPalette). Hex bez mřížky. Sytost nanejvýš
	-- WORLD_MAX_SATURATION, ať moře na stole (SeaTheme) zůstane nejvýraznější.
	WORLD_COLORS = {
		sand = "f2d29b", -- písek ostrůvků a obzoru
		wood = "c08a55", -- paluby, z nich i lávky
		trunk = "8a5a36", -- kmen stromu
		foliage = "4fb560", -- koruna, tráva a kopce
		water = "4aa3b3", -- voda kolem ostrůvků
	},
	WORLD_MAX_SATURATION = 0.65,
	-- Místa pro příchod na prostředním ostrůvku (SpawnSpots). Limit 12 hráčů na server je v Creator Hubu.
	SPAWN_SPOTS = 12, -- počet míst, aspoň tolik, kolik je hráčů na serveru
	SPAWN_GAP = 3, -- nejmenší odstup nové postavy od ostatních ve studech
	SPAWN_RADIUS = 9, -- kružnice míst kolem středu paluby (paluba má poloměr LOBBY.deckRadius)
	ENV_LIFT = 3, -- o kolik nad podlahu se postaví paluba zátoky (zakryje Baseplate)
	ENV_FADE_SECONDS = 1.5, -- přechod mezi dnem a nocí
	ENV_TICK = 0.1, -- jak často se posouvají mraky a lampiony (nejvýš desetkrát za sekundu)
	ENV_NIGHT_LEVEL = 3, -- obtížnost stolu, u které je noc
	CLOUD_DRIFT = 6, -- jak daleko se mrak posune tam a zpět ve studech
	CLOUD_SECONDS = 40, -- délka jednoho pohybu mraku tam a zpět
	LANTERN_SWAY = 3, -- houpání lampionů ve stupních
	LANTERN_SECONDS = 4, -- délka jednoho zhoupnutí
	BEACON_SECONDS = 12, -- jedna otočka světla majáku
	BEACON_LENGTH = 60, -- délka paprsku majáku ve studech
	-- Osvětlení: barvy jako hex, ClockTime v hodinách. Hladina světlo ignoruje (SEA_LIGHT).
	DAY = {
		clockTime = 14,
		brightness = 2.5,
		ambient = "8c96a0",
		outdoorAmbient = "a0aab4",
		density = 0.28,
		atmosphere = "d3f0f7",
	},
	NIGHT = {
		clockTime = 0,
		brightness = 1.5,
		ambient = "4a5a86",
		outdoorAmbient = "5a6ea0",
		density = 0.25,
		atmosphere = "2c5488",
	},
	-- tapToFire: střílí se klepnutím bez klávesnice, svítí stejná čísla a dosah čísla.
	TABLES = {
		{ id = "lehky", coins = 1, showNumbers = true, showSum = true, tapToFire = true },
		{ id = "stredni", coins = 2, showNumbers = false, showSum = true, tapToFire = false },
		{ id = "tezky", coins = 3, showNumbers = false, showSum = false, tapToFire = false },
	},
})
