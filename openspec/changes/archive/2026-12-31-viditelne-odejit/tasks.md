## 1. Rozložení a pravidla

- [x] 1.1 `src/client/HudLayout.luau` podle návrhu (počítač a tablet, telefon na šířku a na výšku, u stolu i mimo stůl, Odejít v rohu i bez).
- [x] 1.2 Sekce `hud` v `tests/scenare.json` (5 obrazovek ze zadání) a `tests/hud.luau`: aspoň 44 × 44, pod lištou, mezera aspoň 88, mimo dolní rohy, bez překryvu s mřížkou a panelem, stejná strana mřížky na telefonu.
- [x] 1.3 `MatchMessages.buttons` s Odejít v klidu a po konci, úprava `tests/simulace.luau`.
- [x] 1.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Tlačítka

- [x] 2.1 `UiTheme.exitIcon` (dveře a šipka ven) a Odejít s ikonou a nápisem v rohu.
- [x] 2.2 `SettingsView`: vlastní ScreenGui, šedý čtverec s kolem bez nápisu, místo z `HudLayout`. `AlbumView` bez místa pro Nastavení.
- [x] 2.3 `BoardFlat`: řádek nahoře místo dole na telefonu, Odejít a Nastavení z `HudLayout`.
- [x] 2.4 `MatchPanel`: Odejít v řádku se start/again (třetina a dvě třetiny), roh v té době schovaný.
- [x] 2.5 `Main.client`: seznam hráčů u stolu skrytý a po odchodu zpět, `PLAYER_LIST_W` změřený ve Studiu.
- [x] 2.6 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [x] 3.1 Počítač 1280 × 720: Odejít vlevo nahoře s ikonou, Nastavení vpravo nahoře u stolu i mimo něj, seznam hráčů u stolu skrytý a po odchodu zpět.
- [ ] 3.2 Tablet 1024 × 768 a 768 × 1024: obě tlačítka nahoře, nic v dolních rozích.
- [ ] 3.3 Telefon 667 × 331 a na výšku: řádek nahoře, mřížka stejně velká, panel nezakrytý.
- [x] 3.4 Před startem a po konci: Odejít v řádku s hlavní akcí, nápis s výsledkem a odznaky nezakryté, anglický text se vejde.
