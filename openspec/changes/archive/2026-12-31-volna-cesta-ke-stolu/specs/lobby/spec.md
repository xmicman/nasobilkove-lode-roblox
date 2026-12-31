## ADDED Requirements

### Requirement: Volná cesta ke stolu
Od lávky ke každé ze 12 židlí SHALL vést volná cesta široká aspoň 4 study: po chodníku a pak napříč ke stolu s židlí. V cestě MUST NOT stát molo, cedulka, stan, jiný stůl ani jiný předmět zátoky.

#### Scenario: Příchod k Seat2
- **WHEN** hráč přijde po lávce na ostrůvek Lehký a jde k `Seat2` stolu `StulLehky1`
- **THEN** dojde k židli rovně po chodníku a pak napříč, aniž by obcházel molo nebo cedulku

#### Scenario: Všechna sedadla
- **WHEN** test projde cesty od lávky ke všem 12 sedadlům
- **THEN** žádný úsek široký 4 study nepřekrývá molo, cedulku, stan ani jiný stůl

## MODIFIED Requirements

### Requirement: Molo s loděmi
U každé židle SHALL stát molo se třemi loděmi délek 3, 2 a 2, za stolem na straně dál od chodníku, srovnané s polovinou desky, kde je moře té strany. Lodě na obou molech stolu MUST mířit proti sobě. Molo MUST stát na zemi, nepřekrývat sloupky paluby, stůl, židli ani stan a jít jím projít. Během rozmísťování MUST na molu ubývat položené lodě. Mezi rozmístěním a koncem partie MUST být prázdné, potom zase plné. Molo MUST NOT prozradit, kde lodě na moři leží.

#### Scenario: Před partií
- **WHEN** u stolu nikdo nehraje
- **THEN** obě mola mají tři lodě

#### Scenario: Položená loď
- **WHEN** hráč na `Seat1` při rozmísťování položí loď délky 3
- **THEN** na jeho molu zůstanou dvě lodě délky 2 a molo u `Seat2` se nezmění

#### Scenario: Náhodně
- **WHEN** hráč na `Seat1` klepne na Náhodně
- **THEN** jeho molo je prázdné

#### Scenario: Konec partie
- **WHEN** partie skončí
- **THEN** obě mola mají zase tři lodě

#### Scenario: Poloha mola
- **WHEN** hráč stojí u `Seat1` stolu `StulTezky2`
- **THEN** jeho molo stojí za stolem naproti polovině desky s mořem `Seat1` na písku, spodkem na zemi, a ze židle nezakrývá desku

#### Scenario: Lodě proti sobě
- **WHEN** hráč se dívá na mola za stolem `StulLehky1`
- **THEN** přídě lodí na molu `Seat1` míří k molu `Seat2` a naopak

#### Scenario: Průchod molem
- **WHEN** hráč jde přes molo
- **THEN** projde jím a nezasekne se
