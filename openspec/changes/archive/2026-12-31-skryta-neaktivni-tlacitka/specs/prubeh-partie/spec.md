## MODIFIED Requirements

### Requirement: Začít rozmisťování znovu
Při rozmísťování a před startem SHALL být tlačítko „Začít znovu“, které zvedne všechny položené lodě najednou. MUST být vidět jen tehdy, když leží aspoň jedna loď a hráč neklepl na Hotovo, jinak jeho místo zůstane prázdné. Směr na tlačítku Otočit a odpočet rozmístění se nemění. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Dvě lodě zpátky
- **WHEN** hráč má položenou trojku a dvojku a klepne na Začít znovu
- **THEN** moře je prázdné, tlačítko Otočit ukazuje trojku a tlačítka Začít znovu a Vzít loď zpátky nejsou vidět

#### Scenario: Bez lodí
- **WHEN** hráč začne rozmísťovat a ještě nepoložil žádnou loď
- **THEN** vidí Otočit, Náhodně, Hotovo a odpočet, tlačítka Začít znovu a Vzít loď zpátky nejsou vidět a ostatní tlačítka zůstala na svých místech

#### Scenario: Před startem
- **WHEN** hráč před startem položí dvě lodě a klepne na Začít znovu
- **THEN** moře je prázdné, na molu jsou zase tři lodě a vidí jen Otočit, Náhodně, Odejít a Hrát

#### Scenario: První loď
- **WHEN** hráč po usednutí položí trojku na [1,1]
- **THEN** objeví se tlačítka Začít znovu a Vzít loď zpátky a výška panelu se nezmění

#### Scenario: Hotovo schová
- **WHEN** hráč s třemi loděmi klepne na Hotovo a soupeř ještě rozmisťuje
- **THEN** tlačítka Začít znovu a Vzít loď zpátky nejsou vidět

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `clear`
- **THEN** server lodě nechá na místě

#### Scenario: Odpočet běží dál
- **WHEN** hráč klepne na Začít znovu, když zbývá 40 sekund
- **THEN** dál zbývá 40 sekund a odpočet neběží od začátku

### Requirement: Vzít loď zpátky
Při rozmísťování a před startem SHALL být tlačítko „Vzít loď zpátky“, které zvedne naposledy položenou loď. MUST být vidět jen tehdy, když leží aspoň jedna loď a hráč neklepl na Hotovo, jinak jeho místo zůstane prázdné. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Poslední loď
- **WHEN** hráč položí trojku na [1,1] a dvojku na [5,5] a klepne na Vzít loď zpátky
- **THEN** na moři zůstane jen trojka na [1,1] až [1,3], tlačítko Otočit ukazuje dvojku a Vzít loď zpátky je dál vidět

#### Scenario: Poslední loď zpátky
- **WHEN** na moři leží jen trojka a hráč klepne na Vzít loď zpátky
- **THEN** moře je prázdné a tlačítka Vzít loď zpátky a Začít znovu zmizí

#### Scenario: Po Náhodně
- **WHEN** hráč klepne na Náhodně a pak na Vzít loď zpátky
- **THEN** na moři zůstanou dvě lodě a tlačítko Hotovo je neaktivní

#### Scenario: Podvržený úkon po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `undo`
- **THEN** server lodě nechá na místě

#### Scenario: Během souboje
- **WHEN** během souboje klient pošle úkon `undo`
- **THEN** server lodě nechá na místě
