# Design

## Context

- **Matematika** je v `src/shared/MathUtils.luau`: `cellsFor`, `rarity` podle počtu políček, `tableNumbers`, `parseNumber`, `missingReason`. Zásah počítá `GameLogic.fire`, nápovědu souseda `Hints.neighbour`, flotilu ověřuje `GameLogic.validFleet` a náhodnou staví `GameLogic.fillShips`.
- **Soukromí:** klient dostává jen `MatchView.build` nad `GameLogic.view`. Lodě soupeře (`foeShips`) jsou v něm jen po konci partie. Počítač čte jen vlastní výstřely (`GameLogic.botOptions`).
- **Texty** skládají balíčky `src/client/lang/cs.luau` a `en.luau` přes `Texts`. Příklady: `equation`, `sumResult`, `neighbour`, `cardExample`, `whyMissing`, `shot`, `cardWhy`.
- **Testy** spouští `tests/run.luau`, které načítá moduly testů a předává jim `expect(name, got, want)`.

**Server a klient:** změna nepřidává nic, co by běželo ve hře. Testy běží v Lune nad sdílenými moduly (`src/shared`) a balíčky textů. Klient ani server nedostanou nic nového.

## Goals / Non-Goals

**Goals:**
- Obecná pravidla místo příkladů, ověřená vyčerpávajícím průchodem tam, kde to jde (100 políček, 340 poloh lodí).
- Očekávané hodnoty spočítané v testu nezávisle: vlastní dvojitý cyklus přes řádky a sloupce, ne volání `MathUtils.cellsFor`.
- Chybová hlášení s číslem invariantu a konkrétním číslem nebo políčkem, ať je hned vidět, co se rozbilo.

**Non-Goals:**
- Oprava rozporů, které test najde (U1 a rozepsané číslo, viz proposal).
- Ověřování ve Studiu nebo testy rozhraní Robloxu.

## Decisions

1. **`docs/invarianty.md` jako zdroj pravdy.** Pro každý invariant tabulka: číslo, věta, proč, test (`invarianty: M2 …`), nebo „test nejde: … hlídá …“. Názvy testů začínají číslem invariantu, takže chyba v `tests/run` ukáže přímo „M2“.
2. **Nezávislý výpočet v testu.** Test si postaví vlastní tabulku `value[a][b] = a * b` a z ní seznam políček pro každé číslo. Teprve potom porovná:
   - `MathUtils.cellsFor` (M2) a `GameLogic.fire` na prázdném a obsazeném moři (M2, M3, M6);
   - `MathUtils.rarity` proti počtu políček z vlastní tabulky (M8, mapování 1 → legendární, 2 → epická, 3 → neobvyklá, 4 → běžná je v testu napsané);
   - `Hints.neighbour` proti vlastnímu rozdílu sousedů (M5).
3. **M4 s pevnými čísly ze zadání:** 42 čísel, 1 až 4 políčka, součet 100, lichý počet právě u 10 druhých mocnin. Čísla jsou i v `tests/scenare.json` (sekce `invarianty`).
4. **M6:** všech 180 poloh lodi délky 2 a 160 poloh délky 3. Pro každé číslo 1 až 100 test spočítá, kolik políček lodi zasáhne. Nikdy víc než 1.
5. **M7 a F2 na náhodných flotilách:** `GameLogic.fillShips` se semínky 1 až 200 (vlastní LCG v testu, jako `tests/sim/World`).
   - **M7:** 3 až 7 různých čísel.
   - **F2:** partie přes `GameLogic` a `MatchView.build` pro obě strany ve fázích rozmísťování, souboje (po několika výstřelech) a konce. Pohled se projde rekurzivně a hledá se v něm jakýkoli řetězec „r,c“, který je nezasaženým políčkem lodi soupeře. Před koncem nesmí najít žádný. Kontroluje se i `MatchView.idle` s loděmi před startem a `TableSign.Status` (jen délky lodí).
6. **U1 na textech:** test složí příklady ze všech funkcí, které je skládají (`equation` s výsledkem a × b i bez něj, `sumResult`, `neighbour`, `cardExample`, `whyMissing`, `shot`, `cardWhy`), pro všechna a, b od 1 do 10 a čísla 1 až 100, v obou jazycích. Pak projde i všechny řetězce v balíčcích. V každém textu:
   - nejvýš jedno „=“;
   - každý zápis „x × y = z“ má z = x · y;
   - každý zápis „x + … = z“ sedí;
   - zápis „x × y“ bez výsledku je v pořádku.
7. **U3 na textech:** seznam zakázaných slov v obou jazycích (špatně, chyba, hloupý, nešikovný, wrong, bad, stupid, mistake, fail) ve všech řetězcích a složených textech. Seznam je v `tests/scenare.json`. Je to síto, ne důkaz, a v `docs/invarianty.md` to tak bude napsané. Opravdovou kontrolou zůstává čtení textů při návrhu.
8. **Neověřitelné testem** (zapíše se do `docs/invarianty.md`):
   - **F1** (stejná pravidla pro oba, barvy a mince bez výhody): částečně testem. `GameLogic.new` dává oběma stranám stejnou tabulku a `SeaTheme` ani `Progress` nevstupují do `GameLogic`, což test zjistí čtením zdrojů. Zbytek hlídá kontrola návrhu.
   - **F3** (rozhoduje server): hlídá architektura a existující testy „Ochrana“ v simulaci. Test jen ověří, že `GameLogic` a `TableMatch` nečtou nic od klienta kromě `action` a `data`.
   - **U2:** simulace už ověřuje, že chybné číslo tah nespotřebuje. Hranice s limitem na tah se zapíše.
   - **U4:** ověří se čtením `MatchMessages` a `Main.client`: výstřel posílá vždy `number`. Test zkontroluje, že úkon `fire` v `TableMatch` přijímá jen číslo.
9. **Pravidla pro AI:**
   - `CLAUDE.md`: odkaz a věta ze zadání doslova, řádek v „Kde co je“;
   - `openspec/config.yaml`: do `rules.design` „Uveď, kterých invariantů z docs/invarianty.md se změna týká a proč je neporuší.“

## Risks / Trade-offs

- **Test U1 dnes neprojde** kvůli rozepsanému číslu („6 × 5 = 3“). Test se tím nesmí obejít. Do rozhodnutí uživatele bude rozepsaný stav v `docs/invarianty.md` jako otevřená otázka a test U1 bude ověřovat jen hotové příklady (bez výsledku a s výsledkem a × b). Tohle zúžení schválí uživatel spolu s návrhem.
- **Hledání „r,c“ v pohledu** může najít i vlastní lodě se stejnými souřadnicemi. Test proto hledá jen ve větvích pohledu, které nepatří hráči (všechno kromě `ships` a `shots` vlastní strany), a vlastní lodě porovná zvlášť.
- **Seznam zakázaných slov** nikdy nebude úplný. Je to síto proti zjevným chybám.

## Dotčené invarianty

Změna žádný invariant nemění, jen je zapisuje a testuje. Kód hry se nemění, takže žádný z nich neporuší.

## Rozhodnutí po implementaci

- **U1:** rozepsané číslo se do příkladu nedosazuje, je jen na tlačítku výstřelu. Řeší to změna `priklad-bez-rozepsaneho-cisla`, otevřená otázka z `docs/invarianty.md` zmizela a test U1 kontroluje i příklad u zamířeného políčka.
