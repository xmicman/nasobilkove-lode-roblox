## MODIFIED Requirements

### Requirement: Pohyb po ostrůvku
Hráč SHALL začínat na středním ostrůvku čelem k lávkám a dojít ke všem 14 židlím bez skákání. Z ostrůvků ani z lávek MUST NOT spadnout ani odejít do moře.

#### Scenario: Začátek hry
- **WHEN** se hráč připojí
- **THEN** stojí na písku středního ostrůvku a vidí lávky ke všem třem ostrůvkům

#### Scenario: Cesta k těžkému stolu
- **WHEN** hráč jde ze startu po lávce na ostrůvek Těžký
- **THEN** dojde k oběma stolům a sedne si bez skákání

#### Scenario: Cesta ke třetímu lehkému stolu
- **WHEN** hráč jde ze startu po lávce na ostrůvek Lehký
- **THEN** dojde ke všem třem stolům a u `StulLehky3` si sedne na `Seat1` i `Seat2` bez skákání

#### Scenario: Okraj ostrůvku
- **WHEN** hráč jde z lávky nebo ze středu ostrůvku k moři, i když přitom skáče
- **THEN** zastaví se na kraji a do vody nespadne
