# Tasks

## 1. Pravidla barev
- [x] 1.1 `Config.SEA_COLORS` (modre 0, bonbony 200, koral 600, perlet 1500), `PURCHASE_COOLDOWN` 0,5, `LEADERBOARD_REFRESH` 60, `LEADERBOARD_OFFSET`.
- [x] 1.2 `Progress`:
  - `spent`, `colors` a `color` ve stavu, `sanitize` a `merge` (starý stav dá 0, prázdné barvy a `modre`);
  - `Progress.balance`, `Progress.buy` a `Progress.choose`;
  - v souhrnu `coins` jako zůstatek a nově `earned`, `colors` a `color`.

  Scénáře v `tests/scenare.json`:
  - nákup 250 → 50;
  - málo mincí;
  - podruhé;
  - neznámá barva;
  - volba nekoupené;
  - starý stav 900;
  - spojení utracených mincí a barev.

  `lune run tests/run` projde.
- [x] 1.3 `SeaTheme`: podoby `bonbony`, `koral` a `perlet`, `forLevel(level, color)`. Test kontrastu všech podob (stejné dvojice 4,5 : 1 jako u Modrého moře, zásah, voda a potopená loď proti vodě aspoň jako na Modrém moři). Testy projdou.

## 2. Server
- [x] 2.1 `ProfileCore`:
  - `buy` a `choose` s ověřením typů, limitem četnosti a odmítnutím před načtením;
  - po úspěchu souhrn a hned uložení;
  - `env.onSaved` po úspěšném uložení.

  `ProfileService` přijme `ProgressRequest(action, id)`. `rojo build` projde.
- [x] 2.2 `src/shared/Leaderboard.luau`: `rows` (řazení, bez nul a záporných id, nejvýš 10, „1 240“). Testy v Lune.
- [x] 2.3 `src/server/LeaderboardService.luau`:
  - zápis do `Wins_v1` a `Coins_v1` po uložení, jen při změně a jen pro `UserId > 0`;
  - čtení po 60 s, jména přes `UserService`, jedno upozornění při chybě;
  - tabule `Zebricek` (postavit, nebo použít ručně postavenou);
  - `leaderstats` Výhry a Mince.

  Napojit v `Main.server`. `rojo build` projde.

## 3. Klient
- [x] 3.1 `src/client/ColorShop.luau`: `cards(summary)` (stav každé barvy, cena nebo Zdarma, Koupit, Použít nebo Používáš, „Ještě N mincí.“) a `confirmText`. Texty v `Texts`. Testy v Lune.
- [x] 3.2 `AlbumView`:
  - záložky Album a Barvy moře;
  - karty barev s náhledem 3 × 3;
  - potvrzení Koupit / Zpět;
  - rozložení na šířku 4 × 1, na výšku 2 × 2, tlačítka aspoň 44 bodů.

  Pilulka ukazuje zůstatek.
- [x] 3.3 `Main.client` volí podobu moře podle `summary.color`. `BoardFlat` bere okraj z aktuální podoby. `rojo build` projde.

## 4. Simulace
- [x] 4.1 Průchody v `tests/simulace.luau`:
  - nákup 250 → 50 a souhrn;
  - málo mincí;
  - 10 požadavků za 0,5 s prodá nejvýš jednou;
  - nákup před načtením odmítnut;
  - odpojení po nákupu 700 → 100 a Korálový útes zvolený;
  - výpadek uložení po nákupu nic neztratí;
  - získané mince se nákupem nemění.

  Testy projdou.

## 5. Zkouška
- [x] 5.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 5.2 Studio, jeden hráč (s přístupem k API):
  - nahrát mince partiemi, nebo dočasně v příkazové řádce serveru;
  - koupit Bonbony s potvrzením, zkusit Zpět;
  - zvolit a sednout k lehkému, střednímu a těžkému stolu;
  - odejít a vrátit se.
- [x] 5.3 Studio:
  - tabule v zátoce stojí mimo záběr od stolu;
  - ukáže „Žebříček se načítá.“, nebo pořadí;
  - seznam hráčů vpravo nahoře má Výhry a Mince;
  - ve 2 Players každý vidí své moře.
- [x] 5.4 Device Simulator 667 × 375 na šířku i na výšku: záložka Barvy moře bez posouvání, potvrzení a tlačítka aspoň 44 bodů, plochá mřížka v Bonbonech a Perleti čitelná.
