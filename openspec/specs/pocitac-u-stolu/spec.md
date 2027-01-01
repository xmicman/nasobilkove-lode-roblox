# pocitac-u-stolu Specification

## Purpose

Postava počítače sedí na sedadle, za které hraje počítač, aby bylo vidět, kdo u stolu hraje, a aby si na to místo nikdo nesedl.

## Requirements

### Requirement: Postava počítače u stolu
Na sedadle, za které při rozmísťování nebo v souboji hraje počítač a nesedí tam hráč, SHALL sedět postava počítače. Objeví se do 1 s. Po konci partie MUST sedět ještě 3 s (`CAPTAIN_STAY`), než doběhne efekt posledního výstřelu, pak do 1 s zmizí. Po zrušení partie zmizí do 1 s. Na její sedadlo si MUST NOT nikdo sednout. Postava se MUST NOT hýbat, mluvit ani bránit ve výhledu.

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
- **WHEN** hráč na `Seat1` potopí poslední loď počítače
- **THEN** 2,2 s po výstřelu postava na `Seat2` ještě sedí a nikdo si tam nesedne, nejpozději 4 s po výstřelu zmizí a na `Seat2` si může sednout jiný hráč

#### Scenario: Prohra hráče
- **WHEN** počítač potopí poslední loď hráče na `Seat1`
- **THEN** 2,2 s po výstřelu postava na `Seat2` ještě sedí a nejpozději 4 s po výstřelu zmizí

#### Scenario: Nová hra hned po konci
- **WHEN** hráč na `Seat1` 1 s po konci partie klepne na Hrát s počítačem
- **THEN** na `Seat2` sedí postava nové hry a po 3 s od konce staré partie nezmizí

#### Scenario: Zrušení při rozmísťování
- **WHEN** hráč na `Seat1` během rozmísťování s počítačem odejde
- **THEN** partie se zruší, do 1 sekundy postava zmizí a cedulka ukazuje „Volno“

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
