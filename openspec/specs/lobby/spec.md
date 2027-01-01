# lobby Specification

## Purpose

Zátoka se třemi ostrůvky obtížností, stoly s cedulkou stavu a molem s loděmi a lávky, ze kterých nejde spadnout.

## Requirements

### Requirement: Cedulka u stolu
U každého stolu SHALL být cedulka čitelná z lávky i z ostrůvku: „Volno“, když nikdo nesedí, „Čeká hráč. Přisedni si!“, když sedí jeden a nehraje, „Hraje s počítačem“, když sedí jeden a hraje s počítačem, a „Hraje se“, když sedí dva. Je to menší tabulka ve stylu tabulí zátoky bez medailonu, horní lišta „Volno“ zelená, „Čeká hráč“ žlutá, ostatní šedá. Cedulka MUST NOT ukazovat jména a hráči u stolu se MUST NOT ukazovat.

#### Scenario: Nikdo nesedí
- **WHEN** u stolu nikdo nesedí
- **THEN** cedulka ukazuje „Volno“ se zelenou lištou

#### Scenario: Jeden čeká
- **WHEN** hráč si sedne na `Seat1` a partii nezačne
- **THEN** do 1 sekundy ukazuje cedulka „Čeká hráč. Přisedni si!“ se žlutou lištou

#### Scenario: Hra s počítačem
- **WHEN** hráč na `Seat1` klepne na Hrát s počítačem
- **THEN** cedulka ukazuje „Hraje s počítačem“ se šedou lištou

#### Scenario: Dva hráči
- **WHEN** na `Seat2` si sedne druhý hráč
- **THEN** cedulka ukazuje „Hraje se“ se šedou lištou

#### Scenario: Konec partie
- **WHEN** partie skončí a oba odejdou
- **THEN** cedulka ukazuje „Volno“ se zelenou lištou

#### Scenario: Sedící hráč
- **WHEN** hráč sedí u stolu
- **THEN** žádnou cedulku nevidí a ostatní hráči na ostrůvku ji vidí dál

#### Scenario: Cesta k židli
- **WHEN** hráč jde od lávky k `Seat1` nebo `Seat2` kteréhokoli stolu
- **THEN** cedulka ani její patky mu nestojí v cestě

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

### Requirement: Příchod více hráčů najednou
Každá nová postava SHALL se objevit na volném místě na prostředním ostrůvku, aspoň 3 studů od ostatních postav. Postavy se MUST NOT objevit v sobě ani mimo ostrůvek. Míst MUST být aspoň 12. Když jsou všechna obsazená, postava se objeví na místě, které je nejdál od ostatních.

#### Scenario: Dvanáct hráčů najednou
- **WHEN** se během 2 sekund připojí 12 hráčů
- **THEN** každý stojí na jiném místě prostředního ostrůvku, žádné dvě postavy nejsou blíž než 3 study a nikdo nespadne do vody

#### Scenario: Volné místo po odchodu
- **WHEN** na ostrůvku stojí 11 postav a dvanáctý hráč se připojí
- **THEN** objeví se na jediném volném místě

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

### Requirement: Rozcestník u místa příchodu
Uprostřed prostředního ostrůvku SHALL stát rozcestník se třemi šipkami, každá míří k lávce své obtížnosti. Šipka MUST mít barvu lišty tabule té obtížnosti, nápis obtížnosti a 1 až 3 hvězdy, čitelné z obou stran. Spodní hrana šipek MUST být aspoň 6,5 studu nad palubou. Rozcestník MUST NOT stát na místě příchodu ani v cestě k lávkám a přidá nejvýš 24 dílů a 6 SurfaceGui.

#### Scenario: Směr k obtížnosti
- **WHEN** hráč přijde na prostřední ostrůvek
- **THEN** šipka „Lehký“ se zelenou lištou míří k lávce na Lehký ostrůvek s odchylkou nejvýš 5°, stejně „Střední“ a „Těžký“

#### Scenario: Nápisy v jazyce hráče
- **WHEN** hráč má angličtinu
- **THEN** šipky ukazují „Easy“ s 1 hvězdou, „Medium“ se 2 a „Hard“ se 3

#### Scenario: Nepřekáží
- **WHEN** 12 hráčů přijde najednou
- **THEN** žádné místo příchodu není blíž než 3 study od sloupu a postavy pod šipkami projdou
