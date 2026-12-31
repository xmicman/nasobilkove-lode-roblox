## ADDED Requirements

### Requirement: Přetažení lodě
Při rozmísťování SHALL jít položenou loď chytit myší nebo prstem a přetáhnout po vlastním moři, i po Náhodně. Loď se drží za chycené políčko a nechá si svůj směr, klávesa R nebo klepnutí na Otočit ji během tažení otočí. Puštění na povoleném místě loď přesune, jinde se nic nezmění. Klepnutí bez tažení loď zvedne. Server MUST přesun ověřit a odmítnout po Hotovo.

#### Scenario: Přesun po Náhodně
- **WHEN** po Náhodně leží trojka na [2,2] až [2,4] a hráč ji chytí za [2,3] a pustí na [6,6]
- **THEN** trojka leží na [6,5], [6,6] a [6,7] a ostatní lodě zůstaly na místě

#### Scenario: U kraje
- **WHEN** hráč chytí trojku ležící naležato na [2,2] až [2,4] za [2,2] a pustí ji na [9,10]
- **THEN** trojka leží na [9,8], [9,9] a [9,10]

#### Scenario: Otočení při tažení
- **WHEN** hráč táhne trojku chycenou za [2,3], stiskne R a pustí ji na [6,6]
- **THEN** trojka leží nastojato na [5,6], [6,6] a [7,6] a tlačítko Otočit ukazuje stejný směr jako před tažením

#### Scenario: Zakázané místo
- **WHEN** dvojka leží na [8,1] a [8,2] a hráč táhne trojku chycenou za [2,3] na [7,3]
- **THEN** náhled na [7,2] až [7,4] je červený a po puštění trojka zůstane na [2,2] až [2,4]

#### Scenario: Puštění mimo moře
- **WHEN** hráč táhne loď a pustí ji mimo vlastní moře
- **THEN** loď zůstane na původním místě

#### Scenario: Pořadí pro Vzít loď zpátky
- **WHEN** hráč položí trojku a pak dvojku, přetáhne trojku jinam a klepne na „Vzít loď zpátky“
- **THEN** zvedne se dvojka a trojka zůstane na novém místě

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient pošle přesun lodě
- **THEN** server ho odmítne a lodě se nezmění
