## 1. Pravidla a server

- [x] 1.1 `Placement.move` a `Placement.movePreview` podle návrhu (úchop, posun u kraje, kontrola bez přesouvané lodě, kódy moved/same/blocked/bad, stejné místo v seznamu).
- [x] 1.2 Sekce `presun` v `tests/scenare.json` (scénáře ze specifikace, podvržená data: text místo čísla, 0, 11, desetinné číslo, `from` mimo loď) a testy v `tests/placement.luau`.
- [x] 1.3 Úkon `move` v `TableMatch` přes `placingMatch`, povolení a četnost v `TableService`. Test v `tests/simulace.luau`: přesun, odmítnutí po Hotovo, Vzít loď zpátky po přesunu.
- [x] 1.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Klient

- [x] 2.1 `Main.client`: chycení lodi, začátek tažení na jiném políčku, náhled z `movePreview`, puštění pošle `move`, klepnutí bez tažení `place`, zrušení při Nastavení, Hotovo a konci rozmísťování.
- [x] 2.2 Klávesa R a Otočit během tažení otočí přetahovanou loď, směr příští lodě zůstane. Otočit je během tažení aktivní.
- [x] 2.3 `BoardFlat` a `Board3D`: přetahovaná loď zeslabená, náhled na novém místě.
- [x] 2.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [x] 3.1 Počítač: Náhodně, přetáhnout trojku myší za prostřední díl, u kraje, na zakázané místo a mimo moře.
- [x] 3.2 Počítač: během tažení R otočí loď, tlačítko Otočit ukazuje dál směr příští lodě.
- [x] 3.3 Telefon na mřížce i na 3D stole: přetažení prstem, otočení druhým prstem na Otočit, klepnutí bez tažení loď zvedne.
- [x] 3.4 Po Hotovo loď chytit nejde. Vzít loď zpátky po přesunu zvedne naposledy položenou.
