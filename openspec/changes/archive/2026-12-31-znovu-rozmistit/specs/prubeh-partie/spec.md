## ADDED Requirements

### Requirement: Začít rozmisťování znovu
Při rozmísťování SHALL být tlačítko „Začít znovu“, které zvedne všechny položené lodě najednou. MUST být aktivní jen když leží aspoň jedna loď a hráč neklepl na Hotovo. Směr na tlačítku Otočit a odpočet rozmístění se nemění. Server MUST úkon odmítnout mimo rozmísťování a po Hotovo.

#### Scenario: Dvě lodě zpátky
- **WHEN** hráč má položenou trojku a dvojku a klepne na Začít znovu
- **THEN** moře je prázdné, tlačítko Otočit ukazuje trojku a tlačítko Začít znovu je neaktivní

#### Scenario: Bez lodí
- **WHEN** hráč začne rozmísťovat a ještě nepoložil žádnou loď
- **THEN** tlačítko Začít znovu je neaktivní

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `clear`
- **THEN** server lodě nechá na místě

#### Scenario: Odpočet běží dál
- **WHEN** hráč klepne na Začít znovu, když zbývá 40 sekund
- **THEN** dál zbývá 40 sekund a odpočet neběží od začátku

### Requirement: Vzít loď zpátky
Při rozmísťování SHALL být tlačítko „Vzít loď zpátky“, které zvedne naposledy položenou loď. MUST být aktivní jen když leží aspoň jedna loď a hráč neklepl na Hotovo. Server MUST úkon odmítnout mimo rozmísťování a po Hotovo.

#### Scenario: Poslední loď
- **WHEN** hráč položí trojku na [1,1] a dvojku na [5,5] a klepne na Vzít loď zpátky
- **THEN** na moři zůstane jen trojka na [1,1] až [1,3] a tlačítko Otočit ukazuje dvojku

#### Scenario: Po Náhodně
- **WHEN** hráč klepne na Náhodně a pak na Vzít loď zpátky
- **THEN** na moři zůstanou dvě lodě a tlačítko Hotovo je neaktivní

#### Scenario: Podvržený úkon po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `undo`
- **THEN** server lodě nechá na místě
