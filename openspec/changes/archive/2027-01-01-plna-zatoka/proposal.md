## Why

V Creator Hubu je limit serveru 12 hráčů, tedy 6 stolů po 2 místech. Hra to zatím nikde neověřuje. Všichni hráči se navíc objevují na jednom místě Start (6 × 3,5 studu), takže když jich přijde víc najednou, objeví se v sobě a postavy se rozstrkají, některé i do vody.

## What Changes

- **Plná zátoka:** 12 hráčů hraje 6 partií najednou a partie se neovlivňují. Hra to už dnes splňuje, protože `TableMatch` drží partie podle stolu. Doplní se jen test.
- **Příchod:** nová postava se objeví na volném místě na prostředním ostrůvku. Míst je aspoň 12, každé aspoň 3 study od ostatních, všechna uvnitř ohrady. Výběr místa je čistá funkce v `src/shared`, aby šla testovat.
- **Cizí stoly:** efekty, zvuky a animace běží jen pro vlastní stůl. Hra to už splňuje, server posílá stav jen přes `FireClient` hráči u stolu. Doplní se test zdroje.
- **Soukromí (F2):** každý dostává jen stav své partie. Ověří simulace plné zátoky.
- **Simulace v Lune:** 6 partií současně, v jedné soupeř odejde.
- **Ruční zkouška:** ve Studiu s více klienty.
- **`docs/plan.md`:** poznámka, že limit serveru je 12 a při změně počtu stolů se mění i v Creator Hubu.

## Capabilities

### New Capabilities

### Modified Capabilities
- `lobby`: nové požadavky „Plná zátoka“, „Příchod více hráčů najednou“ a „Cizí stoly nezatěžují“.
- `automaticke-testy`: nový požadavek „Simulace plné zátoky“.

## Impact

- **Nový kód:**
  - `src/shared/SpawnSpots.luau`: místa a výběr volného místa;
  - `src/server/EnvironmentService.luau`: postava se po objevení přesune na vybrané místo.
- **Laditelná čísla do `Config.luau`:** počet míst a nejmenší vzdálenost.
- **Testy:**
  - nová simulace v `tests/simulace.luau`;
  - kontrola zdroje, že server neposílá stav partie přes `FireAllClients`;
  - testy míst.
- **Dokumentace:** `docs/plan.md`.
- **Beze změny:** `TableMatch`, `MatchView` a pravidla.
