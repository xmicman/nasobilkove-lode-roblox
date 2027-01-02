# barvy-more Specification

## Purpose

Barvy moře za mince: nabídka v albu, nákup a volba barvy a to, kde se barva na stole projeví.

## Requirements

### Requirement: Nabídka barev
Hra SHALL nabízet čtyři barvy moře:
- Modré moře zdarma, každý hráč ho má od začátku;
- Bonbony za 200 mincí;
- Korálový útes za 600 mincí;
- Perleť za 1500 mincí.

Barvy MUST měnit jen vzhled, nikdy pravidla, odměny ani to, co hráč o soupeři ví.

#### Scenario: Nový hráč
- **WHEN** se poprvé připojí hráč s 0 mincemi
- **THEN** má Modré moře koupené a zvolené a ostatní tři barvy nekoupené

#### Scenario: Ceny
- **WHEN** hráč otevře nabídku barev
- **THEN** vidí ceny 200, 600 a 1500 mincí a u Modrého moře „Zdarma“

### Requirement: Nákup barvy
Server SHALL barvu prodat jen hráči, který ji ještě nemá a má k utrácení aspoň její cenu. Po nákupu MUST zůstatek klesnout přesně o cenu, barva zůstane hráči natrvalo a hned se zvolí. Mince získané celkem se nákupem MUST NOT změnit. Dokud se postup hráče nenačetl, server nákup MUST odmítnout. Každý jiný požadavek zahodí beze změny.

#### Scenario: Nákup
- **WHEN** hráč s 250 mincemi koupí Bonbony
- **THEN** má k utrácení 50 mincí, získaných celkem dál 250, Bonbony koupené a zvolené

#### Scenario: Málo mincí
- **WHEN** hráč se 150 mincemi pošle požadavek na koupi Bonbonů
- **THEN** server ho zahodí, hráč má dál 150 mincí a Bonbony nekoupené

#### Scenario: Podruhé
- **WHEN** hráč s Bonbony a 500 mincemi pošle požadavek na koupi Bonbonů
- **THEN** server ho zahodí a hráč má dál 500 mincí

#### Scenario: Neznámá barva
- **WHEN** klient pošle požadavek na koupi barvy „zlato“ nebo čísla 5
- **THEN** server ho zahodí a nic se nezmění

### Requirement: Potvrzení nákupu
Klepnutí na Koupit SHALL nejdřív zobrazit jednu otázku s názvem barvy a cenou a tlačítky Koupit a Zpět. Mince MUST ubýt až po potvrzení. Když mince nestačí, tlačítko Koupit je neaktivní a pod ním je, kolik mincí chybí. Žádný text MUST NOT hodnotit hráče.

#### Scenario: Potvrzení
- **WHEN** hráč s 700 mincemi klepne u Korálového útesu na Koupit
- **THEN** vidí „Koupit Korálový útes za 600 mincí?“ a mince se nezmění, dokud neklepne na Koupit

#### Scenario: Zpět
- **WHEN** hráč v otázce klepne na Zpět
- **THEN** otázka zmizí a hráč má dál 700 mincí

#### Scenario: Chybí mince
- **WHEN** hráč se 1450 mincemi otevře nabídku
- **THEN** u Perleti je Koupit neaktivní a pod ním „Ještě 50 mincí.“

### Requirement: Volba barvy
Hráč SHALL moct kdykoli zvolit kteroukoli koupenou barvu tlačítkem Použít. U zvolené barvy je místo tlačítka „Používáš“. Server MUST odmítnout volbu barvy, kterou hráč nemá. Zvolená barva MUST přežít odpojení i nový server. Volba se uloží průběžně jako nastavení (nejpozději do 60 sekund a vždy při odchodu ze hry). Volba barvy, která už je zvolená, MUST NOT nic uložit ani změnit.

#### Scenario: Opakovaná volba
- **WHEN** hráč má zvolené Bonbony a klient během 10 sekund pošle volbu Bonbonů 50krát
- **THEN** zvolené zůstanou Bonbony a do úložiště se kvůli tomu nezapíše nic

#### Scenario: Zpět k modré
- **WHEN** hráč s koupenými Bonbony zvolí Modré moře
- **THEN** u Modrého moře vidí „Používáš“ a u Bonbonů tlačítko Použít

#### Scenario: Nekoupená barva
- **WHEN** klient pošle volbu Perleti, kterou hráč nemá
- **THEN** server ji zahodí a zvolená barva se nezmění

#### Scenario: Po odpojení
- **WHEN** hráč zvolí Korálový útes, odpojí se a znovu připojí
- **THEN** má zvolený Korálový útes

### Requirement: Kde se barva ukáže
Zvolená barva SHALL změnit vodu, linky a okraj obou desek na obrazovce hráče, který ji zvolil, na lehkém a středním stole, a to na 3D stole i na ploché mřížce. Těžký stůl MUST zůstat radarem. Soupeř MUST vidět svou vlastní barvu. Na každé barvě MUST mít zásah, voda a potopená loď proti vodě aspoň takový kontrast jako na Modrém moři. Čísla, otazník cíle, mezisoučty a křížek MUST mít proti své výplni nebo obrysu kontrast aspoň 4,5 : 1.

#### Scenario: Dva hráči, dvě barvy
- **WHEN** hráč s Bonbony a hráč s Modrým mořem hrají spolu na středním stole
- **THEN** první vidí obě desky v Bonbonech, druhý obě modré

#### Scenario: Těžký stůl
- **WHEN** hráč s Perletí sedne k těžkému stolu
- **THEN** vidí radar jako všichni ostatní

#### Scenario: Změna během partie
- **WHEN** hráč sedí u stolu
- **THEN** barvu změnit nemůže, protože album je u stolu skryté; nová barva platí od příštího usednutí
