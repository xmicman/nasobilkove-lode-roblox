# Tasks

## 1. Pravidla
- [x] 1.1 `Config`: `TURN_WARN` 60, `TURN_FORFEIT` 60, `FORFEITS_TO_BOT` 3. `lune run tests/run` projde.
- [x] 1.2 `GameLogic.pass(state, player)` s chybami `not_your_turn` a `wrong_phase`. Scénáře propadnutí do `tests/scenare.json` (část `partie` nebo nová `propadnuti`). Testy projdou.
- [x] 1.3 `src/shared/TableRules.luau`: `onLeave`, `turnStep`, `afterForfeit`, `startTogether`. Scénáře do nové části `stul` v `tests/scenare.json`:
  - odchod při rozmísťování, v souboji s počítačem, v souboji dvou hráčů a po konci;
  - 59, 60, 119 a 120 s;
  - 2. a 3. propadnutí;
  - start po usednutí a po odvetě obou.
  
  Testy projdou.
- [x] 1.4 `MatchView`:
  - `foe`, `foeReplaced`, `youReplaced`, `waitingAgain`, `turnWarning`;
  - události `forfeit`, `foe_left`, `replaced`;
  - `idle` s `reason`.
  
  Rozšířit `tests/matchview.luau`: pohled `Seat1` v partii dvou hráčů neobsahuje lodě `Seat2` při rozmísťování ani v souboji. Testy projdou.

## 2. Server
- [x] 2.1 `MatchService` na strany `sides`, zatím jen partie s počítačem. Chování beze změny. `rojo build` projde.
- [x] 2.2 Partie dvou hráčů:
  - start po usednutí druhého;
  - souběžné rozmístění a společný konec rozmísťování;
  - rozesílání pohledu oběma;
  - ověření akcí proti straně.
  
  `rojo build` projde.
- [x] 2.3 Odchod podle `TableRules.onLeave`: zrušení, předání strany počítači s událostí `foe_left`, zrušení čekání na odvetu. `rojo build` projde.
- [x] 2.4 Odveta a Hrát spolu: `again` obou, `start` čekajícího hráče po partii s počítačem, `idle` s `reason`. `rojo build` projde.
- [x] 2.5 Limit na tah: kontroly podle `turnId`, upozornění, propadnutí přes `GameLogic.pass`, převzetí počítačem po třetím. `rojo build` projde.

## 3. Klient
- [x] 3.1 `Texts` a `tests/texts.luau`: texty podle soupeře a nové zprávy:
  - „Začíná soupeř.“, „Soupeř vystřelil…“, „Tentokrát vyhrál soupeř.“, „Výstřelů: ty 9, soupeř 10.“;
  - „Soupeř odešel. Dohraje za něj počítač.“, „Tah přešel na soupeře.“, „Za tebe teď dohraje počítač.“;
  - „Čekáme na soupeře.“, „Tady se zrovna hraje. Počkej na konec partie.“, „Jsi na tahu. Vyber políčko a vystřel.“;
  - „Hrát spolu“.
  
  Testy projdou.
- [x] 3.2 `Main.client` a `MatchPanel`:
  - zprávy podle `payload.foe`;
  - tlačítko Hrát spolu, čekání na odvetu a upozornění na tah;
  - nové události;
  - `youReplaced` vypne střelbu.
  
  `rojo build` projde.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 4.2 Studio, jeden hráč: partie s počítačem funguje jako dřív, včetně Hrát znovu, odchodu a nápisu na konci.
- [x] 4.3 Studio, Test → 2 Players:
  - druhý si sedne a partie začne sama;
  - oba rozmisťují, souboj až po Hotovo obou;
  - střídání a efekty u obou;
  - výhra a prohra se „soupeřem“;
  - odveta až po klepnutí obou.
- [x] 4.4 Studio, 2 Players, odchody:
  - při rozmísťování: zbylý vidí Hrát s počítačem;
  - v souboji: zpráva a počítač dohraje;
  - po konci: zbylému se nabídne Hrát s počítačem;
  - přisednutí k partii s počítačem: čekání a pak Hrát spolu.
- [x] 4.5 Studio, 2 Players, limit: pro zkoušku dočasně `TURN_WARN` 10 a `TURN_FORFEIT` 10 v `Config`, pak vrátit:
  - upozornění;
  - propadnutí tahu;
  - po třetím hraje za hráče počítač;
  - v partii s počítačem limit neplatí.
- [x] 4.6 Device Simulator 667 × 375 a skutečný telefon (po Publish) proti hráči na počítači: texty se vejdou a tlačítka jdou trefit.
