## MODIFIED Requirements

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
