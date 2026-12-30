# prubeh-partie Specification

## Purpose

Průběh partie u stolu, kterou řídí server: jak začne, jak hráč rozmístí lodě, jak se střídají výstřely, co hráč vidí po výstřelu a jak partie skončí nebo se zruší. Pravidla samotná popisuje `pravidla-partie`.

## Requirements

### Requirement: Začátek hry s počítačem
Hráč, který sedí u stolu sám a nehraje, SHALL vidět tlačítko Hrát s počítačem. Jeho stisknutí MUST založit partii proti počítači a začít rozmístění. Hráč, který u stolu nesedí, partii založit nesmí.

#### Scenario: Hráč sedí sám
- **WHEN** hráč sedí na `Seat1`, `Seat2` je prázdné a hráč stiskne Hrát s počítačem
- **THEN** začne rozmístění s odpočtem 90 sekund a počítač má lodě rozmístěné hned

#### Scenario: Požadavek od hráče mimo stůl
- **WHEN** server dostane žádost o hru s počítačem od hráče, který u stolu nesedí
- **THEN** partie nevznikne

### Requirement: Rozmístění lodí klepnutím
Klepnutí na prázdné políčko vlastního moře SHALL položit další chybějící loď ve zvoleném směru, klepnutí na položenou loď ji zvedne. Políčka, kam další loď nesmí, MUST mít křížek a na položené lodi MUST být vidět hodnoty jejích políček.

#### Scenario: Položení lodě
- **WHEN** hráč bez lodí zvolí vodorovný směr a klepne na [5,9]
- **THEN** loď délky 3 leží na [5,8], [5,9] a [5,10] a ukazuje čísla 40, 45 a 50

#### Scenario: Křížek u lodě
- **WHEN** leží loď na [5,5] a [5,6]
- **THEN** políčka [4,4] až [6,7] kromě lodě mají křížek a klepnutí na [6,7] loď nepoloží

#### Scenario: Zvednutí lodě
- **WHEN** hráč klepne na položenou loď
- **THEN** loď zmizí a hráč ji může položit jinam

### Requirement: Konec rozmístění
Hráč SHALL rozmístění ukončit tlačítkem Hotovo, jakmile má všechny tři lodě. Tlačítko Náhodně MUST rozmístit všechny lodě podle pravidel. Po 90 sekundách MUST server chybějící lodě doplnit a začít souboj. Server MUST odmítnout rozmístění, které neodpovídá pravidlům.

#### Scenario: Vypršení času
- **WHEN** má hráč po 90 sekundách položenou jednu loď
- **THEN** server doplní dvě lodě, položená zůstane na místě a začne souboj

#### Scenario: Podvržené rozmístění
- **WHEN** klient pošle lodě, které se dotýkají rohem
- **THEN** server je odmítne a hráč dál rozmisťuje

### Requirement: Střídání tahů
Server SHALL po rozmístění vylosovat, kdo začíná, a hráči oznámit, kdo je na tahu. Počítač MUST vystřelit nejdřív 1,5 sekundy po předání tahu, aby hráč stihl vidět výsledek.

#### Scenario: Začíná počítač
- **WHEN** los určí jako prvního počítač
- **THEN** hráč uvidí „Začíná počítač.“ a počítač vystřelí nejdřív za 1,5 sekundy

#### Scenario: Hráč na tahu
- **WHEN** je hráč na středním nebo těžkém stole na tahu
- **THEN** klávesnice a tlačítko Vystřelit jsou aktivní, jinak jsou neaktivní

#### Scenario: Hráč na tahu na lehkém stole
- **WHEN** je hráč na lehkém stole na tahu
- **THEN** klávesnice není vidět a tlačítko Vystřelit je aktivní, jakmile zamíří na číslo, které ještě nepoužil

### Requirement: Výstřel číslem
Na středním a těžkém stole SHALL hráč zadat číslo na klávesnici na obrazovce nebo na fyzické klávesnici a stisknout Vystřelit. Na lehkém stole střílí číslem zamířeného políčka. Kontrolu výstřelu MUST provést server. Hráč smí poslat nejvýš jeden výstřel za 0,5 sekundy, další se zahodí.

#### Scenario: Platný výstřel
- **WHEN** je hráč na tahu, zadá 24 a stiskne Vystřelit
- **THEN** server výstřel provede, hráč uvidí výsledek a tah přejde na počítač

#### Scenario: Zahlcení serveru
- **WHEN** klient pošle deset výstřelů během 0,2 sekundy
- **THEN** server zpracuje nejvýš první z nich

### Requirement: Číslo nesedí se zamířeným políčkem
Když hráč míří na políčko a zadá jiné číslo, než je jeho součin, hra SHALL výstřel neodeslat, nechat ho počítat znovu a tah mu nechat. Bez zamíření se výstřel odešle rovnou.

#### Scenario: Špatně spočítáno
- **WHEN** hráč míří na [6,5] a zadá 35
- **THEN** výstřel se neodešle a hra napíše „To není ono, zkus to znovu.“

#### Scenario: Bez míření
- **WHEN** hráč nemíří a zadá 35
- **THEN** výstřel se odešle

### Requirement: Vysvětlení neplatného výstřelu
Když server výstřel odmítne, hráč SHALL dostat krátkou českou větu, proč, a tah mu MUST zůstat. Věty nikdy nehodnotí dítě.

#### Scenario: Číslo mimo tabulku
- **WHEN** hráč vystřelí 13
- **THEN** uvidí vysvětlení, že 13 je prvočíslo a jde složit jen jako 1 × 13, a je dál na tahu

#### Scenario: Opakované číslo
- **WHEN** hráč podruhé vystřelí 24
- **THEN** uvidí „24 už jsi zkusil, vyber jiné číslo.“ a je dál na tahu

### Requirement: Zobrazení výsledků
Zasažené políčko a voda SHALL být vidět na mořích obou hráčů a lišit se tvarem, ne jen barvou. Voda je bez čísla. Potopená loď MUST ztmavnout. Poslední výstřel každého hráče MUST být vidět jako příklady v obou pořadích, hráčův žlutě, soupeřův fialově, a příklad, který trefil, červeně. Políčka posledního výstřelu MUST být na moři zvýrazněná stejnou barvou a po dopadu krátce zablikat.

#### Scenario: Zásah dvou políček
- **WHEN** hráč vystřelí 24 a soupeř má loď na [4,6]
- **THEN** na [4,6] je zásah, na [3,8], [6,4] a [8,3] voda a výpis ukáže 3 × 8, 8 × 3, 4 × 6 a 6 × 4 = 24 s červeným 4 × 6

#### Scenario: Zvýraznění posledního výstřelu
- **WHEN** počítač vystřelí 12
- **THEN** políčka [2,6], [3,4], [4,3] a [6,2] na moři hráče fialově zablikají a zůstanou fialově zvýrazněná až do dalšího výstřelu počítače

#### Scenario: Potopení
- **WHEN** hráč zasáhne poslední políčko lodě
- **THEN** celá loď ztmavne a hra napíše „Loď je potopená!“

### Requirement: Konec partie a odveta
Po konci partie hráč SHALL vidět, kdo vyhrál, zbylé lodě soupeře a počet výstřelů obou hráčů. Tlačítko Hrát znovu MUST začít nové rozmístění u stejného stolu, Odejít hráče zvedne od stolu.

#### Scenario: Výhra hráče
- **WHEN** hráč zasáhne sedmé políčko počítačových lodí
- **THEN** uvidí „Vyhrál jsi!“, počet výstřelů obou a tlačítka Hrát znovu a Odejít

#### Scenario: Prohra
- **WHEN** počítač zasáhne sedmé políčko hráčových lodí
- **THEN** hráč uvidí nezasažené lodě počítače a tlačítka Hrát znovu a Odejít

### Requirement: Zrušení partie
Když hráč potvrdí odchod od stolu, jeho postava se obnoví nebo se odpojí, server SHALL partii zrušit a stůl uvolnit. Zrušená partie MUST NOT pokračovat ani dát nikomu výhru.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč během souboje klepne na Odejít a odchod potvrdí
- **THEN** partie skončí bez vítěze a po novém usednutí hráč znovu vidí Hrát s počítačem

#### Scenario: Obnovení postavy uprostřed rozmísťování
- **WHEN** se hráči během rozmísťování obnoví postava
- **THEN** partie skončí bez vítěze a stůl je volný

### Requirement: Klient vidí jen svůj pohled
Server SHALL posílat klientovi jen pohled jeho hráče. Polohu nezasažených lodí počítače MUST klient dostat až po konci partie.

#### Scenario: Během souboje
- **WHEN** klient během souboje dostane stav partie
- **THEN** stav neobsahuje polohu nezasažených lodí počítače

### Requirement: Výstřel klepnutím na lehkém stole
Na lehkém stole SHALL hra po zamíření ukázat, kolik políček číslo zasáhne, a tlačítko s tím číslem. Jeho stisknutí nebo klávesa Enter MUST vystřelit bez zadávání. Číslice z fyzické klávesnice MUST NOT nic zapsat.

#### Scenario: Výstřel na 24
- **WHEN** hráč na lehkém stole zamíří na [4,6]
- **THEN** uvidí „24 zasáhne 4 pole“ a tlačítko „Vystřelit 24“, které vystřelí 24

#### Scenario: Číslo s jedním výskytem
- **WHEN** hráč na lehkém stole zamíří na [7,7]
- **THEN** uvidí „49 zasáhne 1 pole“

#### Scenario: Fyzická klávesnice na lehkém stole
- **WHEN** hráč na lehkém stole zamíří na [4,6] a na klávesnici napíše 3 a 5
- **THEN** číslice se nikam nezapíšou a Enter vystřelí 24

#### Scenario: Už použité číslo
- **WHEN** hráč na lehkém stole zamíří na políčko s číslem, které už vystřelil
- **THEN** tlačítko je neaktivní a hra napíše „24 už jsi zkusil, vyber jiné číslo.“

### Requirement: Zpráva o výstřelu bez nápisu Super-bomba
Zpráva o výsledku výstřelu MUST NOT na žádném stole obsahovat nápis „Super-bomba!“. Kolik políček číslo zasáhlo, ukazuje výpis výstřelů a na lehkém stole dosah čísla.

#### Scenario: Počítač vystřelí 40
- **WHEN** počítač na kterémkoli stole vystřelí 40 a trefí jen vodu
- **THEN** zpráva zní „Počítač vystřelil 40 = 4 × 10 = 5 × 8. Jen voda. Jsi na tahu!“ bez „Super-bomba!“
