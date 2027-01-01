## MODIFIED Requirements

### Requirement: Volná cesta ke stolu
Od lávky ke každé ze 14 židlí SHALL vést volná cesta široká aspoň 4 study: po chodníku a pak ke stolu s židlí, nejvýš se dvěma zatáčkami. V cestě MUST NOT stát molo, cedulka, stan, jiný stůl ani jiný předmět zátoky.

#### Scenario: Příchod k Seat2
- **WHEN** hráč přijde po lávce na ostrůvek Lehký a jde k `Seat2` stolu `StulLehky1`
- **THEN** dojde k židli rovně po chodníku a pak napříč, aniž by obcházel molo nebo cedulku

#### Scenario: Příchod ke třetímu lehkému stolu
- **WHEN** hráč přijde po lávce na ostrůvek Lehký a jde k `Seat1` nebo `Seat2` stolu `StulLehky3`
- **THEN** dojde k židli po chodníku nejvýš se dvěma zatáčkami, aniž by obcházel molo, cedulku nebo jiný stůl

#### Scenario: Všechna sedadla
- **WHEN** test projde cesty od lávky ke všem 14 sedadlům
- **THEN** žádný úsek široký 4 study nepřekrývá molo, cedulku, stan ani jiný stůl

### Requirement: Plná zátoka
Server SHALL zvládnout 12 hráčů, tedy 6 partií najednou u kterýchkoli 6 ze 7 stolů. Partie se MUST NOT ovlivňovat: výstřel, odchod, limit na tah ani konec u jednoho stolu nezmění stav jiného stolu. Každý hráč MUST dostávat jen stav své partie (invariant F2). Limit 12 hráčů na server se nastavuje v Creator Hubu, ne v kódu.

#### Scenario: Šest partií
- **WHEN** u 6 stolů hrají dva hráči, `StulLehky3` je volný a u stolu StulLehky1 hráč vystřelí 24
- **THEN** změní se jen partie u StulLehky1, ostatních 10 hráčů dostane nanejvýš stav své vlastní partie a cedulka u `StulLehky3` ukazuje „Volno“

#### Scenario: Tři lehké partie
- **WHEN** u `StulLehky1`, `StulLehky2` a `StulLehky3` hrají po dvou hráčích
- **THEN** všech 6 hráčů sedí u lehkého stolu a na serveru zbývá místo pro 6 dalších hráčů u středních a těžkých stolů

#### Scenario: Soupeř odejde
- **WHEN** u stolu StulStredni2 soupeř odejde uprostřed souboje
- **THEN** partie u StulStredni2 skončí podle pravidel odchodu a zbylé partie běží dál beze změny tahu i odpočtu

### Requirement: Cizí stoly nezatěžují
Efekty výstřelů, zvuky a animace desky SHALL běžet jen pro vlastní stůl hráče. Klient MUST NOT dostávat výstřely z cizích stolů. Cizí stoly ukazují jen cedulku a postavy u stolu, takže telefon nemá víc práce, ani když hraje všech 7 stolů.

#### Scenario: Výstřel u vedlejšího stolu
- **WHEN** hráč hraje u StulLehky1 a u StulLehky3 padne výstřel se superbombou
- **THEN** hráč neuslyší zvuk ani neuvidí efekt a jeho partie se nezmění

### Requirement: Ostrůvky obtížností s tabulemi
Zátoka SHALL mít uprostřed ostrůvek se stromem, majákem a tabulí žebříčku a kolem něj tři ostrůvky: Lehký, Střední a Těžký. Každý je se středem spojený lávkou. Na každém MUST stát naproti lávce tabule obtížnosti čelem k lávce a mezi lávkou a tabulí stoly této obtížnosti: tři na Lehkém, dva na Středním a dva na Těžkém. Tabule MUST NOT stát v cestě od lávky ke stolům ani zakrývat desku stolu.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** ve `Workspace` je 7 stolů, 3 s obtížností 1, 2 s obtížností 2 a 2 s obtížností 3, každý na ostrůvku s tabulí své obtížnosti a bez stanu

#### Scenario: Tabule Těžký
- **WHEN** hráč dojde po lávce na ostrůvek Těžký
- **THEN** před sebou vidí tabuli „Těžký“ s mincí a „× 3“ a po stranách chodníku k ní dva stoly

#### Scenario: Tabule Lehký
- **WHEN** hráč dojde po lávce na ostrůvek Lehký
- **THEN** vidí před sebou tabuli „Lehký“ s mincí a „× 1“ a tři stoly a žádný stůl ani molo nezakrývá nápis tabule

#### Scenario: Ze středního ostrůvku
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na konci lávky u středního ostrůvku a dívá se k ostrůvku Střední
- **THEN** přečte na tabuli „Střední“ a „× 2“, písmena nápisu jsou vysoká aspoň 2,4 studu

#### Scenario: Pohled od stolu
- **WHEN** hráč sedí u kteréhokoli ze 7 stolů na `Seat1` nebo `Seat2`
- **THEN** tabule ani jiný stůl nezakrývá desku a klepnutí na [6,5] zamíří na [6,5]
