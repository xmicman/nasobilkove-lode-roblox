## 1. Rozvržení a testy

- [x] 1.1 `Config.SIGNS.arrow` (deska, rám, hrot, výšky šipek, sloup) a `TAG_SIGNPOST`.
- [x] 1.2 `LobbyLayout.signpost`: střed prostředního ostrůvku, pro každou obtížnost směr k začátku lávky a výška.
- [x] 1.3 `SignStyle.arrowPieces` a `SignStyle.postPieces` (sloup s patkou a kostkou).
- [x] 1.4 Sekce `rozcestnik` v `tests/scenare.json` a testy v `tests/lobby.luau`:
  - šipky míří k lávkám s odchylkou nejvýš 5°;
  - spodní hrana aspoň 6,5 studu;
  - šipky se navzájem nepřekrývají;
  - místa příchodu aspoň 3 study od sloupu, nic se nepřekrývá se žebříčkem a modelem;
  - nejvýš 24 dílů a 6 SurfaceGui;
  - nápisy v cs a en.

## 2. Stavba a texty

- [x] 2.1 `EnvironmentService`: postaví rozcestník přes `SignBoard`, šipky s atributem `Level` a dvěma `SurfaceGui`.
- [x] 2.2 `WorldTexts`: nápis a hvězdy na šipkách z `Texts.LEVEL_NAMES`, při změně jazyka se obnoví.
- [x] 2.3 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Na počítači: po příchodu z několika míst je vidět aspoň dvě šipky. Každá míří ke své lávce a nápis se čte i zezadu. Postava projde pod šipkami.
- [x] 3.2 V emulátoru telefonu 667 × 375: nápisy jsou čitelné z místa příchodu a pohyb je plynulý.
