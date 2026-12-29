# Tasks

## 1. Stůl na serveru
- [x] 1.1 `TableService`: najít `GameTable`, nebo ho postavit z modelů v `ReplicatedStorage.Assets`
- [x] 1.2 Usednutí a odchod: atributy `TableId` a `Side`, úklid při odpojení a obnovení postavy
- [x] 1.3 `Main.server.luau` službu spustí

## 2. Kamera a sezení na klientovi
- [x] 2.1 `CameraController`: plynulý přesun na stranu hráče a návrat
- [x] 2.2 Tlačítko Odejít a návrat běžného pohybu

## 3. Mřížka a míření
- [x] 3.1 `BoardModel`: zamíření, zrušení, pruhy, mezisoučty a příklad v obou pořadích
- [x] 3.2 Test `BoardModel` v Lune: 6 × 5, 6 × 6 a 1 × 7, spouští se z `tests/run.luau`
- [x] 3.3 `Board3D`: vykreslení, popisky podle strany a výběr políčka raycastem
- [x] 3.4 `BoardFlat`: plochá mřížka na šířku i na výšku

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 4.2 Studio: usednout na obě strany, zamířit, odejít, obnovit postavu
- [x] 4.3 Emulátor telefonu 667 × 375 na šířku i na výšku, 20 klepnutí na předem daná políčka (iPhone 7 v Device Simulatoru, myš: 20 z 20)
- [x] 4.4 Skutečný telefon: zapsat, kolik z 20 klepnutí trefilo správné políčko (iPhone 17 Pro, prstem: 20 z 20)
