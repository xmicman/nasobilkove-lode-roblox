## ADDED Requirements

### Requirement: Seznam invariantů
Projekt SHALL mít v `docs/invarianty.md` invarianty M1 až M8, F1 až F3 a U1 až U4. Každý MUST mít číslo, jednu větu, důvod a název testu, nebo větu, proč ho test ověřit nejde a čím se hlídá. Invariant se MUST NOT měnit kvůli jiné změně. Když s ním požadavek koliduje, AI se MUST zastavit a zeptat. Design každé změny MUST uvést, kterých invariantů se týká a proč je neporuší.

#### Scenario: Nová změna
- **WHEN** AI připravuje design změny, která mění výpočet zásahu
- **THEN** design jmenuje M2, M3 a M6 a u každého říká, proč zůstane platit

#### Scenario: Kolize s invariantem
- **WHEN** požadavek chce, aby výstřel 24 odkryl jen [4,6] a [6,4]
- **THEN** AI nic nemění, upozorní, že to porušuje M2 a M3, a zeptá se

### Requirement: Test invariantů
`lune run tests/run` SHALL spouštět `tests/invarianty.luau`. Test MUST počítat očekávané hodnoty sám, nezávisle na ověřovaném kódu. M1 až M5 a M8 MUST ověřit pro všech 100 políček a čísla 1 až 100, M6 pro všechny polohy lodí délky 2 a 3 v obou směrech, M7 a F2 na náhodných platných flotilách s pevnými semínky, U1 a U3 na textech `Texts` v češtině i angličtině. Test invariantu se MUST NOT upravovat, aby prošel.

#### Scenario: Počet čísel
- **WHEN** test projde všech 100 políček
- **THEN** najde 42 různých čísel, každé na 1 až 4 políčkách, a lichý počet políček mají právě 1, 4, 9, 16, 25, 36, 49, 64, 81 a 100

#### Scenario: Výstřel 24
- **WHEN** test vystřelí 24 na prázdné moře
- **THEN** odkryje právě [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Loď délky 3
- **WHEN** test projde všech 160 poloh lodi délky 3 naležato i nastojato
- **THEN** žádné číslo nezasáhne žádnou z nich víc než jedním políčkem

#### Scenario: Soukromí flotil
- **WHEN** test vytvoří 200 partií s náhodnými flotilami ze semínek 1 až 200 a projde pohledy obou stran při rozmísťování a souboji
- **THEN** žádný pohled neobsahuje nezasažené políčko lodi soupeře

#### Scenario: Nepravdivý příklad
- **WHEN** test složí všechny příklady `Texts.equation` pro a, b od 1 do 10 s výsledkem a × b nebo bez výsledku
- **THEN** každý text má nejvýš jedno „=“ a výsledek, když je uvedený, se rovná a × b

#### Scenario: Porušení
- **WHEN** někdo změní `MathUtils.cellsFor` tak, že pro 24 vrátí jen tři políčka
- **THEN** `lune run tests/run` skončí chybou s názvem invariantu „M2“ a čísly 24 a [8,3]
