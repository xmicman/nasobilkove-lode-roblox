## MODIFIED Requirements

### Requirement: Začátek hry s počítačem
Hráč, který sedí u stolu sám a nehraje, SHALL vidět tlačítko Hrát s počítačem. Jeho stisknutí MUST založit partii proti počítači a začít rozmístění. Hráč, který u stolu nesedí, partii založit nesmí. Když u stolu sedí i druhý hráč, tlačítko Hrát s počítačem se MUST NOT ukázat.

#### Scenario: Hráč sedí sám
- **WHEN** hráč sedí na `Seat1`, `Seat2` je prázdné a hráč stiskne Hrát s počítačem
- **THEN** začne rozmístění s odpočtem 90 sekund a počítač má lodě rozmístěné hned

#### Scenario: Požadavek od hráče mimo stůl
- **WHEN** server dostane žádost o hru s počítačem od hráče, který u stolu nesedí
- **THEN** partie nevznikne

#### Scenario: U stolu sedí dva
- **WHEN** na `Seat1` i `Seat2` sedí hráč a klient na `Seat1` pošle žádost o hru s počítačem
- **THEN** server ji odmítne a partie proti počítači nevznikne

### Requirement: Zrušení partie
Když hráč potvrdí odchod od stolu, jeho postava se obnoví nebo se odpojí, server SHALL podle fáze a soupeře partii zrušit, nebo za něj nechat dohrát počítač. Partie proti počítači a partie dvou hráčů ve fázi rozmísťování se MUST zrušit bez vítěze. Zrušená partie MUST NOT pokračovat ani dát nikomu výhru.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč během souboje s počítačem klepne na Odejít a odchod potvrdí
- **THEN** partie skončí bez vítěze a po novém usednutí hráč znovu vidí Hrát s počítačem

#### Scenario: Obnovení postavy uprostřed rozmísťování
- **WHEN** se hráči během rozmísťování s počítačem obnoví postava
- **THEN** partie skončí bez vítěze a stůl je volný

#### Scenario: Soupeř odejde při rozmísťování
- **WHEN** dva hráči rozmisťují lodě a hráč na `Seat2` odejde
- **THEN** partie skončí bez vítěze, hráč na `Seat1` sedí dál a vidí Hrát s počítačem

### Requirement: Konec partie a odveta
Po konci partie hráč SHALL vidět, kdo vyhrál, zbylé lodě soupeře a počet výstřelů obou hráčů. Odejít hráče zvedne od stolu. V partii s počítačem MUST Hrát znovu začít nové rozmístění u stejného stolu hned. Když u stolu sedí dva hráči, nová partie MUST začít, až klepnou na Hrát znovu oba. Kdo klepne první, čeká na soupeře. Když soupeř mezitím odejde, nabídne se Hrát s počítačem.

#### Scenario: Výhra hráče
- **WHEN** hráč zasáhne sedmé políčko lodí soupeře
- **THEN** uvidí velký nápis „Vyhrál jsi!“, počet výstřelů obou a tlačítka Hrát znovu a Odejít

#### Scenario: Prohra
- **WHEN** počítač zasáhne sedmé políčko hráčových lodí
- **THEN** hráč uvidí velký nápis „Tentokrát vyhrál počítač.“, nezasažené lodě počítače a tlačítka Hrát znovu a Odejít

#### Scenario: Odveta dvou hráčů
- **WHEN** po partii dvou hráčů klepne na Hrát znovu jen hráč na `Seat1`
- **THEN** vidí „Čekáme na soupeře.“ a rozmístění začne pro oba, až klepne i hráč na `Seat2`

#### Scenario: Soupeř po konci odejde
- **WHEN** hráč na `Seat1` čeká na odvetu a hráč na `Seat2` odejde
- **THEN** hráč na `Seat1` uvidí tlačítko Hrát s počítačem

### Requirement: Klient vidí jen svůj pohled
Server SHALL posílat každému klientovi jen pohled jeho hráče. Polohu nezasažených lodí soupeře, ať je to počítač, nebo druhý hráč, MUST klient dostat až po konci partie.

#### Scenario: Během souboje
- **WHEN** klient během souboje dostane stav partie
- **THEN** stav neobsahuje polohu nezasažených lodí počítače

#### Scenario: Během souboje dvou hráčů
- **WHEN** hráč na `Seat1` během souboje s hráčem na `Seat2` dostane stav partie
- **THEN** stav neobsahuje polohu nezasažených lodí hráče na `Seat2` a jeho rozmístění během rozmísťování

## ADDED Requirements

### Requirement: Partie dvou hráčů
Když si ke stolu, kde sedí hráč a nehraje, sedne druhý hráč, SHALL partie dvou hráčů začít sama. Oba MUST rozmisťovat současně a souboj MUST začít, až jsou hotoví oba, nebo po 90 sekundách s doplněnými loděmi. Kdo začíná, se losuje. Výstřel člověka MUST NOT mít prodlevu počítače.

#### Scenario: Druhý hráč si sedne
- **WHEN** hráč sedí na `Seat1` a nehraje a na `Seat2` si sedne druhý hráč
- **THEN** oběma začne rozmístění s odpočtem 90 sekund

#### Scenario: Jeden je hotový
- **WHEN** hráč na `Seat1` klepne na Hotovo a hráč na `Seat2` ještě rozmisťuje
- **THEN** hráč na `Seat1` vidí „Lodě jsou schované. Za chvilku začneme.“ a souboj začne, až klepne na Hotovo i druhý

#### Scenario: Střídání
- **WHEN** hráč na `Seat1` vystřelí 24
- **THEN** oběma letí stejná střela a na tahu je hráč na `Seat2`

### Requirement: Přisednutí k rozehrané partii
Hráč, který si sedne ke stolu, kde druhý hraje s počítačem, SHALL čekat a vidět „Tady se zrovna hraje. Počkej na konec partie.“ Partie s počítačem se MUST NOT přerušit. Po jejím konci SHALL oba vidět tlačítko Hrát spolu. Partie dvou hráčů začne, až klepnou oba.

#### Scenario: Přisednutí během souboje s počítačem
- **WHEN** hráč na `Seat1` hraje s počítačem a na `Seat2` si sedne druhý hráč
- **THEN** druhý hráč vidí „Tady se zrovna hraje. Počkej na konec partie.“ a partie s počítačem běží dál

#### Scenario: Po konci partie s počítačem
- **WHEN** partie s počítačem skončí a na `Seat2` pořád sedí druhý hráč
- **THEN** oba vidí tlačítko Hrát spolu a po klepnutí obou začne rozmístění pro oba

### Requirement: Odchod soupeře během souboje
Když během souboje dvou hráčů jeden odejde, SHALL za něj dohrát počítač se stejnými pravidly a prodlevou jako počítačový soupeř. Zbylý hráč MUST vidět „Soupeř odešel. Dohraje za něj počítač.“ a do konce souboje „Za soupeře teď hraje počítač.“ Partie MUST pokračovat ze stejného stavu a výhra se počítá stejně.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč na `Seat2` během souboje odejde a hráč na `Seat1` je na tahu
- **THEN** hráč na `Seat1` vidí „Soupeř odešel. Dohraje za něj počítač.“, vystřelí a počítač za `Seat2` odpoví nejdřív za 4 sekundy

#### Scenario: Po dalším výstřelu
- **WHEN** za odešlého hráče na `Seat2` vystřelil počítač číslo 12 a netrefil
- **THEN** hráč na `Seat1` vidí „Počítač vystřelil 12 = 2 × 6 = 3 × 4. Jen voda. Jsi na tahu!“ a pod tím „Za soupeře teď hraje počítač.“

### Requirement: Limit na tah
V partii dvou hráčů SHALL hráč na tahu po 60 sekundách bez výstřelu dostat laskavé upozornění. Po dalších 60 sekundách MUST tah propadnout a přejít na soupeře. Po třetím propadnutí v partii SHALL za hráče dohrát počítač. Odpočet se MUST NOT ukazovat. V partii s počítačem limit neplatí.

#### Scenario: Upozornění
- **WHEN** je hráč na `Seat1` na tahu 60 sekund a nevystřelí
- **THEN** uvidí „Jsi na tahu. Vyber políčko a vystřel.“ a tah má dál

#### Scenario: Propadnutí tahu
- **WHEN** hráč na `Seat1` nevystřelí ani 120 sekund od začátku tahu
- **THEN** tah přejde na `Seat2` bez výstřelu, hráč na `Seat1` vidí „Tah přešel na soupeře.“ a hráč na `Seat2` „Soupeř nevystřelil. Jsi na tahu!“

#### Scenario: Třetí propadnutí
- **WHEN** hráči na `Seat1` propadne v jedné partii třetí tah
- **THEN** za něj dál hraje počítač a hráč vidí „Za tebe teď dohraje počítač.“

#### Scenario: Partie s počítačem
- **WHEN** hráč hraje s počítačem a 3 minuty nevystřelí
- **THEN** tah mu zůstane a žádné upozornění nedostane

### Requirement: Soupeř ve zprávách
V partii dvou hráčů SHALL zprávy a texty mluvit o soupeři, v partii s počítačem o počítači. Když za soupeře dohrává počítač, zprávy MUST mluvit o počítači.

#### Scenario: Začátek
- **WHEN** v partii dvou hráčů los určí, že začíná hráč na `Seat2`
- **THEN** hráč na `Seat1` vidí „Začíná soupeř.“

#### Scenario: Výstřel soupeře
- **WHEN** hráč na `Seat2` vystřelí 12 a netrefí
- **THEN** hráč na `Seat1` vidí „Soupeř vystřelil 12 = 2 × 6 = 3 × 4. Jen voda. Jsi na tahu!“

#### Scenario: Prohra se soupeřem
- **WHEN** hráč na `Seat2` potopí poslední loď hráče na `Seat1`
- **THEN** hráč na `Seat1` vidí velký nápis „Tentokrát vyhrál soupeř.“ a „Výstřelů: ty 9, soupeř 10.“
