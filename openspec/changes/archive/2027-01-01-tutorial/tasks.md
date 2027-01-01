## 1. Logika kroků (src/shared)

- [x] 1.1 `Config.TUTORIAL`: `infoSeconds` 4, `reportCooldown` 0,2, velikost šipky 40 bodů, pohupování 6 bodů a 0,4 studu s periodou 1 s, výška šipky nad stolem 6 studů. Pořadí a bity kroků: `sedni` 1, `schovej` 2, `zacni` 3, `vyber` 4, `napis` 5, `vystrel` 6, `mista` 7, `trefa` 8.
- [x] 1.2 `src/shared/Tutorial.luau`:
  - `Tutorial.input(view, local)` skládá vstup jen z vlastních polí pohledu: `phase`, `yourTurn`, `tableLevel`, `placing`, `ready`, počet vlastních lodí, velikost flotily a vlastní výstřely;
  - `Tutorial.current(input)` vrátí krok, cíl, klíč textu, čísla a svítící políčka;
  - `Tutorial.completed(input, steps)` vrátí nově splněné bity, včetně přeskočených.
- [x] 1.3 `Progress`:
  - pole `tutorial` (`nil`/`"new"`/`"again"`/`"off"`) a `tutorialSteps` (0 až 255) v `State`, `sanitize`, `merge` (poslední změna vyhrává) a `Summary`;
  - funkce `tutorialStep`, `tutorialEnd`, `tutorialRestart` vrátí výsledek pro měření.
- [x] 1.4 `Measure`: `m.tutorial(player, ending, origin)` s poli z `Config.MEASURE` („Konec - dokončený/zavřený/nedokončený“, „Spuštění - nový hráč/Nastavení“), událost `Tutorial`.

## 2. Server

- [x] 2.1 `ProfileCore`: nový hráč (`isEmpty(stored)`) dostane `tutorial = "new"`, `isEmpty` pole tutoriálu nečte. Úkony `step`, `close`, `done`, `restart` s ověřením typů, rozsahu 1 až 8, bitu 8 u `done` a četnosti (0,2 s).
- [x] 2.2 `ProfileService`: `ProgressRequest("tutorial", data)` na `ProfileCore`.
- [x] 2.3 `MatchService`: při začátku partie si profil zapamatuje, jestli tutoriál běží. Při konci té partie (`finished`) tutoriál, který pořád běží, skončí jako nedokončený. Odchod uprostřed nic neukončí.
- [x] 2.4 Měření `Tutorial` při každém ukončení, jednou za spuštění. `docs/mereni.md`: nová událost, pole a limity (6 názvů událostí, 18 kombinací polí).

## 3. Klient

- [x] 3.1 Texty v `cs.luau` a `en.luau`: `TUT_SIT`, `TUT_HIDE`, `TUT_START`, `TUT_READY`, `TUT_PICK_EASY`, `TUT_PICK`, `TUT_TYPE`, `TUT_FIRE`, `TUT_ONCE`, `tutSpots(n)`, `TUT_HIT`, `TUT_AGAIN`, `TUT_CLOSE`.
- [x] 3.2 `MatchMessages.infoLines`:
  - `ctx.tutorial` nahradí `ctx.message` a výzvu;
  - přednost mají varování limitu tahu, prohlížení vlastního moře a `ctx.notice` (odmítnutý výstřel, „To není ono, zkus to znovu.“);
  - nápovědy zůstávají pod větou.
- [x] 3.3 `BoardModel`: množina `tutorial` pro obrys svícení, i na odkrytých políčkách a na středním a těžkém stole. Kreslí ji `BoardFlat` a `SeaSurface` stejným obrysem jako `follow`.
- [x] 3.4 `src/client/TutorialView.luau`:
  - pruh s větou a křížkem nahoře uprostřed mimo stůl, křížek u hlášky u stolu (dotyk 44 × 44);
  - šipka z tvarů na tlačítko, u okraje moře soupeře (plochá mřížka i 3D přes kameru) a `BillboardGui` nad nejbližším volným lehkým stolem (`Level`, cedulka `free`);
  - pohupování jen s Efekty „vše“, schovaná při letu střely.
- [x] 3.5 `Main.client`:
  - vstup `Tutorial.input` z payloadu a místního stavu (sedí, míří, napsané číslo, dopad prvního výstřelu, čas);
  - hlášení splněných kroků, `close`, `done`;
  - `ctx.notice` u odmítnutého výstřelu.
- [x] 3.6 `SettingsView`: tlačítko „Ukázat, jak se hraje“ v záhlaví vlevo od křížku. Klepnutí pošle `restart` a zavře okno.

## 4. Testy

- [x] 4.1 Sekce `tutorial` v `tests/scenare.json` a `tests/tutorial.luau`:
  - pořadí kroků na lehkém a středním stole;
  - přeskočení splněného kroku (výstřel bez míření, lodě ručně);
  - `mista` se 4 místy a s jedním místem (49), anglicky „One shot, 4 spots!“;
  - `trefa` svítí jen neodkryté sousedy;
  - zavření;
  - konec první partie bez zásahu;
  - odchod uprostřed (tutoriál běží dál);
  - hra ve dvou (každý podle svého pohledu).
- [x] 4.2 F2: dvě partie se stejnými výstřely a různými nezasaženými loděmi soupeře dají stejný výstup `Tutorial`. Kontrola zdrojů: `Tutorial.luau` nečte `foe`. F1: kontrola, že pravidla a počítač nečtou `tutorial`.
- [x] 4.3 `Progress` a `ProfileCore`:
  - nový hráč má tutoriál a dřívější ne;
  - spojení stavu při uložení;
  - podvržená hlášení (krok 9, „abc“, `done` bez bitu 8, 20 za sekundu);
  - konec po první dohrané partii, ne po odchodu.
- [x] 4.4 Měření:
  - `Tutorial` s poli dokončený, zavřený, nedokončený a nový hráč, Nastavení;
  - trychtýř první hry má stejné kroky s tutoriálem i bez něj;
  - simulace v `tests/simulace.luau` pro tři tutoriály.
- [x] 4.5 `MatchMessages`: věta tutoriálu nahradí hlášku, chybný výsledek má přednost, nápovědy zůstávají. Texty mají stejné klíče v `cs` a `en` a projdou sítem U3 a kontrolou U1.
- [x] 4.6 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict` bez chyb.

## 5. Ruční zkouška ve Studiu

- [x] 5.1 Nový hráč (vymazaný postup) na počítači 1280 × 720, v emulátoru telefonu 667 × 375 a 375 × 667 a tabletu 1024 × 768: šipka míří na správné místo a nezakryje čísla, klávesnici, tlačítko výstřelu ani Odejít.
- [x] 5.2 Kroky v jiném pořadí (lodě ručně, výstřel bez míření na středním stole) a tutoriál se nezasekne.
- [x] 5.3 Odchod uprostřed partie a návrat ke stolu, odpojení a nové připojení.
- [x] 5.4 Křížek u věty a zapnutí znovu z Nastavení v zátoce i u stolu.
- [x] 5.5 Hra ve dvou (Server & Clients): tutoriál vidí jen nový hráč, limit tahu běží.
- [x] 5.6 Efekty „méně“: šipka stojí.
- [x] 5.7 Po publikování: dítě, které hru nezná, vystřelí bez pomoci dospělého.
