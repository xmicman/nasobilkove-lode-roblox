## Why

Postava počítače zmizí ve chvíli, kdy server rozhodne o konci partie. Raketa posledního výstřelu ale na stole ještě letí a dopadne až zhruba po 1 s, celý efekt doběhne za 2,2 s (`Config.SHOT_END`). Hráč tak vidí, že postava utekla před dopadem. Požadavek „Postava počítače u stolu“ dnes přímo chce, aby zmizela do 1 sekundy od konce.

## What Changes

- Po konci partie zůstane postava počítače sedět ještě 3 s (`Config.CAPTAIN_STAY`), tedy déle, než doběhne efekt posledního výstřelu. Pak do 1 sekundy zmizí.
- Během těch 3 s si na její sedadlo nikdo nesedne, jako během partie.
- Platí to pro výhru i prohru počítače a pro postavu, která převzala místo odešlého hráče.
- Když hráč během těch 3 s začne novou hru s počítačem, postava nové hry nahradí tu starou jako dnes.
- Zrušení partie při rozmísťování se nemění: postava zmizí do 1 sekundy.
- Nepatří sem: pohyb nebo reakce postavy na zásah, cedulka, efekty výstřelů.

## Capabilities

### New Capabilities

### Modified Capabilities
- `pocitac-u-stolu`: požadavek „Postava počítače u stolu“, postava po konci partie sedí ještě 3 s.

## Impact

- `src/shared/Config.luau`: `CAPTAIN_STAY = 3`.
- `src/shared/TableSign.luau`: stav stolu pozná, že postava po konci ještě sedí (`computerSeats`).
- `src/shared/TableMatch.luau`: po konci partie pošle stav s postavou a po `CAPTAIN_STAY` nový stav bez ní.
- `tests/scenare.json` (cedulka, nové případy), `tests/lobby.luau`, `tests/simulace.luau` (postava počítače).
- Klient a `TableService` se nemění, postavu dál staví podle `TableSign.computerSeats`.
