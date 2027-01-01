# pravidla-partie Specification

## Purpose
Pravidla jedné partie Násobilkových lodí: mřížka, rozmístění lodí, výstřely, konec partie, počítačový soupeř a to, co smí který hráč vidět.

## Requirements

### Requirement: Násobilková mřížka
Systém SHALL používat mřížku 10 × 10, ve které má každé políčko hodnotu řádek × sloupec. Tabulka obsahuje 42 různých čísel.

#### Scenario: Číslo se čtyřmi výskyty
- **WHEN** se hledají políčka pro číslo 24
- **THEN** vrátí se [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Číslo mimo tabulku
- **WHEN** se hledají políčka pro číslo 13
- **THEN** nevrátí se žádné a hra vysvětlí, že 13 jde jen jako 1 × 13 a 13 už je mimo tabulku

### Requirement: Rozmístění lodí
Každý hráč SHALL mít lodě délky 3, 2 a 2, rovné, celé v mřížce a bez dotyku, a to ani rohem.

#### Scenario: Dotyk rohem
- **WHEN** leží loď na [5,5] a [5,6] a hráč položí další na [6,7] a [7,7]
- **THEN** rozmístění se odmítne

#### Scenario: Loď u kraje
- **WHEN** hráč položí vodorovnou loď délky 3 na [5,10]
- **THEN** loď se posune na [5,8], [5,9] a [5,10]

#### Scenario: Doplnění po vypršení času
- **WHEN** má hráč položenou jednu loď a čas vyprší
- **THEN** zbylé dvě se doplní náhodně podle pravidel a položená loď zůstane na místě

### Requirement: Výstřel číslem
Výstřel SHALL zasáhnout všechna políčka s daným součinem a předat tah soupeři. Super-bomby nemají omezený počet.

#### Scenario: Zásah a potopení
- **WHEN** má soupeř loď na [6,4], [6,5], [6,6] a hráč postupně vystřelí 24, 30 a 36
- **THEN** každý výstřel zasáhne jedno její políčko a po třetím je loď potopená

#### Scenario: Dvě lodě jedním číslem
- **WHEN** má soupeř různé lodě na [4,6] a [6,4] a hráč vystřelí 24
- **THEN** výstřel zasáhne obě

### Requirement: Neplatný výstřel nestojí tah
Systém SHALL odmítnout výstřel mimo pořadí, číslo mimo rozsah 1 až 100, jiný než celočíselný vstup, číslo mimo tabulku a číslo, které hráč už použil. Tah MUST zůstat hráči.

#### Scenario: Opakované číslo
- **WHEN** hráč podruhé vystřelí 24
- **THEN** výstřel se odmítne s kódem `repeated` a hráč je dál na tahu

#### Scenario: Stejné číslo použije soupeř
- **WHEN** hráč 1 vystřelil 24 a pak ho vystřelí hráč 2
- **THEN** výstřel hráče 2 platí

### Requirement: Konec partie
Partie SHALL skončit výhrou hráče, který první zasáhne všech 7 políček soupeřových lodí.

#### Scenario: Poslední zásah
- **WHEN** hráč zasáhne sedmé políčko soupeřových lodí
- **THEN** partie skončí, hráč vyhrál a další výstřely se odmítají s kódem `wrong_phase`

### Requirement: Utajení lodí
Pohled hráče MUST NOT obsahovat polohu nezasažených lodí soupeře, dokud partie neskončí.

#### Scenario: Během souboje
- **WHEN** si hráč během souboje vyžádá svůj pohled
- **THEN** pohled soupeřovy lodě neobsahuje

#### Scenario: Po konci
- **WHEN** partie skončila
- **THEN** pohled obsahuje všechny lodě soupeře

### Requirement: Počítačový soupeř
Počítač SHALL po zásahu střílet na sousední políčka, dva zásahy v řadě prodlužovat, okolí potopené lodě vynechat a jinak volit náhodně. MUST NOT číst nezasažené lodě hráče.

#### Scenario: Po prvním zásahu
- **WHEN** počítač číslem 24 zasáhl jen [6,4]
- **THEN** další výstřel vybírá z čísel 18, 20, 28 a 30

#### Scenario: Dva zásahy v řadě
- **WHEN** počítač zasáhl [6,4] a [6,5] a loď není potopená
- **THEN** další výstřel vybírá z čísel 18 a 36

### Requirement: Propadnutí tahu
Systém SHALL umět nechat tah hráče propadnout: tah přejde na soupeře bez výstřelu a hráči se započítá propadnutí. Propadnout MUST jen tah hráče, který je ve fázi souboje na tahu. Propadnutí MUST NOT změnit lodě, výstřely ani vítěze.

#### Scenario: Propadnutí
- **WHEN** je ve fázi souboje na tahu hráč 1 a jeho tah propadne
- **THEN** na tahu je hráč 2, hráč 1 má 1 propadnutí a žádný nový výstřel

#### Scenario: Hráč není na tahu
- **WHEN** je na tahu hráč 2 a systém zkusí nechat propadnout tah hráče 1
- **THEN** odmítne to s kódem `not_your_turn` a nic se nezmění

#### Scenario: Mimo souboj
- **WHEN** partie je ve fázi rozmísťování nebo skončila
- **THEN** propadnutí se odmítne s kódem `wrong_phase`
