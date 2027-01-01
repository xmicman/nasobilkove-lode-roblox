## MODIFIED Requirements

### Requirement: Násobilková mřížka
Systém SHALL používat mřížku 10 × 10, ve které má každé políčko hodnotu řádek × sloupec. Tabulka obsahuje 42 různých čísel.

#### Scenario: Číslo se čtyřmi výskyty
- **WHEN** se hledají políčka pro číslo 24
- **THEN** vrátí se [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Číslo mimo tabulku
- **WHEN** se hledají políčka pro číslo 13
- **THEN** nevrátí se žádné a hra vysvětlí, že 13 jde jen jako 1 × 13 a 13 už je mimo tabulku
