# Tasks

## 1. Rozložení a cedulky
- [x] 1.1 `Config`: `LOBBY_DISTANCE`, `ISLET_SCALE`, `BRIDGE_WIDTH`, polohy stanu, stolů, mol a cedulek na ostrůvku, `LEADERBOARD_SPOT` vůči středu.
- [x] 1.2 `src/shared/LobbyLayout.luau` a `tests/lobby.luau`:
  - 2 stoly od každé obtížnosti, jména a `Level`;
  - židle a mola na palubě, nic se nepřekrývá;
  - lávky spojují paluby;
  - mezi kamerou a deskou každé židle není stan ani jiný stůl;
  - ostrůvky mimo maják a obzor.

  Testy projdou.
- [x] 1.3 `src/shared/TableSign.luau`: `text` a `ships`. Ve `scenare.json`:
  - nikdo;
  - jeden nehraje;
  - jeden s počítačem;
  - dva;
  - položená loď délky 3;
  - Náhodně;
  - souboj;
  - konec.

## 2. Server
- [x] 2.1 `EnvironmentService`: střed, tři ostrůvky (`ISLET_SCALE`), lávky s neviditelnými stěnami, `Hranice` bez dílů na lávkách, `Start` na jihu středu. Ruční `Zatoka` nebo `GameTable` dál zastaví stavbu.
- [x] 2.2 `TableService`:
  - 6 stolů s `Level`, stany, mola s loděmi a cedulky;
  - hlídá všechna sedadla;
  - `setStatus(tableId, status)` nastaví cedulku a mola.

  Ruční `GameTable` beze změny.
- [x] 2.3 `TableMatch` `env.onStatus` po změně obsazení, fáze a po položení lodě. `MatchService` ho napojí. Simulace: dva stoly najednou, cedulka a mola při rozmístění, souboji, konci a odchodu.
- [x] 2.4 `LeaderboardService`: tabule na středním ostrůvku podle `LobbyLayout`. `rojo build` projde.

## 3. Klient
- [x] 3.1 `SeaSurface` s volbou `idle` a `IdleSea` ji použije pro všechny stoly.
- [x] 3.2 Sedícímu hráči skrýt cedulky. `rojo build` projde.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 4.2 Studio, jeden hráč (ověřil Claude přes MCP i člověk):
  - začátek na středu;
  - cesta ke všem třem ostrůvkům bez skákání, z lávek nejde spadnout;
  - u každé obtížnosti si sednout, deska celá vidět;
  - molo ubývá při rozmísťování a cedulka se mění;
  - tabule žebříčku na středu.
- [x] 4.3 Studio, 3 Players: dvojice u jednoho lehkého stolu a třetí s počítačem u druhého, cedulky „Hraje se“ a „Hraje s počítačem“, třetí nevidí cizí partii.
- [ ] 4.4 Device Simulator 667 × 375 na šířku i na výšku: plynulá chůze přes lávku, cedulky čitelné z lávky, u stolu se nic nezměnilo. Po Publish (soukromě) totéž ve webové verzi přes claude-in-chrome. (Nezkoušeno, přenáší se do ruční zkoušky změny pocitac-u-stolu.)
