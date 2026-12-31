## 1. Pravidla a rozměry

- [ ] 1.1 `src/shared/SignStyle.luau`: barvy, rozměry tří druhů tabulí, výška nápisu. `TableSign.color(code)`.
- [ ] 1.2 `LobbyLayout`: `tents` přejmenovat na `boards`, stejné místo čelem k lávce, `Config.LOBBY` bez `tentZ` (nové `boardZ`).
- [ ] 1.3 Sekce `tabule` v `tests/scenare.json`: barva cedulky pro free, waiting, computer, busy, počty dílů a SurfaceGui, výška nápisu 2,4.
- [ ] 1.4 `tests/lobby.luau`: tabule obtížnosti a cedulky nezasahují do cest k židlím ani nad desku stolu, všechny tabule nejvýš 200 dílů a 24 SurfaceGui, každá tabule obtížnosti čelem k lávce, žebříček čelem ke startu.
- [ ] 1.5 Texty v `cs.luau` a `en.luau`: `LEVEL_NAMES` (Lehký/Easy, Střední/Medium, Těžký/Hard), `boardMine`, smazat `TENT_NOTES`. `tests/lang.luau` hlídá stejné klíče.
- [ ] 1.6 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Tabule ve světě

- [ ] 2.1 `src/server/SignBoard.luau`: rám, lišta, rohy, patky, plocha, medailon, `SurfaceGui` s `LightInfluence = 0`, ikony mince, hvězd a poháru.
- [ ] 2.2 `EnvironmentService`: tabule obtížnosti místo stanu, smazat `assets/models/stan/`.
- [ ] 2.3 `TableService.buildSign` přes `SignBoard` (malá cedulka), barva lišty podle `TableSign.color` při změně stavu.
- [ ] 2.4 `LeaderboardService`: tabule přes `SignBoard` s pohárem, čelem ke `Start`, řádek `Vlastni`.
- [ ] 2.5 `WorldTexts`: texty tabulí obtížnosti, řádek `Vlastni` ze svých `leaderstats` (obnova při změně hodnot a jazyka).
- [ ] 2.6 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Nastavení u pravého okraje

- [ ] 3.1 `HudLayout`: na počítači a tabletu Nastavení 44 × 44 v řádku lišty (pravý okraj z `TopbarInset`), u stolu i mimo stůl stejně. `PLAYER_LIST_W` pryč.
- [ ] 3.2 `AlbumView` a `BoardFlat` umístí místo pro Nastavení do lišty (ScreenGui s `IgnoreGuiInset` nebo posun o `TopbarInset`).
- [ ] 3.3 `tests/hud.luau` a sekce `hud`: Nastavení u pravého okraje, v liště, mimo tlačítka Robloxu vlevo, stejné u stolu i mimo, mezera k Odejít aspoň 88.
- [ ] 3.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 4. Zkouška v Roblox Studiu

- [ ] 4.1 Ze středního ostrůvku jsou čitelné tři tabule obtížnosti s hvězdami, mincí a „× 1“ až „× 3“, ve dne i v noci.
- [ ] 4.2 Žebříček ze startu: pohár, sloupce a zelený řádek s vlastními výhrami a mincemi, po výhře se řádek obnoví.
- [ ] 4.3 Cedulky u stolů mění barvu a text: Volno, Čeká hráč, Hraje s počítačem, Hraje se. Nepřekáží v cestě k židlím a nezakrývají stůl.
- [ ] 4.4 Nastavení na počítači vpravo v liště u stolu i mimo stůl, se seznamem hráčů otevřeným i zavřeným. Na telefonu beze změny.
- [ ] 4.5 Telefon 667 × 331 v zátoce: plynulý pohyb, žádné zpomalení oproti dnešku.
