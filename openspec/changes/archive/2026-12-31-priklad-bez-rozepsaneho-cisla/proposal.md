## Why

Na středním a těžkém stole se napsané číslo hned dosazuje do příkladu. Při psaní 35 k [6,5] tak na obrazovce stojí „6 × 5 = 35“, dokud dítě nevystřelí. Je to nepravdivý příklad jako hotová věta, přesně to zakazuje invariant U1 v `docs/invarianty.md`. Dnes je to tam vedené jako otevřená otázka a test U1 hlídá jen hotové příklady.

## What Changes

- Příklady u zamířeného políčka ukazují „?“, dokud výsledek není známý. Napsané číslo se do nich nedosazuje.
- Napsané číslo je dál vidět na tlačítku „Vystřelit 35“, jako dnes.
- Známý výsledek, tedy políčko odkryté dřívějším výstřelem, se v příkladu ukáže dál („6 × 5 = 30“). Je pravdivý.
- Otevřená otázka k U1 zmizí z `docs/invarianty.md` a test U1 bude kontrolovat i to, co klient do příkladu dosadí.
- U2 a texty se nemění.

## Capabilities

### New Capabilities

### Modified Capabilities
- `hraci-stul`: nový požadavek „Příklad bez rozepsaného čísla“. Ve scénáři okna Nastavení panel místo 6 × 5 = 3 ukazuje 6 × 5 = ? a „Vystřelit 3“.

## Impact

- `src/client/Main.client.luau`: výsledek v příkladu bere jen známý výsledek, ne napsané číslo.
- `src/client/BoardModel.luau`: nová čistá funkce pro výsledek v příkladu, aby šla testovat.
- `tests/invarianty.luau`, `tests/board.luau`: test U1 pro dosazený výsledek.
- `docs/invarianty.md`: odstranit otevřenou otázku U1.
- Server, `src/shared` ani jazykové balíčky se nemění.
