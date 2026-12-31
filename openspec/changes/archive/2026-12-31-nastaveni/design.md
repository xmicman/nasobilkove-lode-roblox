# Design

## Context

- **Přepínače dnes:**
  - Zvuk, Efekty a 3D stůl/Mřížka jsou tlačítka v `BoardFlat`: na počítači vedle Odejít, na telefonu nahoře v panelu.
  - Stav drží `Main.client.luau` v proměnných `soundOn`, `fewerEffects` a `standardView` jen do zavření hry.
  - Mimo stůl přepínače nejsou.
- **Mimo stůl** je vlevo nahoře `AlbumView` (tlačítko Album a pilulka s mincemi).
- **Postup hráče:**
  - `Progress.State` se ukládá přes `ProfileCore` s deltou a `merge`, aby se uložený stav nepřepsal starším;
  - klient dostává `Progress.summary`;
  - požadavky klienta jdou přes `ProgressRequest` (žádost o stav, nákup a volba barvy) s `ACTION_COOLDOWN`.
- **Limity:** odpočet se dnes ukazuje jen při rozmísťování (`MatchPanel.timer`, 90 s). Při souboji je jen upozornění `TURN_WARNING` po 60 s a odpočet se podle „Limit na tah“ neukazuje. Rozhodnuto 31. 12. 2026: tak to zůstane.

## Goals / Non-Goals

**Goals:**
- Jedno tlačítko místo tří přepínačů, stejné u stolu i mimo něj.
- Volby se ukládají a server je ověří.

**Non-Goals:**
- Jazyk.
- Odpočet tahu při souboji.
- Zvuk a hlasitost (řídí nabídka Robloxu).

## Decisions

1. **Data v postupu:**
   - `settings = { effects: "all" | "fewer", view: "grid" | "table" }` ve `Progress.State` i `Summary`;
   - výchozí hodnoty v `Config.SETTINGS_DEFAULT` (`"all"`, `"grid"`);
   - `Progress.sanitize` doplní chybějící nebo neplatné nastavení výchozím, verze stavu se nemění;
   - v deltě je `settings` jen po změně a `merge` ho přebírá celé (vyhrává poslední změna);
   - `ProfileCore` počítá deltu s nastavením jako neprázdnou, takže se uloží.
2. **Ověření:** `Progress.settings(raw)` vrátí čisté nastavení, nebo `nil`. Musí to být tabulka s právě dvěma klíči `effects` a `view` a povolenými hodnotami. Cokoli jiného (jiné klíče, typy nebo hodnoty, číslo místo tabulky) se celé zahodí.
3. **Server:**
   - `ProgressRequest` s akcí `"settings"` volá `core.settings(player, raw)`;
   - četnost hlídá vlastní `Config.SETTINGS_COOLDOWN = 0.5` s, nezávisle na nákupech;
   - nastavení se přijme i před načtením postupu: jde do delty, a po načtení tak vyhraje nad uloženým;
   - po přijetí `push` a uložení do `PROFILE_SAVE_SECONDS` a při odchodu ze hry, ne hned: DataStore nesnese zápis do jednoho klíče častěji než jednou za 6 s.
4. **Klient posílá konečný stav:**
   - každá změna se použije hned lokálně;
   - serveru jde celé nastavení nejvýš jednou za `SETTINGS_COOLDOWN`;
   - poslední změna se pošle po uplynutí intervalu, takže rychlé přepínání skončí uloženým konečným stavem;
   - logika je v čistém modulu `src/shared/SettingsSync.luau` (stav, `change`, `due(now)`), aby šla testovat v Lune.
5. **Načtení:**
   - souhrn nese `loaded` (postup je načtený z úložiště);
   - klient přebere nastavení z prvního souhrnu s `loaded`, pokud hráč mezitím sám nic nezměnil; pak je zdrojem pravdy klient;
   - do příchodu souhrnu platí výchozí hodnoty;
   - Zobrazení se na počítači ignoruje (je jen pro dotykové zařízení).
6. **`SettingsView`** (nový `src/client/SettingsView.luau`):
   - **Tlačítko** aspoň 44 × 44: ozubené kolo nakreslené z prvků rozhraní (kruh, 8 zubů a otvor, stejně jako odznaky bez nahraných obrázků) a popisek „Nastavení“. U stolu je hned vedle Odejít, mimo stůl vpravo od pilulky s mincemi.
   - **Pozadí:** přes celou obrazovku průhledné `TextButton` (`Active`), které pohltí klepnutí a zavře okno.
   - **Okno:** uprostřed s nadpisem, křížkem a řádky „Efekty“ / „vše|méně“ a „Zobrazení“ / „Mřížka|3D stůl“ (jen na dotykovém zařízení). Řádek se dvěma tlačítky, zvolené zvýrazněné, je čitelnější než jedno přepínací.
   - **Řádek limitu:** ukazuje odpočet rozmísťování a upozornění na tah. Bere je z téhož pohledu jako panel (`secondsLeft`, `TURN_WARNING`), takže je vidět, ať okno zakryje cokoli.
   - **Velikost:** se počítá z velikosti obrazovky, aby se vešlo do 331 bodů výšky na šířku i do 331 šířky na výšku.
   - `DisplayOrder` je nad panelem i albem. Otevřené album se při otevření Nastavení zavře.
7. **Vstup:**
   - `Main` má `settingsOpen`;
   - klepnutí na 3D stůl, `DIGIT_KEYS`, Enter i Backspace se s otevřeným oknem ignorují;
   - zamíření ani rozepsané číslo se při otevírání a zavírání nemění.
8. **Odstranění** tlačítek Zvuk, Efekty a pohledu z `BoardFlat`. Callbacky `onEffects` a `onView` se přesunou do `SettingsView`.
10. **Spodní řádek a místo na telefonu:**
   - nápis obtížnosti (`levelLabel`, `setLevelName`) se smaže;
   - Nastavení stojí v jeho místě hned vedle Odejít (`_placeBottomRow`), na počítači nahoře vedle Odejít;
   - rezerva pro tlačítko skoku (`JUMP_ZONE`, `JUMP_SPACE`) se smaže: u stolu je skok vypnutý a Roblox tlačítko schová;
   - na výšku panel drží místo na dva příklady jen při souboji (`setEquationReserve`), na lehkém stole ho využije delší zpráva s výpisem výstřelů.
9. **Bez přepínače zvuku** (rozhodnuto 31. 12. 2026): zvuky hry hrají vždy, hlasitost řídí nabídka Robloxu. `onSound`, `soundOn` a texty `SOUND_ON`/`SOUND_OFF` se smažou. Rozložení panelu na telefonu získá místo nahoře.

## Risks / Trade-offs

- **Okno překryje moře** → je to dočasné a klepnutí mimo okno ho zavře. Odpočet a upozornění okno ukazuje samo.
- **Chvíli po připojení platí výchozí hodnoty**, než dorazí načtený souhrn → mraky se můžou krátce hýbat i hráči s Efekty „méně“.
- **Nastavení ve dvou hrách najednou** → vyhraje poslední změna, což je pro volbu nastavení v pořádku.
