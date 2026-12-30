# hraci-stul Specification

## Purpose
Hrací stůl ve světě Robloxu: jak si k němu hráč sedne, co na něm vidí a jak na mřížce zamíří na políčko na počítači i na telefonu.

## Requirements

### Requirement: Stůl je vždy k dispozici
Server SHALL při startu zajistit, že ve `Workspace` je stůl `GameTable` se sedadly `Seat1` a `Seat2`. Ručně postavený stůl MUST NOT změnit ani smazat.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** objeví se stůl se dvěma židlemi a dvěma mřížkami 10 × 10

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly
- **THEN** server druhý stůl nevytvoří a stávající nechá beze změny

### Requirement: Usednutí a odchod
Hráč SHALL po usednutí vidět stůl shora a šikmo ze své strany, moře soupeře dál od sebe. Po odchodu od stolu se MUST vrátit běžná kamera a pohyb.

#### Scenario: Oba konce stolu
- **WHEN** si hráč sedne na `Seat1` nebo na `Seat2`
- **THEN** kamera do jedné sekundy najede na jeho stranu a čísla na okrajích mřížky vidí správně otočená

#### Scenario: Odchod
- **WHEN** hráč klepne na Odejít, vyskočí, nebo se jeho postava obnoví
- **THEN** sedadlo se uvolní a hráč má zase běžnou kameru a pohyb

### Requirement: Míření na políčko
Klepnutí na políčko v moři soupeře SHALL zamířit, druhé klepnutí na totéž políčko míření zruší. Pruhy vedou od čísla na okraji jen k políčku.

#### Scenario: Zamíření na 6 × 5
- **WHEN** hráč klepne na políčko v 6. řádku a 5. sloupci
- **THEN** zvýrazní se řádek 6 po 5. sloupec a sloupec 5 po 6. řádek a ukáže se 6 × 5 = ? a pod ním 5 × 6 = ?

#### Scenario: Čtvercové číslo
- **WHEN** hráč zamíří na políčko [6,6]
- **THEN** příklad 6 × 6 = ? se ukáže jen jednou

#### Scenario: Míří jen ten, kdo sedí
- **WHEN** na mřížku klepne hráč, který u stolu nesedí
- **THEN** nic se nezvýrazní

### Requirement: Plochá mřížka na telefonu
Na dotykovém zařízení SHALL hra po usednutí ukázat plochou mřížku přes obrazovku. Na šířku je vlevo přes celou výšku a ovládání vpravo, na výšku je mřížka nahoře a ovládání pod ní.

#### Scenario: Telefon na šířku
- **WHEN** hráč drží telefon na šířku s plochou 667 × 331 bodů
- **THEN** celá mřížka je vidět bez posouvání a políčko má aspoň 26 × 26 bodů

#### Scenario: Otočení telefonu
- **WHEN** hráč s namířeným políčkem otočí telefon
- **THEN** rozložení se přizpůsobí a zamířené políčko zůstane
