## Why

Nevíme, kde se noví hráči v první hře zaseknou, ani jak se hraje dál. Chceme to vědět ze souhrnů v Creator Hubu, bez nahrávání a bez sledování jednotlivých dětí.

## What Changes

- **Měření jen na serveru přes `AnalyticsService`.** Žádná data nejdou mimo Roblox. Ověřené limity Robloxu:
  - nejvýš 100 názvů vlastních událostí, 10 trychtýřů a 3 vlastní pole na událost;
  - nejvýš 8 000 kombinací hodnot vlastních polí;
  - nejvýš 120 + 20 × CCU událostí za minutu.
  - Studio a klient neposílají nic.
- **Trychtýř první hry (onboarding)**, 8 kroků, každý nejvýš jednou:
  1. příchod;
  2. usednutí;
  3. první loď;
  4. všechny lodě;
  5. první výstřel;
  6. první zásah;
  7. dohraná partie;
  8. začátek druhé partie.
  Měří se jen u hráče, který přišel poprvé, tedy s prázdným postupem.
- **Vlastní události** (5 názvů, nejvýš 3 pole):
  - `ZacatekPartie` (obtížnost, soupeř počítač nebo hráč);
  - `KonecPartie` (obtížnost, soupeř);
  - `OdchodUprostred` (obtížnost, soupeř, fáze rozmísťování nebo souboj);
  - `ChybnyVysledek` (počet za partii jako hodnota, obtížnost);
  - `OtevreniAlba`.
- **Chybný výsledek a otevření alba zná jen klient.** Klient pošle serveru jednu zprávu s počtem chybných výsledků na konci partie a zprávu při otevření alba. Server obě ověří (typ, rozsah, četnost). Na hru nemají vliv.
- **Soukromí:** pole obsahují jen kódy („Obtížnost - 2“). Žádná jména, ID, čísla výstřelů, mince ani výhry. Vracení hráčů ukazuje vestavěný přehled Retention, žádná vlastní událost se na to neposílá.
- **Výpadek měření nesmí ovlivnit hru:** každé odeslání je v `pcall` a mimo herní vlákno.
- **Ve Studiu a v testech se nic neodesílá.** Simulace v Lune ověří pořadí kroků a to, že se každý pošle jednou.
- **`docs/mereni.md`:** na jakou otázku která událost odpovídá.
- Nepatří sem: ekonomické události mincí, A/B testy, vlastní přehledy a nic na straně klienta kromě dvou hlášení.

## Capabilities

### New Capabilities
- `mereni`: trychtýř první hry, události partie, soukromí a odolnost měření.

### Modified Capabilities

## Impact

- **Nové moduly:**
  - `src/shared/Measure.luau`: čisté jádro bez Roblox API, rozhoduje, co a kdy poslat, a hlídá „jednou“ a pořadí;
  - `src/server/MeasureService.luau`: `AnalyticsService`, `pcall`, nic ve Studiu.
- **Upravené moduly:**
  - `src/shared/TableMatch.luau`: volitelný `env.measure` na začátek, konec a odchod, první loď, všechny lodě, výstřel a zásah;
  - `src/server/TableService.luau` (usednutí), `src/server/ProfileService.luau` (příchod, prázdný postup, hlášení alba);
  - `src/server/MatchService.luau`: hlášení počtu chybných výsledků;
  - `src/client/Main.client.luau`: počítá chybné výsledky a jednou za partii pošle počet, při otevření alba pošle hlášení;
  - `src/shared/Config.luau`: názvy kroků a událostí, limit hlášení.
- **Testy a dokumentace:** `tests/mereni.luau` (simulace přes `tests/sim/World`), sekce `mereni` v `tests/scenare.json`, `docs/mereni.md`.
