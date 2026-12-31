## 1. Dokument a pravidla

- [x] 1.1 `docs/invarianty.md`: M1 až M8, F1 až F3, U1 až U4, každý s číslem, větou, důvodem a názvem testu, nebo proč test nejde a co ho hlídá. Otevřená otázka k U1 (rozepsané číslo) a hranice U2 (limit na tah).
- [x] 1.2 `CLAUDE.md`: řádek v „Kde co je“, odkaz na `docs/invarianty.md` a věta „Invariant se nemění kvůli jiné změně. Když s ním požadavek koliduje, zastav se a zeptej se. Test invariantu se neupravuje, aby prošel.“
- [x] 1.3 `openspec/config.yaml`: do `rules.design` „Uveď, kterých invariantů z docs/invarianty.md se změna týká a proč je neporuší.“

## 2. Testy matematiky

- [x] 2.1 `tests/invarianty.luau` zapojený v `tests/run.luau`, vlastní tabulka a × b a seznam políček pro každé číslo.
- [x] 2.2 M1 až M5 a M8 průchodem všech 100 políček a čísel 1 až 100 (`cellsFor`, `GameLogic.fire`, `Hints.neighbour`, `rarity`).
- [x] 2.3 M6 pro 180 poloh lodi délky 2 a 160 poloh délky 3.
- [x] 2.4 Sekce `invarianty` v `tests/scenare.json`: 42 čísel, součet 100, druhé mocniny, počty poloh, zakázaná slova.
- [x] 2.5 `lune run tests/run` a `rojo build -o build.rbxl`.

## 3. Testy férovosti a učení

- [x] 3.1 M7 a F2 na 200 náhodných flotilách se semínky 1 až 200, pohledy obou stran při rozmísťování, souboji a konci, pohled před startem a stav cedulky.
- [x] 3.2 F1, F3 a U4 částečně: stejná tabulka pro obě strany, `GameLogic` nečte barvy ani postup, `fire` přijímá jen číslo.
- [x] 3.3 U1 a U3 na všech textech `Texts` v cs i en: složené příklady a všechny řetězce balíčků.
- [x] 3.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict`. Nalezená porušení zapsat do `docs/invarianty.md` a nahlásit, kód hry neopravovat.

## 4. Ruční zkouška ve Studiu

- [x] 4.1 Počítač: partie na středním stole, hra se chová stejně jako před změnou.
- [ ] 4.2 Emulátor telefonu 667 × 331: partie na lehkém stole, hra se chová stejně jako před změnou.
