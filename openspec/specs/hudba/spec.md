# hudba Specification

## Purpose

Hudba na pozadí: klidná v zátoce, bitevní u stolu, vítězná písnička po výhře. Při výstřelu se ztiší a dá se vypnout v Nastavení, zvuky hry zůstanou.

## Requirements

### Requirement: Hudba v zátoce a u stolu
Klient SHALL hrát ve smyčce skladbu zátoky, když hráč nesedí, a skladbu stolu, když sedí u stolu. Při změně se skladby MUST plynule prolnout za 1,5 s. Během letu rakety a dopadu MUST být hudba ztlumená na polovinu. Skladby MUST být z Creator Store s licencí Robloxu. Hudbu MUST slyšet jen hráč sám, server ji neřídí.

#### Scenario: Usednutí
- **WHEN** hráč v zátoce usedne ke stolu
- **THEN** za 1,5 s hraje jen skladba stolu

#### Scenario: Výstřel
- **WHEN** hráč vystřelí a raketa letí 1,2 s
- **THEN** hudba hraje po dobu letu a dopadu na polovině hlasitosti a pak se vrátí

#### Scenario: Chybí skladba
- **WHEN** id skladby v `Config.MUSIC` je prázdné
- **THEN** hra běží bez hudby a bez chyby ve výstupu

### Requirement: Vypínač hudby
Okno Nastavení SHALL mít volbu „Hudba: Zapnutá / Vypnutá“ v češtině i angličtině. Volba se MUST uložit s ostatním nastavením a výchozí je zapnutá. Vypnutá hudba MUST NOT vypnout zvuky výstřelů a zásahů.

#### Scenario: Vypnutí
- **WHEN** hráč v Nastavení klepne na Vypnutá
- **THEN** hudba do 1,5 s utichne a výstřel dál zní

#### Scenario: Staré uložené nastavení
- **WHEN** přijde hráč s uloženým nastavením bez volby hudby
- **THEN** hudba hraje a jeho ostatní nastavení zůstane

#### Scenario: Podvržená volba
- **WHEN** klient pošle nastavení s hudbou „loud“
- **THEN** server nastavení zahodí jako každou neplatnou hodnotu

### Requirement: Vítězná písnička
Po výhře SHALL zaznít jednou vítězná skladba, až je konec partie vidět (po dopadu poslední rakety). Hudba stolu MUST během ní mlčet a po jejím konci se za 1,5 s vrátit. Písnička MUST skončit, když hráč klepne na Hrát znovu nebo odejde od stolu. Vypnutá hudba MUST vypnout i ji. Při prohře MUST NOT zaznít nic nového.

#### Scenario: Výhra
- **WHEN** hráč potopí poslední loď soupeře a raketa dopadne
- **THEN** zazní vítězná skladba a hudba stolu mlčí, po jejím konci se hudba stolu vrátí

#### Scenario: Hrát znovu
- **WHEN** hráč během vítězné skladby klepne na Hrát znovu
- **THEN** skladba se za 1,5 s ztiší a hraje hudba stolu

#### Scenario: Prohra
- **WHEN** počítač potopí poslední loď hráče
- **THEN** hraje dál hudba stolu, žádná jiná skladba nezazní
