# Design

## Context
- **Zátoka:**
  - `EnvironmentService` klonuje `Assets.zatoka` (moře, ostrov, paluba asi 30 × 28 studů, strom, lampiony, drobnosti, obzor, maják, mraky, `Hranice` a `Start`) na `Config.TABLE_SPOT`.
  - Ve `Workspace` místa je jen Baseplate a SpawnLocation, vše ostatní staví server.
- **Stůl:**
  - `TableService` postaví jeden `GameTable` z `Assets.stul` a dvou židlí a hlídá jeho dvě sedadla.
  - `TableService.level` čte atribut `Level`.
  - `TableMatch` a `MatchService` už vedou partie podle `tableId`, takže víc stolů zvládnou.
- **Assets:**
  - `stan/lehky|stredni|tezky`: stany 20 × 20 studů se střechou ve výšce 4 až 12 a nápisem obtížnosti;
  - `molo`: molo 6 × 4 studů se třemi loděmi.
- **Kamera u stolu** je 9,5 studu nad deskou (`CAMERA_OFFSET`), takže střecha stanu nad stolem by zakryla desku.
- **Prázdné moře:** `IdleSea` dělá dvě plné `SeaSurface` na stůl, to je přes 1000 instancí na desku. Pro 12 desek je to na telefon moc.
- **Ostatní služby:** `LeaderboardService` staví tabuli vedle `GameTable`, `EnvironmentController` přepíná den a noc jen sedícímu hráči.

## Goals / Non-Goals
**Goals:**
- 6 stolů na třech ostrůvcích, chůzí ze středu do 15 sekund.
- Cedulka a molo podle stavu ze serveru, bez nových údajů o poloze lodí.
- Plynulý chod na telefonu.

**Non-Goals:**
- Hledání soupeře, fronty, teleport.
- Počet stolů podle počtu hráčů.

## Decisions

**Rozložení jako čistý modul `LobbyLayout`.**
- `LobbyLayout.build(Config)` vrátí seznam věcí a jejich rámců (CFrame jako pozice a úhel):
  - střed, tři ostrůvky, lávky, stany, stoly (jméno, `Level`), židle, mola, cedulky, tabuli žebříčku a `Start`.
- Ostrůvky leží ve směrech západ, sever a východ od středu ve vzdálenosti `LOBBY_DISTANCE` (asi 52 studů), aby se nepletly s majákem (sever, 90 studů) ani s obzorem. Start je na jihu.
- Ostrůvek je klon `Ostrov` a `Paluba` zvětšený o `ISLET_SCALE` (asi 1,4), aby se vešel stan a dva stoly.
- **Stan** stojí na konci ostrůvku naproti lávce, nápisem k ní. Mezi lávkou a stanem vede chodník, po jeho stranách stojí dva stoly, židlemi podél lávky. Kamera u židle tak míří podél chodníku a stan ani druhý stůl jí nepřekáží. (Brána ze stanu by se na ostrůvek nevešla, stan je hluboký 18,75 studu.)
- Maják s kopcem se odsune o 60 studů dál na sever, aby nestál na ostrůvku Střední.
- **Názvy stolů:** `StulLehky1`, `StulLehky2`, `StulStredni1` a tak dál, s atributem `Level`.
- **Testy v Lune:**
  - každá obtížnost má 2 stoly;
  - židle a mola leží na palubě;
  - nic se nepřekrývá;
  - lávka začíná na palubě středu a končí na palubě ostrůvku;
  - mezi kamerou a deskou každé židle není stan ani jiný stůl (úsečka proti krabici).
- Server jen podle výsledku klonuje modely. Rozměry patří do `Config`.

**Ohrada.**
- `Hranice` středu i ostrůvků (klony) přijdou o díly, které se kříží s lávkou.
- Lávka má po stranách neviditelné stěny 15 studů vysoké, stejně jako `Hranice`.
- *Alternativa:* nové ohrady stavět od nuly. Zbytečná práce, `Hranice` z modelu sedí na ostrov.

**Stoly v `TableService`.**
- Když ve `Workspace` není `GameTable` ani žádný `Stul*`, postaví 6 stolů podle `LobbyLayout` a nastaví `Level`.
- Ručně postavený `GameTable` funguje jako dnes, sám.
- `TableService` hlídá sedadla všech stolů. `occupant`, `level`, `leave` a `onChange` se nemění.

**Cedulka a molo ze stavu stolu.**
- Nový čistý modul `TableSign`:
  - `TableSign.text(status)` vrátí text cedulky;
  - `TableSign.ships(status, side)` vrátí, které lodě na molu zůstanou.
- `status` je `{ seated = {bool, bool}, phase = "none" | "placing" | "battle" | "finished", vsComputer = bool, placed = { {délky}, {délky} } }`.
- `TableMatch` dostane v `Env` volitelné `onStatus(tableId, status)`. Zavolá ho po každé změně obsazení nebo fáze a po položení lodě.
- `placed` jsou jen délky položených lodí, žádné souřadnice.
- `MatchService` napojí `onStatus` na `TableService`, které nastaví text cedulky a průhlednost lodí na molech.
- Oboje dělá server, klient dostane jen to, co vidí všichni ve světě.
- Cedulka je deska se `SurfaceGui` z obou stran na sloupku u kraje chodníku, nápisem k lávce. Text se mění jen při změně stavu, nebliká.
- Sedícímu hráči klient skryje cedulku jeho stolu (`LocalTransparencyModifier` a `SurfaceGui.Enabled` jen u něj).

**Molo.**
- Molo je `Assets.molo` zvětšené 1,5×. Jeho tři lodě se poznají podle mezer mezi díly, nejdelší má délku 3.
- Skrytá loď má díly `Transparency = 1` a vypnuté nápisy. Neničí se, aby se po partii jen vrátila.

**Lehké prázdné moře.**
- `SeaSurface.new` dostane volbu `idle`: jen voda, linky, kruhy radaru a čísla na okrajích, bez políček (asi 130 instancí na desku místo přes 1000).
- `IdleSea` ji použije. Když hráč usedne, `Board3D` kreslí plnou verzi jen u jeho stolu.

**Žebříček.** `LeaderboardService` postaví tabuli podle `LobbyLayout` na středním ostrůvku. Když jde o ruční `GameTable`, staví jako dnes vedle něj.

## Risks / Trade-offs
- **Delší chůze** na telefonu: lávky jsou krátké (asi 20 studů) a rovné, bez schodů.
- **Výkon:** 6 stolů, 12 mol a 3 stany jsou statické díly. Ověří se v Device Simulatoru a na telefonu po Publish.
- **Ruční úpravy zátoky:** kdo ji postaví ručně, musí postavit i stoly. Server k ruční zátoce stoly nedoplní.

## Migration Plan
Data hráčů se nemění. Server staví vše při startu, po Publish stačí nové servery.
