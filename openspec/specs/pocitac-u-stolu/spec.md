# pocitac-u-stolu Specification

## Purpose

Postava počítače sedí na sedadle, za které hraje počítač, aby bylo vidět, kdo u stolu hraje, a aby si na to místo nikdo nesedl.

## Requirements

### Requirement: Postava počítače u stolu
Na sedadle, za které během rozmísťování nebo souboje hraje počítač a na kterém nesedí žádný hráč, SHALL sedět postava počítače. Postava MUST se objevit do 1 sekundy od chvíle, kdy za stranu začne hrát počítač, a MUST zmizet do 1 sekundy od konce nebo zrušení partie. Dokud postava sedí, MUST NOT si na její sedadlo sednout žádný hráč. Postava se MUST NOT hýbat ani mluvit a MUST NOT bránit hráči na druhé straně ve výhledu na stůl.

#### Scenario: Hra s počítačem
- **WHEN** hráč sedí na `Seat1` a klepne na Hrát s počítačem
- **THEN** do 1 sekundy sedí na `Seat2` postava počítače a cedulka ukazuje „Hraje s počítačem“

#### Scenario: Odchod hráče v souboji dvou hráčů
- **WHEN** hráč na `Seat2` během souboje dvou hráčů odejde
- **THEN** do 1 sekundy sedí na `Seat2` postava počítače a hráč na `Seat1` hraje dál

#### Scenario: Obsazené sedadlo
- **WHEN** na `Seat2` sedí postava počítače a jiný hráč k `Seat2` dojde
- **THEN** neposadí se a stůl se pro něj nezmění

#### Scenario: Konec partie
- **WHEN** partie hráče na `Seat1` s počítačem skončí
- **THEN** do 1 sekundy postava zmizí a na `Seat2` si může sednout jiný hráč

#### Scenario: Zrušení při rozmísťování
- **WHEN** hráč na `Seat1` během rozmísťování s počítačem odejde
- **THEN** partie se zruší, postava zmizí a cedulka ukazuje „Volno“

#### Scenario: Za hráče hraje počítač, ale hráč sedí
- **WHEN** hráči na `Seat1` propadne třetí tah a on dál sedí
- **THEN** na `Seat1` žádná postava počítače není, sedí tam on

#### Scenario: Hráč, za kterého hrál počítač, odejde
- **WHEN** za hráče na `Seat1` po třetím propadnutí hraje počítač a hráč odejde
- **THEN** do 1 sekundy sedí na `Seat1` postava počítače

### Requirement: Jméno postavy počítače
Postava počítače SHALL mít nad hlavou jméno ze seznamu, za kterým MUST následovat „(AI)“, například „Kapitán Kosatka (AI)“. Jméno se MUST vybrat náhodně na začátku hry s počítačem nebo ve chvíli, kdy za hráče začne hrát počítač, a do konce partie se MUST NOT změnit. Seznam MUST mít aspoň 8 jmen, krátkých, česky a bez hodnocení. Jméno MUST NOT být jménem žádného hráče.

#### Scenario: Jméno po celou partii
- **WHEN** postava počítače dostane na začátku partie jméno „Admirálka Racková (AI)“ a počítač pak třikrát vystřelí
- **THEN** postava má pořád jméno „Admirálka Racková (AI)“

#### Scenario: Dva stoly
- **WHEN** u dvou stolů hraje každý hráč s počítačem
- **THEN** obě postavy mají jméno ze seznamu s „(AI)“ na konci
