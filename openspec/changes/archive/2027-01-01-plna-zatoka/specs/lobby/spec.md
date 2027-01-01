## ADDED Requirements

### Requirement: Plná zátoka
Server SHALL zvládnout 12 hráčů, tedy 6 partií u 6 stolů najednou. Partie se MUST NOT ovlivňovat: výstřel, odchod, limit na tah ani konec u jednoho stolu nezmění stav jiného stolu. Každý hráč MUST dostávat jen stav své partie (invariant F2). Limit 12 hráčů na server se nastavuje v Creator Hubu, ne v kódu.

#### Scenario: Šest partií
- **WHEN** u všech 6 stolů hrají dva hráči a u stolu StulLehky1 hráč vystřelí 24
- **THEN** změní se jen partie u StulLehky1, ostatních 10 hráčů dostane nanejvýš stav své vlastní partie

#### Scenario: Soupeř odejde
- **WHEN** u stolu StulStredni2 soupeř odejde uprostřed souboje
- **THEN** partie u StulStredni2 skončí podle pravidel odchodu a zbylých 5 partií běží dál beze změny tahu i odpočtu

### Requirement: Příchod více hráčů najednou
Každá nová postava SHALL se objevit na volném místě na prostředním ostrůvku, aspoň 3 studů od ostatních postav. Postavy se MUST NOT objevit v sobě ani mimo ostrůvek. Míst MUST být aspoň 12. Když jsou všechna obsazená, postava se objeví na místě, které je nejdál od ostatních.

#### Scenario: Dvanáct hráčů najednou
- **WHEN** se během 2 sekund připojí 12 hráčů
- **THEN** každý stojí na jiném místě prostředního ostrůvku, žádné dvě postavy nejsou blíž než 3 study a nikdo nespadne do vody

#### Scenario: Volné místo po odchodu
- **WHEN** na ostrůvku stojí 11 postav a dvanáctý hráč se připojí
- **THEN** objeví se na jediném volném místě

### Requirement: Cizí stoly nezatěžují
Efekty výstřelů, zvuky a animace desky SHALL běžet jen pro vlastní stůl hráče. Klient MUST NOT dostávat výstřely z cizích stolů. Cizí stoly ukazují jen cedulku a postavy u stolu, takže telefon nemá víc práce, ani když hraje všech 6 stolů.

#### Scenario: Výstřel u vedlejšího stolu
- **WHEN** hráč hraje u StulLehky1 a u StulLehky2 padne výstřel se superbombou
- **THEN** hráč neuslyší zvuk ani neuvidí efekt a jeho partie se nezmění
