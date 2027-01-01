## 1. Výběr skladeb

- [x] 1.1 V Creator Store najít 3 až 4 kandidáty na skladbu zátoky a na skladbu stolu (hudba s licencí Robloxu, délka aspoň 1 minuta, bez zpěvu).
- [x] 1.2 Kandidáty pustit ve Studiu k poslechu a vybrané id zapsat do `Config.MUSIC`. Vybíráš ty.

## 2. Plán a nastavení

- [x] 2.1 `Config.MUSIC` (id `bay` a `table`, hlasitost 0,3, `fade` 1,5, `duck` 0,5) a `SETTINGS_DEFAULT.music = "on"`.
- [x] 2.2 `src/shared/MusicPlan.luau`: skladba a hlasitost podle usednutí, efektu a volby.
- [x] 2.3 `Progress`: hodnota nastavení `music`, `sanitizeSettings` se 2 až 4 klíči, staré nastavení bez `music` jako "on".
- [x] 2.4 Texty `MUSIC`, `MUSIC_ON`, `MUSIC_OFF` v `cs.luau` a `en.luau`.

## 3. Klient

- [x] 3.1 `src/client/Music.luau`: dva `AudioPlayer` přes `Wire` na `AudioDeviceOutput`, smyčka, prolnutí a ztlumení tweenem, prázdné id bez přehrávače.
- [x] 3.2 `SettingsView`: řádek Hudba s callbackem `onMusic`. `Main.client` napojí usednutí, efekt výstřelu a převzetí uloženého nastavení.

## 4. Testy

- [x] 4.1 Sekce `hudba` v `tests/scenare.json` a `tests/hudba.luau`:
  - skladba podle místa;
  - vypnutá dává nil;
  - ztlumení při efektu;
  - prolnutí 1,5 s.
- [x] 4.2 `tests/settings.luau`:
  - nastavení s `music` on i off;
  - staré bez `music`;
  - podvržená hodnota „loud“ se zahodí.
- [x] 4.3 Kontrola zdrojů a kontroly projektu:
  - hudba jen přes `AudioPlayer` v `src/client/Music.luau`, server o hudbě nic neví;
  - `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 5. Vítězná písnička

- [x] 5.1 Kandidáty na vítěznou skladbu (15 až 35 s, bez zpěvu) pustit k poslechu, vybrané id zapsat do `Config.MUSIC.win`. Vybíráš ty.
- [x] 5.2 `MusicPlan`: stav `victory`, skladba `win` má přednost před hudbou stolu, vypnutá hudba ji vypne.
- [x] 5.3 `Music`: přehrávač `win` bez smyčky od začátku, `onWinEnded`. `Main.client` zapne `victory` po dopadu poslední rakety při výhře a vypne ji při Hrát znovu, odchodu a konci skladby.
- [x] 5.4 Testy v `tests/hudba.luau` a `tests/scenare.json`: výhra, výhra s vypnutou hudbou, po konci písničky zpět hudba stolu, prohra beze změny.

## 6. Ruční zkouška ve Studiu

- [ ] 6.1 Na počítači:
  - v zátoce hraje skladba zátoky, po usednutí se prolne do skladby stolu;
  - při výstřelu je hudba tišší;
  - vypínač hudbu ztiší, ale zvuky výstřelů zůstanou;
  - po výhře zazní vítězná písnička a pak se vrátí hudba stolu, při prohře ne.
- [x] 6.2 V emulátoru telefonu 667 × 375: řádek Hudba se vejde do okna Nastavení a hudba hraje plynule.
- [x] 6.3 Po odchodu a novém příchodu zůstane vypnutá hudba vypnutá.
