# Tasks

## 1. Co hráč vidí
- [x] 1.1 `src/client/MatchMessages.luau`: `prompt`, `describe`, `infoLines`, `buttons` a `fireTitle` přesunuté z `Main.client` beze změny chování. Testy v `tests/messages.luau`:
  - čekání po Hotovo;
  - Hrát spolu;
  - čekání na odvetu;
  - připomínka počítače;
  - upozornění na tah;
  - texty podle soupeře.
  
  `lune run tests/run` projde.
- [x] 1.2 `Main.client` volá `MatchMessages`, `MatchPanel.View` se nemění. `rojo build` projde.

## 2. Logika serveru do čistých modulů
- [x] 2.1 `src/shared/ProfileCore.luau` s `Env`. `ProfileService` jen sestaví `Env` z `DataStoreService`, `task`, `os.time`, `warn` a `RemoteEvent`. `rojo build` projde.
- [x] 2.2 `src/shared/TableMatch.luau` s `Env`. `MatchService` jen sestaví `Env` z `TableService`, atributů, `task`, `os.clock`, `Random` a `RemoteEvent`. `rojo build` projde.

## 3. Simulace
- [x] 3.1 `tests/sim/Clock.luau`, `Store.luau`, `World.luau`, `Client.luau`. Krátký test samotných hodin a úložiště. Testy projdou.
- [x] 3.2 `tests/simulace.luau`: průchody s počítačem (výhra hráče, výhra počítače) a partie ve dvou až do výhry, včetně toho, co oba vidí. Testy projdou.
- [x] 3.3 Průchody odveta, přisednutí a Hrát spolu, odchody při rozmísťování, v souboji a po konci. Testy projdou.
- [x] 3.4 Limit na tah: 60 s, 120 s, třetí propadnutí, bez limitu proti počítači. Testy projdou.
- [x] 3.5 Odměny a ukládání: souhrn jen vlastní, odpojení a návrat, výpadek načtení 500 + 40, výpadek uložení. Testy projdou.
- [x] 3.6 Ochrana před klientem: mimo tah, nesedící hráč, špatné typy, požadavek s mincemi, výstřely po 0,2 s. Testy projdou.
- [x] 3.7 `tests/run.luau` spustí simulace. Celý běh do 10 sekund (změřit a zapsat do souhrnu). Chyby nalezené simulací opravit, nebo je popsat a zeptat se.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 4.2 Studio, jeden hráč: partie s počítačem do konce, souhrn odměn, album. Kontrola, že se refaktorem nic nerozbilo.
- [x] 4.3 Studio, 2 Players: start po usednutí, Hotovo obou, pár výstřelů a odchod jednoho. Do konce už dohrávat netřeba, to pokrývá simulace.
- [x] 4.4 Device Simulator 667 × 375: tlačítka a info po Hotovo a na konci partie vypadají jako dřív.
