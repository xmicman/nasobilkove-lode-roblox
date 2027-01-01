## MODIFIED Requirements

### Requirement: Vysvětlení neplatného výstřelu
Když server výstřel odmítne, hráč SHALL dostat krátkou českou větu, proč, a tah mu MUST zůstat. Věty nikdy nehodnotí dítě.

#### Scenario: Číslo mimo tabulku
- **WHEN** hráč vystřelí 13
- **THEN** uvidí „Číslo 13 v násobilce 10 × 10 neexistuje! Jde jen 1 × 13, a 13 už je mimo tabulku.“ a je dál na tahu

#### Scenario: Opakované číslo
- **WHEN** hráč podruhé vystřelí 24
- **THEN** uvidí „24 už jsi zkusil, vyber jiné číslo.“ a je dál na tahu
