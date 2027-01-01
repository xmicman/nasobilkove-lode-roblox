# lobby Specification

## Purpose

Zátoka se třemi ostrůvky obtížností, stoly s cedulkou stavu a molem s loděmi a lávky, ze kterých nejde spadnout.

## Requirements

### Requirement: Ostrůvky obtížností
Zátoka SHALL mít uprostřed ostrůvek se stromem, majákem a tabulí žebříčku a kolem něj tři ostrůvky: Lehký, Střední a Těžký. Každý je se středem spojený lávkou. Na každém MUST stát naproti lávce stan s nápisem obtížnosti, vidět už z lávky, a mezi lávkou a stanem dva stoly této obtížnosti. Střecha stanu MUST NOT být nad stolem.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** ve `Workspace` je 6 stolů, 2 s obtížností 1, 2 s obtížností 2 a 2 s obtížností 3, každý na ostrůvku se stanem své obtížnosti

#### Scenario: Stan Těžký stůl
- **WHEN** hráč dojde po lávce na ostrůvek Těžký
- **THEN** před sebou vidí stan „Těžký stůl, mince 3×“ a po stranách chodníku k němu dva stoly

#### Scenario: Pohled od stolu
- **WHEN** hráč sedí u kteréhokoli ze 6 stolů na `Seat1` nebo `Seat2`
- **THEN** stan ani jiný stůl nezakrývá desku a klepnutí na [6,5] zamíří na [6,5]

### Requirement: Cedulka u stolu
U každého stolu SHALL být cedulka čitelná z lávky i z ostrůvku: „Volno“, když nikdo nesedí, „Čeká hráč. Přisedni si!“, když sedí jeden a nehraje, „Hraje s počítačem“, když sedí jeden a hraje s počítačem, a „Hraje se“, když sedí dva. Cedulka MUST NOT ukazovat jména. Hráči, který sedí u stolu, se cedulky MUST NOT ukazovat.

#### Scenario: Nikdo nesedí
- **WHEN** u stolu nikdo nesedí
- **THEN** cedulka ukazuje „Volno“

#### Scenario: Jeden čeká
- **WHEN** hráč si sedne na `Seat1` a partii nezačne
- **THEN** do 1 sekundy ukazuje cedulka „Čeká hráč. Přisedni si!“

#### Scenario: Hra s počítačem
- **WHEN** hráč na `Seat1` klepne na Hrát s počítačem
- **THEN** cedulka ukazuje „Hraje s počítačem“

#### Scenario: Dva hráči
- **WHEN** na `Seat2` si sedne druhý hráč
- **THEN** cedulka ukazuje „Hraje se“

#### Scenario: Konec partie
- **WHEN** partie skončí a oba odejdou
- **THEN** cedulka ukazuje „Volno“

#### Scenario: Sedící hráč
- **WHEN** hráč sedí u stolu
- **THEN** žádnou cedulku nevidí a ostatní hráči na ostrůvku ji vidí dál

### Requirement: Molo s loděmi
U každé židle SHALL stát molo se třemi loděmi délek 3, 2 a 2, za stolem na straně dál od chodníku, srovnané s polovinou desky, kde je moře té strany. Lodě na obou molech stolu MUST mířit proti sobě. Molo MUST stát na zemi, nepřekrývat sloupky paluby, stůl, židli ani stan a jít jím projít. Před startem a během rozmísťování MUST na molu ubývat položené lodě. Mezi rozmístěním a koncem partie MUST být prázdné, potom zase plné. Molo MUST NOT prozradit, kde lodě na moři leží.

#### Scenario: Před partií
- **WHEN** u stolu nikdo nehraje a nikdo nepoložil loď
- **THEN** obě mola mají tři lodě

#### Scenario: Loď před startem
- **WHEN** hráč na `Seat1` před startem položí loď délky 3
- **THEN** na jeho molu zůstanou dvě lodě délky 2 a molo u `Seat2` se nezmění a cedulka dál ukazuje „Čeká hráč. Přisedni si!“

#### Scenario: Odchod před startem
- **WHEN** hráč na `Seat1` před startem položí dvě lodě a odejde
- **THEN** jeho molo má zase tři lodě

#### Scenario: Položená loď
- **WHEN** hráč na `Seat1` při rozmísťování položí loď délky 3
- **THEN** na jeho molu zůstanou dvě lodě délky 2 a molo u `Seat2` se nezmění

#### Scenario: Náhodně
- **WHEN** hráč na `Seat1` klepne na Náhodně
- **THEN** jeho molo je prázdné

#### Scenario: Konec partie
- **WHEN** partie skončí
- **THEN** obě mola mají zase tři lodě

#### Scenario: Poloha mola
- **WHEN** hráč stojí u `Seat1` stolu `StulTezky2`
- **THEN** jeho molo stojí za stolem naproti polovině desky s mořem `Seat1` na písku, spodkem na zemi, a ze židle nezakrývá desku

#### Scenario: Lodě proti sobě
- **WHEN** hráč se dívá na mola za stolem `StulLehky1`
- **THEN** přídě lodí na molu `Seat1` míří k molu `Seat2` a naopak

#### Scenario: Průchod molem
- **WHEN** hráč jde přes molo
- **THEN** projde jím a nezasekne se

### Requirement: Moře na všech stolech
Všech 6 stolů SHALL mít na deskách, u kterých hráč nesedí, prázdné moře v podobě své obtížnosti. Na telefonu MUST zátoka se všemi stoly běžet stejně plynule jako dnes s jedním stolem.

#### Scenario: Pohled ze středu
- **WHEN** hráč stojí na středním ostrůvku
- **THEN** na ostrůvcích Lehký a Střední vidí stoly s živým mořem a na ostrůvku Těžký s radarem

#### Scenario: Telefon
- **WHEN** hráč na telefonu přejde ze středu na ostrůvek Lehký a sedne si
- **THEN** pohyb ani kamera se nezasekávají

### Requirement: Volná cesta ke stolu
Od lávky ke každé ze 12 židlí SHALL vést volná cesta široká aspoň 4 study: po chodníku a pak napříč ke stolu s židlí. V cestě MUST NOT stát molo, cedulka, stan, jiný stůl ani jiný předmět zátoky.

#### Scenario: Příchod k Seat2
- **WHEN** hráč přijde po lávce na ostrůvek Lehký a jde k `Seat2` stolu `StulLehky1`
- **THEN** dojde k židli rovně po chodníku a pak napříč, aniž by obcházel molo nebo cedulku

#### Scenario: Všechna sedadla
- **WHEN** test projde cesty od lávky ke všem 12 sedadlům
- **THEN** žádný úsek široký 4 study nepřekrývá molo, cedulku, stan ani jiný stůl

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
