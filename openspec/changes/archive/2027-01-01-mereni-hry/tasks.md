## 1. Jádro měření

- [x] 1.1 `Config.MEASURE`: názvy 8 kroků, 5 událostí, hodnoty polí, `maxMistakes = 200`, `albumCooldown = 10`.
- [x] 1.2 `src/shared/Measure.luau`: nový hráč, kroky jen jednou a v pořadí, počítání partií, události s poli.
- [x] 1.3 `TableMatch`: volitelné `env.measure` (první loď, všechny lodě, výstřel, zásah, začátek, konec, odchod uprostřed) a úkon `mistakes` s ověřením (hráč partie, fáze `finished`, jednou, celé číslo 0 až 200, vlastní časovač četnosti).
- [x] 1.4 `tests/sim/World`: volitelné měření, které události jen zapisuje.

## 2. Server a klient

- [x] 2.1 `src/server/MeasureService.luau`: `AnalyticsService` v `task.spawn` a `pcall`, ve Studiu nic, jedno varování při chybě.
- [x] 2.2 `ProfileCore.env.onLoaded` a `ProfileService` (příchod po načtení, nový hráč podle `isEmpty`, `ProgressRequest("album")`), usednutí v `TableMatch.seatChanged`, `MatchService` (napojení `env.measure`).
- [x] 2.3 `Main.client`: počítadlo chybných výsledků za partii, po konci partie jedno hlášení `mistakes`, při otevření alba `ProgressRequest("album")`.
- [x] 2.4 `docs/mereni.md`: otázka → krok nebo událost → kde ji najít v Creator Hubu, vestavěné přehledy pro návraty.

## 3. Testy

- [x] 3.1 `tests/scenare.json` sekce `mereni`: pořadí kroků, názvy událostí, povolené hodnoty polí, podvržená hlášení.
- [x] 3.2 `tests/mereni.luau`: nový hráč dvě partie (kroky 1 až 8 jednou a v pořadí), Náhodně (3 a 4), opakované usednutí a výstřel, vracející se hráč bez kroků, 6 partií s odchodem (pole jen z povolených hodnot, nejvýš 3, nejvýš 5 názvů), podvržená hlášení, album 5× za 2 s.
- [x] 3.3 Invariant U2: stejná partie s hlášením `mistakes` i bez něj má stejné tahy, mince a stav.
- [x] 3.4 Výpadek: `send`, který vždy vyhodí chybu, partii nezmění. Kontrola zdroje: `AnalyticsService` jen v `MeasureService`, tam `IsStudio` a `pcall`, v `src/client` a `src/shared` nikde.
- [x] 3.5 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 4. Ruční zkouška ve Studiu

- [x] 4.1 Na počítači: první hra od příchodu po druhou partii, chybné výsledky, album. Hra běží stejně a ve výstupu není chyba ani varování z měření.
- [x] 4.2 V emulátoru telefonu 667 × 375: totéž na ploché mřížce.
- [x] 4.3 Po publikování: v Creator Hubu (Analytics, View Events) se objeví kroky a události. Grafy se plní asi 24 hodin.
