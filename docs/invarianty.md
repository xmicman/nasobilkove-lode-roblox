# Invarianty

Pravidla, která musí platit vždy, ať se ve hře změní cokoli. Matematika hry je důvod, proč hra učí násobilku.

- **Invariant se nemění kvůli jiné změně.** Když s ním požadavek koliduje, zastav se a zeptej se.
- **Test invariantu se neupravuje, aby prošel.**
- Testy jsou v `tests/invarianty.luau`, spouští je `lune run tests/run`. Název každé kontroly začíná číslem invariantu, např. `M2: 24`.
- Očekávané hodnoty počítá test sám z vlastní tabulky a × b, nevolá kód, který ověřuje.
- Design každé změny uvádí, kterých invariantů se týká a proč je neporuší (`openspec/config.yaml`).

## Matematika

Platí pro každé číslo a každé políčko.

| Č. | Invariant | Proč | Test |
|---|---|---|---|
| M1 | Políčko [a,b] má hodnotu a × b, a a b jsou 1 až 10. | Mřížka je tabulka násobilky. | `M1` všech 100 políček (`MathUtils.cellsFor`, `BoardModel.marks`) |
| M2 | Výstřel n odkryje právě všechna políčka s hodnotou n. | Dítě vidí, kde všude číslo v tabulce leží. | `M2` čísla 1 až 100 (`MathUtils.cellsFor`, `GameLogic.fire`, `BoardModel.marks`) |
| M3 | Zrcadlo: [a,b] je odkryté právě tehdy, když je odkryté [b,a]. | Záměna činitelů (a × b = b × a) je vidět na desce. | `M3` všech 100 políček |
| M4 | Různých čísel je 42, každé leží na 1 až 4 políčkách, dohromady 100 políček. Lichý počet mají právě druhé mocniny. | Počty jsou základ vzácnosti karet a superbomb. | `M4` (čísla i v `tests/scenare.json`, sekce `invarianty`) |
| M5 | Soused v řádku a se liší o a, soused ve sloupci b o b. Nápověda souseda říká vždy správné číslo. | Nápověda učí násobení jako opakované sčítání. | `M5` všech 100 políček a všech sousedů (`Hints.neighbour`, `Texts.neighbour`) |
| M6 | Jeden výstřel zasáhne každou loď nejvýš jednou, loď délky k tedy potřebuje aspoň k výstřelů. | Loď se nedá potopit jedním „šťastným“ číslem. | `M6` 180 poloh délky 2 a 160 poloh délky 3 |
| M7 | Platná flotila obsadí 3 až 7 různých čísel. | Na potopení všech lodí jsou potřeba různé příklady. | `M7` 200 náhodných flotil (semínka 1 až 200) |
| M8 | Vzácnost karty je dána jen počtem výskytů čísla v tabulce. | Vzácnost vysvětluje, proč je číslo zvláštní. | `M8` čísla 1 až 100 (`MathUtils.rarity`) |

## Férovost a soukromí

| Č. | Invariant | Proč | Test |
|---|---|---|---|
| F1 | Oba hráči mají stejnou tabulku, flotilu i pravidla. Barvy, mince a karty nikdy nedávají herní výhodu. | Vyhrává ten, kdo počítá, ne kdo nakoupil. | `F1` jen zčásti: obě strany mají v `GameLogic.new` stejný stav a pravidla (`GameLogic`, `TableMatch`, `MatchView`) nečtou barvy ani postup (kontrola zdrojů). Že barvy a karty nic nemění, hlídá kontrola návrhu. |
| F2 | Klient nikdy nedostane polohu nezasažené lodě soupeře, dokud partie neskončí. Platí i pro počítač, náhledy a ladicí výpisy. | Bez toho by se dalo podvádět. | `F2` 200 náhodných partií: pohledy obou stran při rozmísťování, souboji a konci, pohled před startem a stav cedulky. Počítač (`GameLogic.botOptions`) čte jen vlastní výstřely. Ladicí výpisy hlídá kontrola zdrojů (žádný `print` s loděmi). |
| F3 | O zásahu i výhře rozhoduje server. | Klient se dá upravit. | `F3` jen zčásti: `TableMatch` přijímá od klienta jen úkon a data, zásah počítá `GameLogic`. Zbytek hlídá architektura (`CLAUDE.md`) a simulace „Ochrana“ v `tests/simulace.luau`. |

## Učení

| Č. | Invariant | Proč | Test |
|---|---|---|---|
| U1 | Hra nikdy neukáže nepravdivý příklad ani zápis se dvěma rovnítky. | Dítě si zapamatuje, co vidí. | `U1` všechny příklady, které skládá `Texts`, všechny řetězce balíčků cs a en a příklad u každého zamířeného políčka (`BoardModel.equationResult`). Napsané číslo je jen na tlačítku výstřelu. |
| U2 | Chybný výsledek nestojí tah, mince ani nic jiného. | Zkoušet se nebojí, kdo za chybu neplatí. | `U2` jen zčásti: `GameLogic.check` odmítne chybné číslo bez změny tahu. Že chybný výsledek k zamířenému políčku nic nepošle, ověřuje `Main.client` (kontrola zdrojů) a simulace. Viz hranice níže. |
| U3 | Texty nikdy nehodnotí dítě. | Hodnocení „špatně“ bere chuť to zkoušet. | `U3` síto: zakázaná slova (`tests/scenare.json`) ve všech textech cs a en. Je to síto, ne důkaz. Opravdovou kontrolou je čtení textů při návrhu. |
| U4 | Rozhodnutí, kam střílet, vždy vede přes součin nebo číslo, nikdy přes souřadnice bez čísla. | Střílí se příkladem, ne polohou. | `U4` jen zčásti: úkon `fire` v `TableMatch` posílá jen číslo, souřadnice nepřijme. Že lehký stůl ukazuje číslo na tlačítku („Vystřelit 24“), hlídá `tests/messages.luau`. |

## Hranice

- **U2 a limit na tah (hranice).** Chybný výsledek nic nestojí. Ve hře dvou hráčů ale mezitím běží limit na tah: po 60 s upozornění, po dalších 60 s tah propadne (`TableRules`, `Config.TURN_WARN`, `Config.TURN_FORFEIT`). Kdo dlouho zkouší, může o tah přijít kvůli času, ne kvůli chybě.
