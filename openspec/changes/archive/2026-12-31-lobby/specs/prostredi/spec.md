## MODIFIED Requirements

### Requirement: Ostrůvek kolem stolu
Server SHALL při startu postavit zátoku se středním ostrůvkem a třemi ostrůvky obtížností spojenými lávkami. Paluby ostrůvků a lávky MUST být v úrovni podlahy stolů. Ručně postavené věci ve `Workspace` MUST NOT změnit ani smazat. Když už tam zátoka nebo ručně postavený stůl je, další nestaví.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** všechny stoly a židle stojí na palubách, kolem je písek a moře a šedá deska není vidět

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je model `Zatoka`
- **THEN** server druhou nevytvoří a stávající nechá beze změny

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly a žádná `Zatoka`
- **THEN** server zátoku nepostaví a stůl i jeho okolí zůstanou beze změny

### Requirement: Pohyb po ostrůvku
Hráč SHALL začínat na středním ostrůvku čelem k lávkám a dojít ke všem 12 židlím bez skákání. Z ostrůvků ani z lávek MUST NOT spadnout ani odejít do moře.

#### Scenario: Začátek hry
- **WHEN** se hráč připojí
- **THEN** stojí na písku středního ostrůvku a vidí lávky ke všem třem ostrůvkům

#### Scenario: Cesta k těžkému stolu
- **WHEN** hráč jde ze startu po lávce na ostrůvek Těžký
- **THEN** dojde k oběma stolům a sedne si bez skákání

#### Scenario: Okraj ostrůvku
- **WHEN** hráč jde z lávky nebo ze středu ostrůvku k moři, i když přitom skáče
- **THEN** zastaví se na kraji a do vody nespadne
