## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Ostrůvky obtížností s tabulemi
Zátoka SHALL mít uprostřed ostrůvek se stromem, majákem a tabulí žebříčku a kolem něj tři ostrůvky: Lehký, Střední a Těžký. Každý je se středem spojený lávkou. Na každém MUST stát naproti lávce tabule obtížnosti čelem k lávce a mezi lávkou a tabulí dva stoly této obtížnosti. Tabule MUST NOT stát v cestě od lávky ke stolům ani zakrývat desku stolu.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** ve `Workspace` je 6 stolů, 2 s obtížností 1, 2 s obtížností 2 a 2 s obtížností 3, každý na ostrůvku s tabulí své obtížnosti a bez stanu

#### Scenario: Tabule Těžký
- **WHEN** hráč dojde po lávce na ostrůvek Těžký
- **THEN** před sebou vidí tabuli „Těžký“ s mincí a „× 3“ a po stranách chodníku k ní dva stoly

#### Scenario: Ze středního ostrůvku
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na konci lávky u středního ostrůvku a dívá se k ostrůvku Střední
- **THEN** přečte na tabuli „Střední“ a „× 2“, písmena nápisu jsou vysoká aspoň 2,4 studu

#### Scenario: Pohled od stolu
- **WHEN** hráč sedí u kteréhokoli ze 6 stolů na `Seat1` nebo `Seat2`
- **THEN** tabule ani jiný stůl nezakrývá desku a klepnutí na [6,5] zamíří na [6,5]

## REMOVED Requirements

### Requirement: Ostrůvky obtížností
**Reason**: Stany nahradily tabule obtížnosti.
**Migration**: Požadavek „Ostrůvky obtížností s tabulemi“.
