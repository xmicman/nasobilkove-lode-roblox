# Spec Delta

## MODIFIED Requirements

### Requirement: Míření na políčko
Klepnutí na políčko v moři soupeře SHALL zamířit, druhé klepnutí na totéž políčko míření zruší. Pruhy vedou od čísla na okraji jen k políčku. Co se při míření ukáže navíc, určuje obtížnost stolu.

#### Scenario: Zamíření na 6 × 5
- **WHEN** hráč klepne na políčko v 6. řádku a 5. sloupci
- **THEN** zvýrazní se řádek 6 po 5. sloupec a sloupec 5 po 6. řádek a ukáže se 6 × 5 = ? a pod ním 5 × 6 = ?

#### Scenario: Čtvercové číslo
- **WHEN** hráč zamíří na políčko [6,6]
- **THEN** příklad 6 × 6 = ? se ukáže jen jednou

#### Scenario: Míří jen ten, kdo sedí
- **WHEN** na mřížku klepne hráč, který u stolu nesedí
- **THEN** nic se nezvýrazní

## ADDED Requirements

### Requirement: Obtížnost stolu
Každý stůl SHALL mít obtížnost lehký, střední nebo těžký, která platí pro oba hráče u stolu. Bez nastavení MUST být stůl lehký. Hráč u stolu vidí, jakou má stůl obtížnost.

#### Scenario: Výchozí stůl
- **WHEN** se hráč posadí ke stolu bez nastavené obtížnosti
- **THEN** vidí nápis Lehký stůl a nápovědu lehkého stolu

### Requirement: Nápověda podle obtížnosti
Lehký stůl SHALL ukázat hodnotu na každém nezasaženém políčku moře soupeře a při míření výsledek, opakovaný součet, mezisoučty a souseda. Střední stůl MUST výsledek a hodnoty políček skrýt, ale ukázat opakovaný součet, mezisoučty a souseda. Těžký stůl MUST ukázat jen příklad.

#### Scenario: Lehký stůl
- **WHEN** hráč na lehkém stole zamíří na [6,5]
- **THEN** všechna políčka ukazují svou hodnotu, příklad ukazuje 6 × 5 = 30 a pod ním je 5 + 5 + 5 + 5 + 5 + 5

#### Scenario: Střední stůl
- **WHEN** hráč na středním stole zamíří na [6,5]
- **THEN** ukáže se 6 × 5 = ?, nápověda 6 řad po 5 a 5 + 5 + 5 + 5 + 5 + 5 a v pruhu mezisoučty 5, 10, 15, 20, 25

#### Scenario: Soused
- **WHEN** hráč na středním stole už zasáhl [4,6] a zamíří na [4,7]
- **THEN** nápověda ukáže „od souseda 24: 24 + 4“

#### Scenario: Těžký stůl
- **WHEN** hráč na těžkém stole zamíří na [6,5]
- **THEN** ukáže se jen 6 × 5 = ? a 5 × 6 = ? bez součtu, mezisoučtů a hodnot políček
