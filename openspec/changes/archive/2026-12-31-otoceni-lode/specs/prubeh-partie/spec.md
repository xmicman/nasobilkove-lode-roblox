## ADDED Requirements

### Requirement: Tlačítko Otočit
Při rozmísťování SHALL tlačítko směru ukazovat kruhovou šipku a obrázek lodě, kterou položí příští klepnutí, ve správné délce a v tom směru, v jakém bude ležet na obrazovce na ploché mřížce i na 3D stole z obou židlí. Klepnutí obrázek otočí o 90°, plynule, s Efekty „méně“ hned. Když jsou všechny lodě položené, MUST být tlačítko neaktivní. Slova „vodorovně“ a „svisle“ hráč MUST NOT vidět. Dotyková plocha je aspoň 44 × 44 bodů.

#### Scenario: Začátek rozmísťování
- **WHEN** hráč začne rozmísťovat a ještě neklepl na Otočit
- **THEN** tlačítko ukazuje loď o 3 dílech naležato a klepnutí na [5,9] ji položí na [5,8], [5,9] a [5,10]

#### Scenario: Otočení
- **WHEN** hráč klepne na tlačítko a pak na [2,4]
- **THEN** obrázek ukazuje loď o 3 dílech nastojato a loď leží na [2,4], [3,4] a [4,4], na mřížce i na 3D stole od `Seat2` nastojato

#### Scenario: Další loď
- **WHEN** hráč s obrázkem nastojato položí loď délky 3
- **THEN** obrázek ukazuje loď o 2 dílech nastojato

#### Scenario: Zvednutí
- **WHEN** hráč má položené všechny tři lodě a zvedne loď délky 2
- **THEN** tlačítko je zase aktivní a ukazuje loď o 2 dílech

#### Scenario: Vše položeno
- **WHEN** hráč položí třetí loď
- **THEN** tlačítko Otočit je neaktivní

#### Scenario: Méně efektů
- **WHEN** hráč s Efekty „méně“ klepne na tlačítko
- **THEN** obrázek je otočený hned, bez animace

### Requirement: Náhled lodě
Při rozmísťování SHALL hráč vidět průhlednou loď, kterou položí příští klepnutí, přesně na políčkách, kam se položí: na počítači pod myší, na dotyku dokud prst drží na vlastním moři. Na dotyku se loď MUST položit až po puštění, puštění mimo vlastní moře nic nepoloží. Na zakázaném místě je náhled červený a loď se nepoloží. Nad položenou lodí náhled není. Platí na ploché mřížce i na 3D stole.

#### Scenario: Myš u kraje
- **WHEN** hráč na počítači bez lodí najede myší naležato na [5,9]
- **THEN** vidí průhlednou loď na [5,8], [5,9] a [5,10] a klepnutí ji tam položí

#### Scenario: Zakázané místo
- **WHEN** leží loď na [5,5] a [5,6] a hráč najede myší na [6,7] s dvojkou naležato
- **THEN** náhled na [6,7] a [6,8] je červený a klepnutí nic nepoloží

#### Scenario: Prst drží a posouvá
- **WHEN** hráč na telefonu položí prst na [2,2], posune ho na [7,3] a pustí
- **THEN** během držení vidí průhlednou loď pod prstem a trojka se položí na [7,3], [7,4] a [7,5]

#### Scenario: Puštění mimo moře
- **WHEN** hráč na telefonu drží prst na [4,4], posune ho mimo vlastní moře a pustí
- **THEN** náhled zmizí a žádná loď se nepoloží

#### Scenario: Krátké klepnutí
- **WHEN** hráč na telefonu krátce klepne na [9,1] s trojkou naležato
- **THEN** loď se hned položí na [9,1], [9,2] a [9,3]

#### Scenario: Nad položenou lodí
- **WHEN** hráč najede myší na položenou loď
- **THEN** náhled není vidět a klepnutí loď zvedne
