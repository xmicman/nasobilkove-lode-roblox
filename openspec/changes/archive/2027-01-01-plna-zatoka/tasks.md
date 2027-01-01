## 1. Příchod

- [x] 1.1 `Config.luau`: `SPAWN_SPOTS = 12`, `SPAWN_GAP = 3`.
- [x] 1.2 `src/shared/SpawnSpots.luau`: `layout` (místa uvnitř ohrady prostředního ostrůvku, mimo strom a maják) a `pick` (volné místo, jinak nejdál od ostatních).
- [x] 1.3 `EnvironmentService`: v `CharacterAdded` přesunout postavu na `SpawnSpots.pick`. Stávající přesun na Start pro postavy objevené před zátokou použije stejná místa.

## 2. Testy

- [x] 2.1 Testy `SpawnSpots`: 12 míst uvnitř ohrady, každá dvě aspoň 3 study, `pick` s 11 obsazenými vrátí to volné, s 12 obsazenými to nejvzdálenější.
- [x] 2.2 `tests/simulace.luau`: 6 stolů, 12 klientů, střídání výstřelů, u T4 soupeř odejde po 5 výstřelech. Ostatní partie doběhnou, každý dostal jen stav svého stolu, kontrola F2 v každém pohledu.
- [x] 2.3 Kontrola zdroje: `stateEvent` v `src/server` jen přes `FireClient`, nikde `FireAllClients` se stavem partie.
- [x] 2.4 `docs/plan.md`: poznámka „Limit serveru je 12 hráčů (6 stolů po 2 místech), nastavuje se v Creator Hubu. Při změně počtu stolů se mění i tam.“
- [x] 2.5 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Test se 4 klienty (Clients and Servers): všichni se objeví na různých místech prostředního ostrůvku, nikdo ve vodě.
- [x] 3.2 Dvě partie u dvou stolů najednou: výstřel u jednoho stolu nemá zvuk ani efekt u druhého.
- [x] 3.3 Jeden hráč odejde uprostřed souboje: druhá partie běží dál.
