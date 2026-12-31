# zebricek Specification

## Purpose

Žebříček výher a získaných mincí ze všech serverů na tabuli v zátoce a v seznamu hráčů na serveru.

## Requirements

### Requirement: Tabule v zátoce
Server SHALL postavit na ostrůvku tabuli se dvěma sloupci: „Výhry“ a „Mince“, nadpisy v jazyce hráče. V každém je nejvýš 10 hráčů ze všech serverů hry, seřazených od nejvyššího čísla, s pořadím, zobrazovaným jménem z Robloxu a číslem. Hráč s 0 výhrami nebo 0 mincemi se v daném sloupci MUST NOT objevit. Tabule MUST NOT stát v záběru hráče u stolu a MUST NOT blikat ani se hýbat. Ručně postavenou tabuli `Zebricek` ve `Workspace` server MUST NOT stavět znovu, jen do ní píše.

#### Scenario: Plná tabule
- **WHEN** ve hře je 15 hráčů s výhrami 1 až 15
- **THEN** sloupec Výhry ukazuje pořadí 1 až 10 s výhrami 15 až 6

#### Scenario: Málo hráčů
- **WHEN** výhru má zatím jen jeden hráč a mince tři hráči
- **THEN** ve sloupci Výhry je jeden řádek a ve sloupci Mince tři

#### Scenario: Pohled od stolu
- **WHEN** hráč sedí na `Seat1` nebo na `Seat2` a míří na moře soupeře
- **THEN** tabuli nevidí a deska zůstává celá vidět

#### Scenario: Tabule v angličtině
- **WHEN** hráč s angličtinou přijde k tabuli
- **THEN** vidí anglický nadpis a nadpisy sloupců, jména a čísla jsou stejná jako u hráče s češtinou

### Requirement: Co se do žebříčku počítá
Sloupec Výhry SHALL počítat všechny výhry hráče, sloupec Mince všechny mince, které hráč kdy získal, včetně denního úkolu. Utracení za barvy MUST NOT hráče v žebříčku posunout. Hodnoty se MUST zapsat po načtení postupu a při každém ukládání. Tabule se SHALL obnovit nejpozději za 90 sekund. Když žebříček nejde načíst, tabule ukáže poslední známé pořadí, nebo „Žebříček se načítá.“, a hra běží dál.

#### Scenario: Nákup neposune
- **WHEN** hráč je ve sloupci Mince s 1200 mincemi a koupí Bonbony
- **THEN** ve sloupci Mince má dál 1200

#### Scenario: Nová výhra
- **WHEN** hráč s 9 výhrami vyhraje partii a postup se uloží
- **THEN** do 90 sekund má na tabuli 10 výher

#### Scenario: Výpadek
- **WHEN** načtení žebříčku selže
- **THEN** tabule ukáže poslední známé pořadí, nebo „Žebříček se načítá.“, a ve výstupu je jedno upozornění pro vývojáře

### Requirement: Seznam hráčů na serveru
Server SHALL v seznamu hráčů vpravo nahoře ukázat u každého hráče na serveru jeho výhry a mince získané celkem a změnit je hned po každé změně. Sloupce jsou společné pro všechny hráče, proto MUST mít názvy bez jazyka: „🏆“ pro výhry a „🪙“ pro mince. Do seznamu MUST NOT dávat nic jiného z postupu.

#### Scenario: Zásah
- **WHEN** hráč na středním stole zasáhne 2 políčka
- **THEN** v seznamu hráčů má hned o 40 mincí víc

#### Scenario: Nákup
- **WHEN** hráč se 700 mincemi koupí Korálový útes
- **THEN** v seznamu hráčů má dál 700 mincí

#### Scenario: Názvy sloupců
- **WHEN** na serveru hraje hráč s češtinou a hráč s angličtinou
- **THEN** oba vidí v seznamu hráčů sloupce „🏆“ a „🪙“

### Requirement: Soukromí v žebříčku
Žebříček SHALL ukazovat jen zobrazované jméno z Robloxu, výhry a mince získané celkem. Karty, objevy, barvy, denní úkol ani zůstatek jiných hráčů MUST NOT ukázat. Hráči ze Studia se zápornými čísly účtu MUST NOT do žebříčku zapsat.

#### Scenario: Test ve Studiu
- **WHEN** ve Studiu v režimu Server & Clients vyhraje hráč s číslem účtu -1
- **THEN** na tabuli se neobjeví a v seznamu hráčů na serveru výhru vidět je
