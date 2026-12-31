# Tasks

## 1. Data a server

- [x] 1.1 `Config.SETTINGS_DEFAULT` a `Config.SETTINGS_COOLDOWN = 0.5`.
- [x] 1.2 `Progress`: pole `settings` ve stavu, deltě a souhrnu; `Progress.settings(raw)` (ověření); `sanitize` doplní výchozí hodnoty; `merge` převezme nastavení z delty.
- [x] 1.3 `ProfileCore.settings(player, raw)`: ověření, četnost, přijetí i před načtením, `push` a plánované uložení. Souhrn nese `loaded`. Delta s nastavením je neprázdná.
- [x] 1.4 `ProfileService`: akce `"settings"` na `ProgressRequest`.
- [x] 1.5 `src/shared/SettingsSync.luau`: lokální změna hned, odeslání konečného stavu nejvýš jednou za `SETTINGS_COOLDOWN`.
- [x] 1.6 `tests/scenare.json` sekce `nastaveni`:
  - ověření (platné, chybějící klíč, jiný klíč, špatný typ nebo hodnota, ne tabulka);
  - starý stav bez nastavení;
  - merge;
  - rychlé přepínání (časy klepnutí → co se odešle).
  
  K tomu testy v Lune a v `tests/sim`: uložení a nový server, 10 požadavků za 0,5 s, podvržené pole mince.
- [x] 1.7 `lune run tests/run` a `rojo build -o build.rbxl` bez chyb.

## 2. Klient

- [x] 2.1 `src/client/SettingsView.luau`:
  - tlačítko s ozubeným kolem z prvků rozhraní a popiskem „Nastavení“ (aspoň 44 × 44);
  - pozadí, které pohltí klepnutí a zavře okno;
  - okno s křížkem a řádky Efekty a Zobrazení (jen dotykové);
  - řádek s odpočtem rozmísťování a upozorněním na tah;
  - rozložení pro 667 × 331 na šířku i na výšku.
- [x] 2.2 Texty v `Texts.luau`: Nastavení, Efekty, vše/méně, Zobrazení, Mřížka/3D stůl. Krátké a česky. Smazat texty a stav přepínače zvuku.
- [x] 2.3 `BoardFlat`: odstranit přepínače Zvuk, Efekty a pohledu, uvolnit místo v panelu. Tlačítko Nastavení u stolu vedle Odejít.
- [x] 2.4 `AlbumView`: místo pro Nastavení vpravo od mincí. Otevření Nastavení zavře album.
- [x] 2.5 `Main.client.luau`:
  - nastavení z prvního souhrnu;
  - změny přes `SettingsSync` a `ProgressRequest`;
  - `settingsOpen` blokuje klepnutí na stůl a klávesy;
  - řádek limitu dostává `secondsLeft` a `TURN_WARNING`.
- [x] 2.6 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 2.7 Bez nápisu obtížnosti u stolu, Nastavení vedle Odejít, bez rezervy pro skok, na výšku místo na příklady jen při souboji.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Počítač, 1280 × 720:
  - na ostrůvku Album, mince a Nastavení;
  - u stolu Odejít a Nastavení, žádné samostatné přepínače;
  - v okně jen Efekty, bez Zvuku a Zobrazení;
  - s otevřeným oknem klávesa 7 nezmění číslo;
  - klepnutí mimo okno ho zavře a zamíření zůstane.
- [x] 3.2 Uložení: dát Efekty „méně“, zastavit Play a spustit znovu. Volba zůstane a zvuky hrají.
- [x] 3.3 Partie dvou hráčů (2 Players): Nastavení otevřené při rozmísťování ukazuje odpočet, při tahu po 60 s ukazuje upozornění.
- [x] 3.4 Device Simulator 667 × 375 na šířku i na výšku:
  - okno se vejde i s křížkem;
  - Zobrazení přepne mezi Mřížkou a 3D stolem;
  - tlačítka mají aspoň 44 bodů.
