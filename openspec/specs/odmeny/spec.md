# odmeny Specification

## Purpose
Výpočet odměn: mince podle stolu, vzácnost karet, objevy a denní úkol. Ukládání a zobrazení sem nepatří.

## Requirements

### Requirement: Mince podle stolu
Systém SHALL dát 10 mincí za zásah a 50 za výhru, vynásobené stolem: lehký 1×, střední 2×, těžký 3×.

#### Scenario: Vítězný zásah na středním stole
- **WHEN** hráč na středním stole jedním zásahem vyhraje
- **THEN** dostane 120 mincí

### Requirement: Vzácnost čísla
Vzácnost SHALL vycházet z počtu výskytů v tabulce: 4 běžná, 3 neobvyklá, 2 epická, 1 legendární.

#### Scenario: Vzácnosti
- **WHEN** se určuje vzácnost čísel 24, 36, 48 a 49
- **THEN** je postupně běžná, neobvyklá, epická a legendární

### Requirement: Objevy
Systém SHALL z výstřelu poznat objevy zrcadlo, čtverec, trojice, proužek, soused a dvojitý zásah.

#### Scenario: Číslo se třemi výskyty
- **WHEN** hráč vystřelí 36
- **THEN** získá zrcadlo, čtverec a trojici

#### Scenario: Zásah vedle zásahu
- **WHEN** hráč dřív zasáhl [6,4] a číslem 30 zasáhne [6,5]
- **THEN** získá objev soused

### Requirement: Denní úkol
Systém SHALL každý den v UTC určit řadu v pořadí 2, 5, 3, 4, 6, 9, 7, 8 a za splněný den dát 100 mincí, za každý sedmý 400. Vynechaný den MUST NOT snížit počet splněných dnů.

#### Scenario: Řada podle data
- **WHEN** je 29. prosince 2026
- **THEN** úkolem je násobilka 2 a další den násobilka 5

#### Scenario: Sedmý splněný den
- **WHEN** hráč splní úkol v sedmém dni, i když některé dny mezi tím vynechal
- **THEN** dostane 400 mincí
