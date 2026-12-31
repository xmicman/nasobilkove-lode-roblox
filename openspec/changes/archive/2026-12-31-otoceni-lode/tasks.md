## 1. Kód a testy

- [x] 1.1 `Config.ROTATE_SECONDS = 0.25`. `Texts.ROTATE = "Otočit"`, smazat `HORIZONTAL` a `VERTICAL`.
- [x] 1.2 `src/client/ShipIcon.luau`: dílky lodě v barvách ploché mřížky, kruhová šipka, `set(length, vertical, animate)`, `setEnabled`.
- [x] 1.3 `MatchPanel`: tlačítko `Direction` s `ShipIcon`, název „Otočit“ jen při šířce aspoň 150 bodů, plocha aspoň 44 × 44. `view` dostane `shipLength`.
- [x] 1.4 `MatchMessages`: `Panel.shipLength = Placement.nextLength(...)`, `buttons` vrací `direction` s `text = Texts.ROTATE`, `ship = {length, vertical}` a `enabled = shipLength ~= nil and not placingDone`.
- [x] 1.5 `Main.client`: `onDirection` otočí s animací jen bez „méně efektů“, po položení a zvednutí se obrázek obnoví bez animace.
- [x] 1.6 Testy:
  - `tests/messages.luau` a `tests/simulace.luau`: místo „Vodorovně“ „Otočit (3 naležato)“, otočení, další loď, zvednutí a vše položeno;
  - `tests/texts.luau`: žádný text neobsahuje „odorovn“ ani „visle“.
- [x] 1.7 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Náhled lodě

- [x] 2.1 `Placement.preview` a testy v `tests/run.luau` podle nové sekce `nahled` v `tests/scenare.json`:
  - kraj [5,9];
  - zakázané místo vedle lodě;
  - políčko s lodí → nil;
  - všechny položené → nil;
  - shoda s `Placement.tap` pro všech 100 políček a oba směry.
- [x] 2.2 `BoardFlat.pickOwn` a vzhled náhledu v `SeaSurface` (průhledná loď, červená na zakázaném místě).
- [x] 2.3 `Board3D`: průhledný model lodě pro náhled, červený na zakázaném místě, `setPreview(cells, ok)`.
- [x] 2.4 `Main.client`: myš (pohyb, puštění), dotyk (stisk, posun, puštění, mimo moře nic), bez dvojitého položení přes `onTap`, náhled se otočí s tlačítkem Otočit.
- [x] 2.5 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [x] 3.1 Mřížka: obrázek ukazuje 3, 2, 2 dílky a směr odpovídá položené lodi. Klepnutí plynule otočí, s Efekty „méně“ hned.
- [x] 3.2 3D stůl na telefonu ze `Seat1` i `Seat2`: loď nastojato na obrázku leží na stole nastojato.
- [x] 3.3 Zvednutí lodě po položení všech, tlačítko se znovu zapne s její délkou. Po položení všech je neaktivní.
- [x] 3.4 Telefon 667 × 331 na šířku i na výšku: tlačítko má aspoň 44 × 44 a obrázek je celý vidět.
- [x] 3.5 Náhled na počítači: pod myší u kraje, červený na zakázaném místě, nad lodí žádný. Na mřížce i na 3D stole.
- [x] 3.6 Náhled na telefonu: držet, posunout a pustit; pustit mimo moře; krátké klepnutí. Na mřížce i na 3D stole.
