## MODIFIED Requirements

### Requirement: Co hráč vidí
Simulovaný hráč SHALL z každého stavu od serveru spočítat text v infu, popisky viditelných tlačítek a to, jestli jsou aktivní. Musí k tomu použít stejný kód jako klient ve hře. Texty a popisky MUST jít v simulaci ověřit bez vykreslování.

#### Scenario: Hotovo jen u jednoho
- **WHEN** ve dvou klepne na Hotovo jen hráč na `Seat1`
- **THEN** jeho info je „Lodě jsou schované. Za chvilku začneme.“ a tlačítka Hotovo, Otočit a Náhodně jsou neaktivní

#### Scenario: Tlačítko po konci partie
- **WHEN** po partii ve dvou klepne na Hrát znovu jen hráč na `Seat1`
- **THEN** jeho tlačítko Hrát znovu je neaktivní a info obsahuje „Čekáme na soupeře.“

#### Scenario: Tlačítko Otočit v simulaci
- **WHEN** simulovaný hráč začne rozmísťovat a klepne na Otočit
- **THEN** tlačítka jsou Otočit, Náhodně a Hotovo a Otočit popisuje loď délky 3 nastojato
