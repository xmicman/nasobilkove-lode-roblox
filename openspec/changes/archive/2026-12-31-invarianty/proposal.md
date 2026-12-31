# Proposal

## Why

Matematika hry je důvod, proč hra učí násobilku, a žádná změna ji nesmí porušit. Dnes testy hlídají jednotlivé příklady (24 na čtyřech políčkách, loď na [2,4]), ne obecná pravidla. Změna v `MathUtils` nebo v textech by tak mohla tabulku tiše pokazit a testy by to nepoznaly.

## What Changes

- **Nový `docs/invarianty.md`** se 15 invarianty ve třech skupinách: matematika (M1 až M8), férovost a soukromí (F1 až F3) a učení (U1 až U4). Každý má číslo, jednu větu, důvod a název testu. U těch, které test ověřit nedokáže, je napsané proč a čím se hlídají jinak.
- **Nový `tests/invarianty.luau`**, spouští ho `tests/run`. Hodnoty počítá nezávisle na kódu, který ověřuje:
  - M1 až M5 a M8 vyčerpávajícím průchodem čísel 1 až 100 a všech 100 políček;
  - M6 pro všechny polohy lodí délky 2 a 3 v obou směrech;
  - M7 a F2 na náhodných platných flotilách s pevnými semínky;
  - U1 a U3 na všech textech, které umí skládat `Texts`, v češtině i angličtině.
- **Pravidla pro AI:**
  - `CLAUDE.md` dostane odkaz na `docs/invarianty.md`, větu o tom, že se invariant kvůli jiné změně nemění, a řádek v „Kde co je“.
  - `openspec/config.yaml` dostane v `rules.design` pravidlo, že design uvede dotčené invarianty a proč je neporuší.
- **Chování hry se nemění.** Co dnešní kód porušuje, se neopraví, jen zapíše (viz níže).

**Co hráč uvidí:** nic. Změna chrání to, co už hraje.

**Co do změny nepatří:** oprava nalezených porušení, nové herní chování a testy výkonu.

### Nalezené rozpory s dnešním kódem

- **U1 a rozepsaný výsledek.** Na středním a těžkém stole se při psaní ukazuje příklad s rozepsaným číslem, třeba „6 × 5 = 3“ (`Texts.equation` v `BoardFlat`). Na obrazovce tak chvíli stojí nepravdivý příklad. Do rozhodnutí bude test U1 ověřovat jen hotové příklady (bez výsledku a s výsledkem a × b) a rozepsaný stav bude v `docs/invarianty.md` jako otevřená otázka. Možnosti: rozepsané číslo ukázat jinak (třeba „6 × 5 = 3_“ nebo v rámečku), nebo invariant zpřesnit na „hra nikdy neukáže nepravdivý příklad jako hotový“. Rozhodnutí je na tobě.
- **U2 a limit na tah.** Chybný výsledek nic nestojí, ve hře dvou hráčů ale mezitím běží limit na tah (po 60 s upozornění, po dalších 60 s tah propadne). Dítě, které několikrát zkusí špatný výsledek, tak může přijít o tah kvůli času. Dnes to tak je úmyslně (`TableRules`). Zapíše se k U2 jako hranice invariantu.
- Ostatní invarianty dnešní kód podle průzkumu splňuje. Potvrdí to až testy.

## Capabilities

### New Capabilities

Žádné.

### Modified Capabilities

- `automaticke-testy`: invarianty a jejich testy jako součást každého běhu `lune run tests/run`.

## Impact

- **Nové soubory:** `docs/invarianty.md`, `tests/invarianty.luau`.
- **Upravené:** `tests/run.luau`, `tests/scenare.json` (sekce `invarianty` s očekávanými počty), `CLAUDE.md`, `openspec/config.yaml`.
- Kód ve `src/` se nemění.
