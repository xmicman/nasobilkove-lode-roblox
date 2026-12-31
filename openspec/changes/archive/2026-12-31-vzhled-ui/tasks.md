## 1. Téma a testy

- [x] 1.1 `Config.FONT_UI` (Montserrat Heavy) a `Config.PRESS_SCALE = 0.94`.
- [x] 1.2 `src/client/UiTheme.luau`:
  - barvy, druhy tlačítek a písma;
  - `button` se spodním lemem, `setText`, `setKind`, `setEnabled`, `setSelected` s rámečkem a mezerou;
  - `label` s obrysem podle velikosti, `window` s nadpisem přes okraj, `section` se žlutým názvem.
- [x] 1.3 `tests/theme.luau`: žádné `Color3` mimo `UiTheme` a povolené moduly, 6 druhů s dvěma barvami. Zapojit do `tests/run.luau`.
- [x] 1.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Pohledy

- [x] 2.1 `MatchPanel`: tlačítka přes `UiTheme` podle mapování (rozhodnutí 6), klávesy čísel, popisky a výpis výstřelů s obrysem.
- [x] 2.2 `BoardFlat`: panel a Odejít přes `UiTheme`, barvy UI pryč, barvy moře a lodí zůstávají.
- [x] 2.3 `SettingsView`: okno s nadpisem přes okraj, žluté názvy skupin, volby `idle` a vybraná s bílým rámečkem, křížek `exit`.
- [x] 2.4 `AlbumView` a `ColorShop`: okno, záložky, karty, mince `coin`, potvrzení nákupu.
- [x] 2.5 `EndBanner` a rámeček `BadgeView`.
- [x] 2.6 Mimo stůl: ikony Album a Nastavení u sebe s popiskem pod nimi, mince za nimi (`Main.client`, `AlbumView`, `SettingsView`).
- [x] 2.7 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [ ] 3.1 Písmo:
  - ve Studiu a ve spuštěné hře mimo Studio (desktopový klient, publikovaná verze) tlačítko s „ěščřžůťďň ĚŠČŘŽŮŤĎŇ“, všechna písmena v Montserratu;
  - ve Studiu ověřeno; ve spuštěné hře mimo Studio přeskočeno 31. 12. 2026 (nejde publikovat), ověřit po příští publikaci;
  - když ne, přepnout `Config.FONT_UI` na `FONT_TITLE` a zapsat do návrhu.
- [x] 3.2 Rozmísťování a souboj na počítači: barvy podle druhu, neaktivní šedé, stisk zmenší tlačítko, text není obarvený přechodem.
- [x] 3.3 Nastavení, album a konec partie: okna s nadpisem přes okraj, žluté skupiny, vybraná volba s bílým rámečkem.
- [x] 3.4 Telefon 667 × 331 na šířku i na výšku: malé písmo s obrysem čitelné, dotyk aspoň 44 × 44, nic nepřetéká.
- [x] 3.5 Mimo stůl: velké ikony Album a Nastavení vedle sebe s popisky a mince za nimi.
- [x] 3.6 Porovnat snímek okna Nastavení a souboje se vzorem `docs/vzor-roblox-styl.png`: obrysy, lem tlačítek, rámeček vybrané volby, skupiny a nadpis přes okraj.
