# Design

## Context

- **`AlbumView`:**
  - karty jsou `TextLabel` v mřížce 7 sloupců × 6 řádků, pod nimi legenda se 4 štítky vzácností;
  - na telefonu 667 × 375 vychází karta asi 47 × 31 bodů;
  - okno má nejvýš 820 × 520 bodů.
- **Vzácnost a políčka:** `MathUtils.rarity(n)` vrací vzácnost podle `#MathUtils.cellsFor(n)` (1 → legendární, 4 → běžná) a `cellsFor` vrací klíče „řádek,sloupec“.
- **Souhrn na konci partie:** skládá `Texts.rewards`, nová karta je zatím „Nová karta: 49 (legendární)“.
- **Zadání:** vzácnost nezískané karty se neprozrazuje.

## Goals / Non-Goals

**Goals:**
- dítě z alba pochopí, jak kartu získat a proč je vzácná;
- detail ukazuje políčka a příklady;
- dotyková plocha karet aspoň 44 bodů.

**Non-Goals:**
- změna pravidel vzácnosti, získávání ani ukládání;
- animace otevírání karty.

## Decisions

1. **Texty (`Texts`):**
   - `albumIntro(have, total)` → „Tref loď číslem a získáš jeho kartu. Máš 3 ze 42.“;
   - `places(count)` → „1 místo“, „2 místa“, „3 místa“, „4 místa“;
   - `rarityReason(rarity)` → „běžná: 4 místa“;
   - `cardWhy(n, count, rarity)`:
     - pro 1 místo „49 je v tabulce jen na 1 místě. Proto je legendární.“;
     - jinak „24 je v tabulce na 4 místech. Proto je běžná.“;
   - `cardLocked(n)` → „Tref loď číslem 49 a získáš tuhle kartu.“;
   - v `rewards` nová karta: „Nová karta: 49, legendární (jen 1 místo)“ a „Nová karta: 24, běžná (4 místa)“.
2. **Počet míst z vzácnosti** (`RARITY_PLACES = { legendarni = 1, epicka = 2, neobvykla = 3, bezna = 4 }`) jen tam, kde číslo neznáme (legenda). Jinak se počet bere z `#MathUtils.cellsFor(n)`, aby se nemohl rozejít s pravidlem.
3. **Rozložení alba:**
   - velikost okna se počítá z plochy bez horní lišty Robloxu (`ScreenGui.AbsoluteSize`), dřív okno na telefonu přesahovalo;
   - na šířku: úvodní věta nad kartami, karty 9 sloupců × 5 řádků, vzácnosti 2 × 2 ve volném místě záhlaví mezi záložkami a Zavřít (když je tam aspoň 220 bodů, jinak nad objevy), objevům zůstane celá výška pravého sloupce;
   - sloupec karet je aspoň 9 × 44 bodů široký, pokud to okno dovolí;
   - na výšku: okno smí být až 800 bodů vysoké, úvodní věta, karty 7 × 6 (aspoň 6 × 44 bodů na výšku), vzácnosti 2 × 2 pod kartami a pod nimi objevy;
   - zkouška: iPhone na šířku 750 × 323 bodů plochy dává kartu 45 × 44, na výšku 401 × 720 kartu 52 × 45, odznak objevu 28.
4. **Karty jako tlačítka:**
   - `TextButton` s `AutoButtonColor = false`;
   - dotyková plocha zahrnuje i polovinu mezery díky průhlednému rámečku kolem.
5. **`src/client/CardDetail.luau`:**
   - okno nad albem (`DisplayOrder` alba + 1) s průhledným pozadím přes celou obrazovku, klepnutí na pozadí zavře;
   - křížek aspoň 44 × 44;
   - obsah získané karty:
     - nahoře velké číslo a štítek vzácnosti v barvě legendy;
     - vlevo tabulka 10 × 10 z rámečků, vyznačená políčka jsou ve barvě vzácnosti, ostatní tlumená, s čísly řádků a sloupců;
     - vpravo věta `cardWhy`, pod ní nadpis „Kde v tabulce je:“ (`Texts.CARD_EXAMPLES`) a příklady jako samostatné štítky „7 × 7“;
   - na výšku je tabulka nad textem;
   - nezískaná karta má jen šedé číslo a `cardLocked`;
   - otočení telefonu s otevřeným detailem ho poskládá znovu;
   - API: `new(displayOrder, colors)`, `show(n, owned)`, `close()`, `isOpen()`.
6. **Příklady** se seřadí podle prvního činitele z `cellsFor` (3 × 8, 4 × 6, 6 × 4, 8 × 3). Každý je zvlášť a nikdy „a × b = c“.
7. **Zavření:** zavřením alba nebo usednutím ke stolu se zavře i detail.

## Risks / Trade-offs

- **Rozložení 9 × 5 je na telefonu na šířku těsné.** Ověřeno v simulátoru (viz rozhodnutí 3).
- **Okno na výšku zakryje tlačítko Album nahoře.** Zavřít je v okně, takže to nevadí.
- **Detail s tabulkou 10 × 10 na telefonu na výšku** (331 bodů šířky) má políčka asi 25 bodů. Jsou jen k prohlížení, ne k dotyku.
