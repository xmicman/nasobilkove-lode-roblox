## 1. Server

- [x] 1.1 `Config.luau`: `CAPTAIN_STAY = 3` s komentářem, že musí být větší než `SHOT_END`.
- [x] 1.2 `TableSign.luau`: pole `stays` ve `Status`, `computerSeats` ve fázi `finished` vrátí jména postav jen se `stays`, `signature` ho zahrne.
- [x] 1.3 `TableMatch.luau`: při konci partie zapsat čas konce, `publish` posílá `stays` do `CAPTAIN_STAY`, `env.delay(CAPTAIN_STAY)` pak stav zveřejní znovu, jen když je u stolu pořád stejná partie.

## 2. Testy

- [x] 2.1 `tests/scenare.json` (sekce cedulky): případy „Po konci partie postava ještě sedí“ (`finished`, `stays`) a „Po konci partie bez postavy“. `tests/lobby.luau` předá `stays`.
- [x] 2.2 `tests/simulace.luau` (postava počítače): po posledním výstřelu za 2,2 s postava sedí a `sit` na její sedadlo vrátí false, za 4 s postava není a `sit` projde. Totéž při prohře hráče a u postavy za odešlého hráče. Nová hra 1 s po konci: postava nové hry po 3 s nezmizí.
- [x] 2.3 Kontrola `Config.CAPTAIN_STAY > Config.SHOT_END`.
- [x] 2.4 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Počítač: hra s počítačem, potopit poslední loď. Postava sedí, dokud raketa nedopadne a efekt nedoběhne, pak zmizí.
- [x] 3.2 Prohra: nechat počítač vyhrát (jeden zbylý tah), postava zmizí až po dopadu.
- [x] 3.3 Emulátor telefonu 667 × 375: totéž na ploché mřížce.
