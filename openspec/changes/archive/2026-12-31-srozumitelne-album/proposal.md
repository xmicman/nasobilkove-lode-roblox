# Proposal

## Why

Při zkoušce 31. 12. 2026 dítě nechápalo, k čemu album je a proč je některá karta legendární. Album ukazuje jen názvy vzácností bez vysvětlení. Vysvětlení „na kolika místech tabulky číslo je“ zároveň učí násobilku: kolika způsoby jde číslo složit.

## What Changes

- **Úvodní věta nahoře v albu:** jak kartu získat a kolik jich hráč má, například „Tref loď číslem a získáš jeho kartu. Máš 3 ze 42.“
- **Důvod u vzácností:** „běžná: 4 místa“, „neobvyklá: 3 místa“, „epická: 2 místa“, „legendární: 1 místo“.
- **Karty jdou otevřít:**
  - **získaná karta:** detail s číslem, vzácností, malou tabulkou 10 × 10 s vyznačenými políčky a větou „49 je v tabulce jen na 1 místě. Proto je legendární.“; pod ní příklady, každý zvlášť („7 × 7“), nikdy dvě „=“;
  - **nezískaná karta:** jen „Tref loď číslem 49 a získáš tuhle kartu.“, bez vzácnosti a políček, jak určuje zadání.
- **Zavření detailu:** křížkem i klepnutím mimo detail.
- **Nová karta na konci partie** má důvod: „Nová karta: 49, legendární (jen 1 místo)“.
- **Na telefonu:** karty mají větší dotykovou plochu a celé album je dál vidět bez posouvání.
- **Beze změny:** pravidla vzácnosti, získávání karet, ukládání ani server.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `postup-hrace`:
  - nové požadavky „Vysvětlení v albu“ (úvodní věta, důvody vzácností, karty jako tlačítka) a „Detail karty“;
  - „Souhrn na konci partie“: nová karta s důvodem.

## Impact

- **Klient:**
  - `src/client/AlbumView.luau` (úvodní věta, legenda, karty jako tlačítka, rozložení 9 × 5 na šířku);
  - nový `src/client/CardDetail.luau` (okno detailu);
  - `src/client/Texts.luau` (`albumIntro`, `rarityReason`, `cardWhy`, `cardLocked`, souhrn v `rewards`).
- **Sdílené moduly jen pro čtení:** `MathUtils.rarity`, `MathUtils.cellsFor`.
- **Testy:** `tests/texts.luau`, `tests/messages.luau`, sekce `album` v `tests/scenare.json`.
- **Souvislost:** změna `volba-jazyka` nové texty přenese do anglického balíčku. Která změna přijde dřív, rozhodne pořadí v `docs/plan.md`.
