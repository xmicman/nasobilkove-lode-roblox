## ADDED Requirements

### Requirement: Lodě před startem
Hráč, který sedí u stolu bez rozehrané partie, SHALL hned pokládat, zvedat a přesouvat lodě na svém moři jako při rozmísťování, i Otočit, Náhodně, Vzít loď zpátky a Začít znovu. Odpočet MUST NOT běžet a Hotovo se neukáže. Lodě MUST držet a ověřovat server. Odchodem od stolu se lodě MUST smazat.

#### Scenario: První klepnutí
- **WHEN** hráč si sedne na `Seat1` lehkého stolu, nic nestiskne a klepne na [5,9] svého moře
- **THEN** leží tam loď délky 3 na [5,8] až [5,10], zpráva je „Klepni na své moře a polož loď.“ a žádný odpočet není vidět

#### Scenario: Všechny lodě před startem
- **WHEN** hráč před startem klepne na Náhodně
- **THEN** leží tři lodě, zpráva je „Lodě jsou připravené. Klepni na Hrát.“ a tlačítko Hotovo není

#### Scenario: Podvržená poloha
- **WHEN** klient před startem pošle `place` s řádkem 11 nebo s textem místo čísla
- **THEN** server loď nepoloží a lodě zůstanou beze změny

#### Scenario: Podvržené Hotovo
- **WHEN** klient před startem se třemi loděmi pošle úkon `ready`
- **THEN** partie nevznikne a lodě zůstanou

#### Scenario: Odchod před startem
- **WHEN** hráč před startem položí dvě lodě, odejde a znovu si sedne
- **THEN** jeho moře je prázdné

### Requirement: Start s položenými loděmi
Při založení partie SHALL zůstat lodě, které hráč položil před startem. Kdo má všechny lodě, MUST být hned hotový bez Hotovo. Když jsou hotoví oba, souboj MUST začít hned. Jinak rozmísťování pokračuje s položenými loděmi a odpočtem 90 sekund. Hrát MUST jít i bez položené lodi.

#### Scenario: Všechny lodě proti počítači
- **WHEN** hráč má před startem tři lodě a stiskne Hrát s počítačem
- **THEN** hned začne souboj se stejnými loděmi na stejných místech, bez rozmísťování

#### Scenario: Jedna loď
- **WHEN** hráč má před startem loď na [1,1] až [1,3] a stiskne Hrát s počítačem
- **THEN** začne rozmísťování s odpočtem 90 sekund, loď leží na [1,1] až [1,3] a tlačítko Otočit ukazuje dvojku

#### Scenario: Bez lodí
- **WHEN** hráč nepoložil žádnou loď a stiskne Hrát s počítačem
- **THEN** začne rozmísťování s prázdným mořem a odpočtem 90 sekund jako dřív

#### Scenario: Hrát znovu
- **WHEN** partie skončí a hráč stiskne Hrát znovu
- **THEN** rozmísťování začne s prázdným mořem

### Requirement: Moře soupeře před startem
Klepnutí na moře soupeře před startem SHALL ukázat zprávu „Sem budeš střílet, až začne hra.“ a nic jiného nezmění.

#### Scenario: Klepnutí na moře soupeře
- **WHEN** hráč před startem klepne na [3,4] moře soupeře
- **THEN** uvidí „Sem budeš střílet, až začne hra.“, nic se nezamíří a jeho lodě zůstanou

## MODIFIED Requirements

### Requirement: Konec rozmístění
Hráč SHALL rozmístění ukončit tlačítkem Hotovo, jakmile má všechny tři lodě. Kdo má všechny lodě už při startu partie, je hotový bez Hotovo. Tlačítko Náhodně MUST rozmístit všechny lodě podle pravidel. Po 90 sekundách MUST server chybějící lodě doplnit a začít souboj. Server MUST odmítnout rozmístění, které neodpovídá pravidlům.

#### Scenario: Vypršení času
- **WHEN** má hráč po 90 sekundách položenou jednu loď
- **THEN** server doplní dvě lodě, položená zůstane na místě a začne souboj

#### Scenario: Podvržené rozmístění
- **WHEN** klient pošle lodě, které se dotýkají rohem
- **THEN** server je odmítne a hráč dál rozmisťuje

#### Scenario: Hotový už při startu
- **WHEN** hráč na `Seat1` má před startem tři lodě a na `Seat2` si sedne druhý hráč bez lodí
- **THEN** hráč na `Seat1` vidí „Lodě jsou schované. Za chvilku začneme.“ a souboj začne, až klepne na Hotovo hráč na `Seat2`

### Requirement: Partie dvou hráčů
Když si ke stolu, kde sedí hráč a nehraje, sedne druhý hráč, SHALL partie dvou hráčů začít sama. Lodě položené před startem MUST zůstat. Oba MUST rozmisťovat současně a souboj MUST začít, až jsou hotoví oba, nebo po 90 sekundách s doplněnými loděmi. Kdo začíná, se losuje. Výstřel člověka MUST NOT mít prodlevu počítače.

#### Scenario: Druhý hráč si sedne
- **WHEN** hráč sedí na `Seat1` a nehraje a na `Seat2` si sedne druhý hráč
- **THEN** oběma začne rozmístění s odpočtem 90 sekund

#### Scenario: Jeden je hotový
- **WHEN** hráč na `Seat1` klepne na Hotovo a hráč na `Seat2` ještě rozmisťuje
- **THEN** hráč na `Seat1` vidí „Lodě jsou schované. Za chvilku začneme.“ a souboj začne, až klepne na Hotovo i druhý

#### Scenario: Hrát spolu s hotovými loděmi
- **WHEN** hráč na `Seat1` dohraje s počítačem, na `Seat2` si sedne druhý, položí tři lodě a oba klepnou na Hrát spolu
- **THEN** začne rozmísťování, hráč na `Seat2` je hned hotový a hráč na `Seat1` rozmisťuje s prázdným mořem

#### Scenario: Soupeř lodě nevidí
- **WHEN** hráč na `Seat1` položí před startem dvě lodě a na `Seat2` si sedne druhý hráč
- **THEN** stav, který dostane hráč na `Seat2`, neobsahuje polohu lodí hráče na `Seat1`

#### Scenario: Střídání
- **WHEN** hráč na `Seat1` vystřelí 24
- **THEN** oběma letí stejná střela a na tahu je hráč na `Seat2`

### Requirement: Začít rozmisťování znovu
Při rozmísťování a před startem SHALL být tlačítko „Začít znovu“, které zvedne všechny položené lodě najednou. MUST být aktivní jen když leží aspoň jedna loď a hráč neklepl na Hotovo. Směr na tlačítku Otočit a odpočet rozmístění se nemění. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Dvě lodě zpátky
- **WHEN** hráč má položenou trojku a dvojku a klepne na Začít znovu
- **THEN** moře je prázdné, tlačítko Otočit ukazuje trojku a tlačítko Začít znovu je neaktivní

#### Scenario: Bez lodí
- **WHEN** hráč začne rozmísťovat a ještě nepoložil žádnou loď
- **THEN** tlačítko Začít znovu je neaktivní

#### Scenario: Před startem
- **WHEN** hráč před startem položí dvě lodě a klepne na Začít znovu
- **THEN** moře je prázdné a na molu jsou zase tři lodě

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `clear`
- **THEN** server lodě nechá na místě

#### Scenario: Odpočet běží dál
- **WHEN** hráč klepne na Začít znovu, když zbývá 40 sekund
- **THEN** dál zbývá 40 sekund a odpočet neběží od začátku

### Requirement: Vzít loď zpátky
Při rozmísťování a před startem SHALL být tlačítko „Vzít loď zpátky“, které zvedne naposledy položenou loď. MUST být aktivní jen když leží aspoň jedna loď a hráč neklepl na Hotovo. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Poslední loď
- **WHEN** hráč položí trojku na [1,1] a dvojku na [5,5] a klepne na Vzít loď zpátky
- **THEN** na moři zůstane jen trojka na [1,1] až [1,3] a tlačítko Otočit ukazuje dvojku

#### Scenario: Po Náhodně
- **WHEN** hráč klepne na Náhodně a pak na Vzít loď zpátky
- **THEN** na moři zůstanou dvě lodě a tlačítko Hotovo je neaktivní

#### Scenario: Podvržený úkon po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `undo`
- **THEN** server lodě nechá na místě

#### Scenario: Během souboje
- **WHEN** během souboje klient pošle úkon `undo`
- **THEN** server lodě nechá na místě

### Requirement: Začátek hry s počítačem
Hráč, který sedí u stolu sám a nehraje, SHALL vidět tlačítko Hrát s počítačem. Jeho stisknutí MUST založit partii proti počítači s loděmi, které hráč položil před startem. Hráč, který u stolu nesedí, partii založit nesmí. Když u stolu sedí i druhý hráč, tlačítko Hrát s počítačem se MUST NOT ukázat.

#### Scenario: Hráč sedí sám
- **WHEN** hráč sedí na `Seat1`, `Seat2` je prázdné, hráč nepoložil žádnou loď a stiskne Hrát s počítačem
- **THEN** začne rozmístění s odpočtem 90 sekund a počítač má lodě rozmístěné hned

#### Scenario: Požadavek od hráče mimo stůl
- **WHEN** server dostane žádost o hru s počítačem od hráče, který u stolu nesedí
- **THEN** partie nevznikne

#### Scenario: U stolu sedí dva
- **WHEN** na `Seat1` i `Seat2` sedí hráč a klient na `Seat1` pošle žádost o hru s počítačem
- **THEN** server ji odmítne a partie proti počítači nevznikne
