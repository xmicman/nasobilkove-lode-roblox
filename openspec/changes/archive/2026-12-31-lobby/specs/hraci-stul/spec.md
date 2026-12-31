## MODIFIED Requirements

### Requirement: Stůl je vždy k dispozici
Server SHALL při startu zajistit stoly ve `Workspace`. Když tam žádný stůl není, MUST postavit 6 stolů podle rozložení zátoky, každý se sedadly `Seat1` a `Seat2` a s obtížností v atributu `Level`. Ručně postavený stůl `GameTable` MUST NOT změnit ani smazat a další stoly k němu nestaví.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** objeví se 6 stolů, každý se dvěma židlemi a dvěma mřížkami 10 × 10

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly
- **THEN** server žádný další stůl nevytvoří a stávající nechá beze změny

#### Scenario: Dva stoly zároveň
- **WHEN** u jednoho lehkého stolu hrají dva hráči a u druhého lehkého stolu hraje třetí hráč s počítačem
- **THEN** obě partie běží samostatně a každý hráč vidí jen svou
