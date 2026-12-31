## 1. Jazyk bez Roblox API a uložení

- [x] 1.1 `src/shared/Language.luau`: `detect(robloxLocale, systemLocale)` (cs/sk → „cs“, jinak „en“) a seznam jazyků `{ "cs", "en" }`.
- [x] 1.2 `Config.SETTINGS_DEFAULT.language = "auto"`. `Progress.settings` přijme `language` ∈ {auto, cs, en}, chybějící doplní „auto“, neznámou hodnotu zahodí celou. Úprava `SettingsSync` a `ProfileCore`.
- [x] 1.3 Sekce `jazyk` v `tests/scenare.json` (detect, uložení, odmítnutí „de“, starší uložení bez jazyka) a testy v `tests/settings.luau` a `tests/simulace.luau`.

## 2. Jazykové balíčky

- [x] 2.1 Přesunout texty z `src/client/Texts.luau` do `src/client/lang/cs.luau` beze změny znění. `Texts` se stane přepínačem (`setLanguage`, `language`, `changed`, čtení přes `__index`).
- [x] 2.2 Do balíčků přesunout texty ze sdílených modulů:
  - `Config.TABLES[].name` → `TABLE_NAMES`;
  - `MathUtils.whyMissing` → `MathUtils.missingReason` + `whyMissing` v balíčku;
  - `Leaderboard` texty a formát čísla;
  - `TableSign.TEXTS` → kódy + `SIGN`;
  - `ComputerCaptain` jména → `CAPTAINS`;
  - texty stanů → `TENT_NOTES`.
- [x] 2.3 Napsat `src/client/lang/en.luau`: krátké anglické texty bez hodnocení, množná čísla 1 / jinak, „Čeština“ a „English“ v obou balíčcích.
- [x] 2.4 `tests/lang.luau`: stejné klíče a typy, neprázdné texty bez „{“, funkce pro vzorová čísla, 42 zpráv o výstřelu bez dvou „=“ v obou jazycích. Anglické případy ze `scenare.json`. Úprava `tests/texts.luau`, `tests/messages.luau` a `tests/lobby.luau`.
- [x] 2.5 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Klient

- [x] 3.1 `SettingsView`: řádek Jazyk (Čeština / English) nad Efekty, okno se vejde na 667 × 331 na šířku i na výšku.
- [x] 3.2 `relabel()` v `BoardFlat`, `MatchPanel`, `AlbumView`, `EndBanner`, `SettingsView`, `ColorShop`. Ověřit, že žádný modul nedrží text uložený při vytvoření.
- [x] 3.3 `Main.client`: při startu `Language.detect(LocalizationService.RobloxLocaleId, SystemLocaleId)`, při načtení nastavení ruční volba. Po změně `relabel` všude, znovu složit poslední zprávu z události a `render()`.
- [x] 3.4 `AutoLocalize = false` na všech `ScreenGui` a `SurfaceGui` hry.

## 4. Texty ve světě a server

- [x] 4.1 `TableService`: atribut `SignCode` na štítku cedulky, `CaptainIndex` na postavě počítače, bez českého textu ze serveru.
- [x] 4.2 `LeaderboardService`: atribut `BoardState` na tabuli, server píše jen jména a čísla. `leaderstats` s názvy „🏆“ a „🪙“.
- [x] 4.3 `src/client/WorldTexts.luau`:
  - cedulky podle `SignCode`;
  - stany podle úrovně;
  - nadpisy a stav tabule;
  - `DisplayName` postavy počítače;
  - obnova při změně atributu i jazyka.
- [x] 4.4 `CLAUDE.md`: zásada „Texty pro děti jsou krátké, česky…“ → „…česky a anglicky…“. `docs/zadani.md`: řádek Angličtina je hotový.
- [x] 4.5 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 5. Zkouška v Roblox Studiu

- [x] 5.1 Přepnutí na English a zpět na každé obrazovce:
  - ostrůvek, album, Nastavení;
  - rozmísťování, souboj s rozepsaným číslem, konec partie.
  Texty se změní hned a stav zůstane.
- [x] 5.2 Server & Clients se dvěma hráči v různých jazycích u jednoho stolu: zprávy, cedulka, stany, tabule a jméno počítače, každý ve svém jazyce.
- [x] 5.3 Telefon 667 × 331 na šířku i na výšku v angličtině: nic nepřetéká, tlačítka aspoň 44 × 44.
- [x] 5.4 Seznam hráčů ukazuje „🏆“ a „🪙“ na počítači, v simulátoru telefonu a ve webové verzi Robloxu.
- [x] 5.5 Uložení: zvolit English, Play znovu, hra je anglicky. Starší uložení bez jazyka vezme jazyk ze Studia.
