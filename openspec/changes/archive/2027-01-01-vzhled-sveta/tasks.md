## 1. Paleta

- [x] 1.1 `Config.luau`: `WORLD_COLORS` (sand, wood, trunk, foliage, water) a `WORLD_MAX_SATURATION = 0.65`.
- [x] 1.2 `src/shared/WorldPalette.luau`: `kind` (druh dílu podle skupiny, materiálu a barvy) a `plan`, který zachová poměr jasu dílů stejného druhu ve skupině.
- [x] 1.3 `EnvironmentService.buildLobby`: přebarvit skupiny `More`, `Ostrov`, `Obzor`, `Paluba`, `Strom`, `Koruna` a `Drobnosti` podle druhu dílu na začátku `buildLobby`, před kopiemi ostrůvků, jen u zátoky postavené serverem. Lávky dál podle paluby.

## 2. Testy

- [x] 2.1 Test palety: sytost pod stropem, voda kolem ostrůvků méně sytá a tmavší než modré moře na stole, teplý odstín písku, dřeva a kmene, `recolor` zachová pořadí jasu.
- [x] 2.2 Kontrola zdroje: `SeaTheme` beze změny, `EnvironmentService` nepřidává díly, světla ani částice (jen `Color`).
- [x] 2.3 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Den: zátoka teplejší a sytější, moře na stole nejvýraznější u lehkého, středního i těžkého stolu.
- [x] 3.2 Noc: totéž, zvlášť s mořem Perleť.
- [x] 3.3 Emulátor telefonu 667 × 331: plynulé jako dřív.
