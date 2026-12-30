# Spec Delta

## MODIFIED Requirements

### Requirement: Plochá mřížka na telefonu
Na dotykovém zařízení SHALL hra po usednutí ukázat plochou mřížku přes obrazovku, pokud hráč nepřepnul na standardní pohled. Tento kompaktní pohled MUST být výchozí. Na šířku je mřížka vlevo přes celou výšku a ovládání vpravo, na výšku je mřížka nahoře a ovládání pod ní.

#### Scenario: Telefon na šířku
- **WHEN** hráč drží telefon na šířku s plochou 667 × 331 bodů
- **THEN** celá mřížka je vidět bez posouvání a políčko má aspoň 26 × 26 bodů

#### Scenario: Otočení telefonu
- **WHEN** hráč s namířeným políčkem otočí telefon
- **THEN** rozložení se přizpůsobí a zamířené políčko zůstane

## ADDED Requirements

### Requirement: Přepínač pohledu na telefonu
Na dotykovém zařízení SHALL tlačítko v panelu přepínat mezi kompaktním a standardním pohledem. Ve standardním pohledu se plochá mřížka neukazuje a hráč míří i rozmisťuje lodě klepnutím na 3D stůl, panel MUST zůstat rozvržený pro telefon. Zvolený pohled MUST platit, dokud hráč hru nezavře, i po odchodu od stolu. Na počítači se tlačítko MUST NOT ukazovat.

#### Scenario: Přepnutí na 3D stůl
- **WHEN** hráč na telefonu s namířeným políčkem [6,5] klepne na tlačítko 3D stůl
- **THEN** plochá mřížka zmizí, na 3D stole zůstane zamířené [6,5], panel ukazuje 6 × 5 = ? a 5 × 6 = ? a tlačítko teď nabízí Mřížka

#### Scenario: Míření na 3D stole
- **WHEN** hráč ve standardním pohledu klepne na 3D stole na políčko ve 4. řádku a 7. sloupci moře soupeře
- **THEN** zamíří na [4,7] a ukáže se 4 × 7 = ?

#### Scenario: Rozmísťování na 3D stole
- **WHEN** hráč ve standardním pohledu při rozmísťování klepne na 3D stole na políčko [2,3] svého moře
- **THEN** položí tam loď stejně jako na ploché mřížce

#### Scenario: Pohled zůstane
- **WHEN** hráč přepne na 3D stůl, klepne na Odejít a znovu si sedne
- **THEN** hra je hned ve standardním pohledu bez ploché mřížky

#### Scenario: Počítač
- **WHEN** hráč sedí u stolu na počítači s oknem 1280 × 720 bodů
- **THEN** tlačítko pro přepnutí pohledu se neukazuje
