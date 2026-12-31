## 1. Rozložení a testy

- [x] 1.1 `Config.LOBBY`: `moloX = 24.5`, nové `pathWidth = 4`.
- [x] 1.2 `LobbyLayout.seatPaths(layout)`: pro 12 sedadel dva úseky (po chodníku a napříč ke stolu).
- [x] 1.3 `tests/lobby.luau`:
  - „molo na palubě“ nahradit „molo na ostrůvku uvnitř ohrady“ (nejvzdálenější roh do 32,48 − 0,5 od středu ohrady);
  - nový „molo mimo okraj paluby“ (nejbližší roh aspoň 19,88 + 1 od středu ostrůvku);
  - nový test volné cesty ke všem 12 sedadlům (úseky proti stolům, molům, stanům a cedulkám);
  - molo za stolem (vně od chodníku) naproti moři své strany (`z = ±PLATE_Z`);
  - lodě na obou molech stolu míří proti sobě.
- [x] 1.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Server

- [x] 2.1 `TableService.buildMolo`: postavit na zem podle paprsku dolů (záloha výška paluby s `warn`), všem dílům `CanCollide = false`.
- [x] 2.2 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [x] 3.1 Na všech třech ostrůvcích dojít z lávky ke všem 12 židlím bez obcházení.
- [x] 3.2 Molo stojí na písku nebo palubě, nevisí ve vzduchu a nepřekrývá sloupky paluby ani ohradu.
- [x] 3.3 Projít molem: hráč se nezasekne.
- [x] 3.4 Ze `Seat1` i `Seat2` na počítači i telefonu molo nezakrývá desku.
- [x] 3.5 Při rozmísťování ubývají lodě na správném molu, po konci partie jsou zpátky.
