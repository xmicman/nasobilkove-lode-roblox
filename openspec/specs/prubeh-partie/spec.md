# prubeh-partie Specification

## Purpose

Průběh partie u stolu, kterou řídí server: jak začne, jak hráč rozmístí lodě, jak se střídají výstřely, co hráč vidí po výstřelu a jak partie skončí nebo se zruší. Pravidla samotná popisuje `pravidla-partie`.

## Requirements

### Requirement: Začátek hry s počítačem
Hráč, který sedí u stolu sám a nehraje, SHALL vidět tlačítko Hrát s počítačem. Jeho stisknutí MUST založit partii proti počítači s loděmi, které hráč položil před startem. Hráč, který u stolu nesedí, partii založit nesmí. Když u stolu sedí i druhý hráč, tlačítko Hrát s počítačem se MUST NOT ukázat.

#### Scenario: Hráč sedí sám
- **WHEN** hráč sedí na `Seat1`, `Seat2` je prázdné, hráč nepoložil žádnou loď a stiskne Hrát s počítačem
- **THEN** začne rozmístění s odpočtem 90 sekund a počítač má lodě rozmístěné hned

#### Scenario: Požadavek od hráče mimo stůl
- **WHEN** server dostane žádost o hru s počítačem od hráče, který u stolu nesedí
- **THEN** partie nevznikne

#### Scenario: U stolu sedí dva
- **WHEN** na `Seat1` i `Seat2` sedí hráč a klient na `Seat1` pošle žádost o hru s počítačem
- **THEN** server ji odmítne a partie proti počítači nevznikne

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
Hráč SHALL rozmístění ukončit tlačítkem Hotovo, jakmile má všechny tři lodě. Kdo má všechny lodě už při startu partie, je hotový bez Hotovo. Tlačítko Náhodně MUST rozmístit všechny lodě podle pravidel. Po 90 sekundách MUST server chybějící lodě doplnit a začít souboj. Server MUST odmítnout rozmístění, které neodpovídá pravidlům.

#### Scenario: Vypršení času
- **WHEN** má hráč po 90 sekundách položenou jednu loď
- **THEN** server doplní dvě lodě, položená zůstane na místě a začne souboj

#### Scenario: Podvržené rozmístění
- **WHEN** klient pošle lodě, které se dotýkají rohem
- **THEN** server je odmítne a hráč dál rozmisťuje

#### Scenario: Hotový už při startu
- **WHEN** hráč na `Seat1` má před startem tři lodě a na `Seat2` si sedne druhý hráč bez lodí
- **THEN** hráč na `Seat1` vidí „Lodě jsou schované. Za chvilku začneme.“ a souboj začne, až klepne na Hotovo hráč na `Seat2`

### Requirement: Střídání tahů
Server SHALL po rozmístění vylosovat, kdo začíná, a hráči oznámit, kdo je na tahu. Počítač MUST vystřelit nejdřív 4 sekundy po předání tahu, aby hráč stihl vidět let, dopad a přesun kamery. Během efektu výstřelu MUST být tlačítko Vystřelit neaktivní.

#### Scenario: Začíná počítač
- **WHEN** los určí jako prvního počítač
- **THEN** hráč uvidí „Začíná počítač.“ a počítač vystřelí nejdřív za 4 sekundy

#### Scenario: Počítač po tahu hráče
- **WHEN** hráč vystřelí a tah přejde na počítač
- **THEN** počítač vystřelí nejdřív 4 sekundy po výstřelu hráče, tedy až po jeho dopadu a návratu kamery

#### Scenario: Hráč na tahu
- **WHEN** je hráč na středním nebo těžkém stole na tahu
- **THEN** klávesnice a tlačítko Vystřelit jsou aktivní, jinak jsou neaktivní

#### Scenario: Hráč na tahu na lehkém stole
- **WHEN** je hráč na lehkém stole na tahu
- **THEN** klávesnice není vidět a tlačítko Vystřelit je aktivní, jakmile zamíří na číslo, které ještě nepoužil

#### Scenario: Během efektu
- **WHEN** počítač vystřelí a hráč je na tahu, ale střely ještě letí
- **THEN** tlačítko Vystřelit je neaktivní a aktivní se stane nejpozději 2,2 sekundy po výstřelu počítače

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
- **THEN** uvidí „Číslo 13 v násobilce 10 × 10 neexistuje! Jde jen 1 × 13, a 13 už je mimo tabulku.“ a je dál na tahu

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
Po konci partie hráč SHALL vidět, kdo vyhrál, zbylé lodě soupeře a počet výstřelů obou hráčů. Odejít hráče zvedne od stolu. V partii s počítačem MUST Hrát znovu začít nové rozmístění u stejného stolu hned. Když u stolu sedí dva hráči, nová partie MUST začít, až klepnou na Hrát znovu oba. Kdo klepne první, čeká na soupeře. Když soupeř mezitím odejde, nabídne se Hrát s počítačem.

#### Scenario: Výhra hráče
- **WHEN** hráč zasáhne sedmé políčko lodí soupeře
- **THEN** uvidí velký nápis „Vyhrál jsi!“, počet výstřelů obou a tlačítka Hrát znovu a Odejít

#### Scenario: Prohra
- **WHEN** počítač zasáhne sedmé políčko hráčových lodí
- **THEN** hráč uvidí velký nápis „Tentokrát vyhrál počítač.“, nezasažené lodě počítače a tlačítka Hrát znovu a Odejít

#### Scenario: Odveta dvou hráčů
- **WHEN** po partii dvou hráčů klepne na Hrát znovu jen hráč na `Seat1`
- **THEN** vidí „Čekáme na soupeře.“ a rozmístění začne pro oba, až klepne i hráč na `Seat2`

#### Scenario: Soupeř po konci odejde
- **WHEN** hráč na `Seat1` čeká na odvetu a hráč na `Seat2` odejde
- **THEN** hráč na `Seat1` uvidí tlačítko Hrát s počítačem

### Requirement: Zrušení partie
Když hráč potvrdí odchod od stolu, jeho postava se obnoví nebo se odpojí, server SHALL podle fáze a soupeře partii zrušit, nebo za něj nechat dohrát počítač. Partie proti počítači a partie dvou hráčů ve fázi rozmísťování se MUST zrušit bez vítěze. Zrušená partie MUST NOT pokračovat ani dát nikomu výhru.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč během souboje s počítačem klepne na Odejít a odchod potvrdí
- **THEN** partie skončí bez vítěze a po novém usednutí hráč znovu vidí Hrát s počítačem

#### Scenario: Obnovení postavy uprostřed rozmísťování
- **WHEN** se hráči během rozmísťování s počítačem obnoví postava
- **THEN** partie skončí bez vítěze a stůl je volný

#### Scenario: Soupeř odejde při rozmísťování
- **WHEN** dva hráči rozmisťují lodě a hráč na `Seat2` odejde
- **THEN** partie skončí bez vítěze, hráč na `Seat1` sedí dál a vidí Hrát s počítačem

### Requirement: Klient vidí jen svůj pohled
Server SHALL posílat každému klientovi jen pohled jeho hráče. Polohu nezasažených lodí soupeře, ať je to počítač, nebo druhý hráč, MUST klient dostat až po konci partie.

#### Scenario: Během souboje
- **WHEN** klient během souboje dostane stav partie
- **THEN** stav neobsahuje polohu nezasažených lodí počítače

#### Scenario: Během souboje dvou hráčů
- **WHEN** hráč na `Seat1` během souboje s hráčem na `Seat2` dostane stav partie
- **THEN** stav neobsahuje polohu nezasažených lodí hráče na `Seat2` a jeho rozmístění během rozmísťování

### Requirement: Výstřel klepnutím na lehkém stole
Na lehkém stole SHALL být místo klávesnice jedno tlačítko výstřelu. Po zamíření MUST ukázat číslo políčka a pod ním, kolik políček číslo zasáhne. Jeho stisknutí nebo klávesa Enter MUST vystřelit bez zadávání. Bez zamíření tlačítko vyzve vybrat políčko. Když hráč střílet nemůže, tlačítko je neaktivní a říká proč. Číslice z fyzické klávesnice MUST NOT nic zapsat.

#### Scenario: Výstřel na 24
- **WHEN** hráč na lehkém stole zamíří na [4,6]
- **THEN** uvidí tlačítko „Vystřelit 24“ s druhým řádkem „zasáhne 4 pole“, které vystřelí 24

#### Scenario: Číslo s jedním výskytem
- **WHEN** hráč na lehkém stole zamíří na [7,7]
- **THEN** tlačítko ukáže „Vystřelit 49“ a „zasáhne 1 pole“

#### Scenario: Bez zamíření
- **WHEN** je hráč na lehkém stole na tahu a nemíří
- **THEN** neaktivní tlačítko ukáže „Vyber políčko“

#### Scenario: Tah počítače
- **WHEN** počítač vystřelil a jeho střela ještě letí
- **THEN** neaktivní tlačítko ukáže „Letí střela počítače…“, a než počítač vystřelí, „Počítač míří…“

#### Scenario: Fyzická klávesnice na lehkém stole
- **WHEN** hráč na lehkém stole zamíří na [4,6] a na klávesnici napíše 3 a 5
- **THEN** číslice se nikam nezapíšou a Enter vystřelí 24

#### Scenario: Už použité číslo
- **WHEN** hráč na lehkém stole zamíří na políčko s číslem 24, které už vystřelil
- **THEN** tlačítko je neaktivní s druhým řádkem „už jsi zkusil“ a hra napíše „24 už jsi zkusil, vyber jiné číslo.“

### Requirement: Zpráva o výstřelu bez nápisu Super-bomba
Zpráva o výsledku výstřelu SHALL na všech stolech říct jen, kdo střílel, jaké číslo, výsledek a kdo je na tahu, ve tvaru „Počítač vystřelil číslo 40. Jen voda. Jsi na tahu!“. Zpráva MUST NOT obsahovat rozklad čísla na příklady ani nápis „Super-bomba!“. Žádný text ve hře MUST NOT obsahovat zápis se dvěma rovnítky. Kolik políček číslo zasáhlo, ukazuje výpis výstřelů a na lehkém stole dosah čísla.

#### Scenario: Počítač vystřelí 40
- **WHEN** počítač na kterémkoli stole vystřelí 40 a trefí jen vodu
- **THEN** zpráva zní „Počítač vystřelil číslo 40. Jen voda. Jsi na tahu!“ bez „Super-bomba!“

#### Scenario: Soupeř zasáhne
- **WHEN** v partii dvou hráčů hráč na `Seat2` vystřelí 12 a zasáhne jedno políčko lodi hráče na `Seat1`
- **THEN** hráč na `Seat1` vidí „Soupeř vystřelil číslo 12. 1 zásah! Jsi na tahu!“

#### Scenario: Hráč zasáhne
- **WHEN** hráč vystřelí 24 a zasáhne jedno políčko lodi soupeře
- **THEN** vidí „Vystřelil jsi číslo 24. 1 zásah!“

#### Scenario: Potopení
- **WHEN** hráč vystřelí 30 a zásahem potopí loď
- **THEN** vidí „Vystřelil jsi číslo 30. 1 zásah! Loď je potopená!“

### Requirement: Výsledek až po dopadu
Během letu SHALL hra ukazovat moře ve stavu před výstřelem. Každé políčko MUST změnit vzhled až při svém dopadu a zpráva s výsledkem se MUST ukázat nejpozději 2,2 sekundy po výstřelu. Když během efektu přijde další stav ze serveru, efekt se MUST přeskočit a ukázat nejnovější stav. Na telefonu v kompaktním pohledu se během letu SHALL ukázat 3D stůl a po dopadu vrátit plochá mřížka. Když má hráč Efekty nastavené na „méně“, MUST se políčka i zpráva změnit hned po výstřelu.

#### Scenario: Políčka se mění postupně
- **WHEN** hráč vystřelí 24 a 1,1 sekundy po výstřelu se podívá na moře soupeře
- **THEN** [3,8] už ukazuje vodu, [4,6], [6,4] a [8,3] ještě vypadají jako před výstřelem a zpráva s výsledkem ještě není vidět

#### Scenario: Zpráva po dopadu
- **WHEN** hráč vystřelí 24
- **THEN** nejpozději za 2,2 sekundy uvidí „Vystřelil jsi číslo 24.“ s výsledkem

#### Scenario: Přeskočení efektu
- **WHEN** střely hráče ještě letí a ze serveru už přijde stav s dalším výstřelem počítače
- **THEN** střely hráče zmizí, moře hned ukáže výsledek hráčova výstřelu a efekt pokračuje výstřelem počítače

#### Scenario: Telefon v kompaktním pohledu
- **WHEN** hráč na telefonu s plochou mřížkou vystřelí 24
- **THEN** během letu je vidět 3D stůl a nejpozději za 2,2 sekundy se vrátí plochá mřížka

#### Scenario: Méně efektů
- **WHEN** hráč má Efekty na „méně“ a vystřelí 24
- **THEN** všechna čtyři políčka ukážou výsledek hned a hned je vidět i zpráva „Vystřelil jsi číslo 24.“ s výsledkem

### Requirement: Výrazný konec partie
Po dopadu posledního výstřelu partie SHALL nahoře uprostřed obrazovky vyskočit velký nápis s výsledkem a počtem výstřelů obou hráčů. Nápis MUST zůstat, dokud hráč neklepne na Hrát znovu nebo Odejít, a MUST NOT zakrýt moře soupeře. Při výhře SHALL z horního okraje 3 sekundy padat konfety. Nápis prohry MUST být klidný, bez konfet a nehodnotí hráče.

#### Scenario: Nápis až po dopadu
- **WHEN** hráč vystřelí 24 a tím potopí poslední loď počítače
- **THEN** během letu střel žádný nápis není, po konci efektu vyskočí „Vyhrál jsi!“ s počtem výstřelů a 3 sekundy padají konfety

#### Scenario: Prohra bez konfet
- **WHEN** počítač potopí poslední loď hráče
- **THEN** vyskočí „Tentokrát vyhrál počítač.“ s počtem výstřelů, konfety nepadají a zbylé lodě počítače jsou vidět

#### Scenario: Hrát znovu
- **WHEN** hráč po výhře klepne na Hrát znovu
- **THEN** nápis zmizí a začne nové rozmístění u stejného stolu

#### Scenario: Méně efektů
- **WHEN** hráč má Efekty na „méně“ a vyhraje
- **THEN** nápis „Vyhrál jsi!“ se ukáže hned bez vyskočení a konfety nepadají

### Requirement: Partie dvou hráčů
Když si ke stolu, kde sedí hráč a nehraje, sedne druhý hráč, SHALL partie dvou hráčů začít sama. Lodě položené před startem MUST zůstat. Oba MUST rozmisťovat současně a souboj MUST začít, až jsou hotoví oba, nebo po 90 sekundách s doplněnými loděmi. Kdo začíná, se losuje. Výstřel člověka MUST NOT mít prodlevu počítače.

#### Scenario: Druhý hráč si sedne
- **WHEN** hráč sedí na `Seat1` a nehraje a na `Seat2` si sedne druhý hráč
- **THEN** oběma začne rozmístění s odpočtem 90 sekund

#### Scenario: Jeden je hotový
- **WHEN** hráč na `Seat1` klepne na Hotovo a hráč na `Seat2` ještě rozmisťuje
- **THEN** hráč na `Seat1` vidí „Lodě jsou schované. Za chvilku začneme.“ a souboj začne, až klepne na Hotovo i druhý

#### Scenario: Hrát spolu s hotovými loděmi
- **WHEN** hráč na `Seat1` dohraje s počítačem, na `Seat2` si sedne druhý, položí tři lodě a oba klepnou na Hrát spolu
- **THEN** začne rozmísťování, hráč na `Seat2` je hned hotový a hráč na `Seat1` rozmisťuje s prázdným mořem

#### Scenario: Soupeř lodě nevidí
- **WHEN** hráč na `Seat1` položí před startem dvě lodě a na `Seat2` si sedne druhý hráč
- **THEN** stav, který dostane hráč na `Seat2`, neobsahuje polohu lodí hráče na `Seat1`

#### Scenario: Střídání
- **WHEN** hráč na `Seat1` vystřelí 24
- **THEN** oběma letí stejná střela a na tahu je hráč na `Seat2`

### Requirement: Odchod soupeře během souboje
Když během souboje dvou hráčů jeden odejde, SHALL za něj dohrát počítač se stejnými pravidly a prodlevou jako počítačový soupeř. Zbylý hráč MUST vidět „Soupeř odešel. Dohraje za něj počítač.“ a do konce souboje „Za soupeře teď hraje počítač.“ Partie MUST pokračovat ze stejného stavu a výhra se počítá stejně.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč na `Seat2` během souboje odejde a hráč na `Seat1` je na tahu
- **THEN** hráč na `Seat1` vidí „Soupeř odešel. Dohraje za něj počítač.“, vystřelí a počítač za `Seat2` odpoví nejdřív za 4 sekundy

#### Scenario: Po dalším výstřelu
- **WHEN** za odešlého hráče na `Seat2` vystřelil počítač číslo 12 a netrefil
- **THEN** hráč na `Seat1` vidí „Počítač vystřelil číslo 12. Jen voda. Jsi na tahu!“ a pod tím „Za soupeře teď hraje počítač.“

### Requirement: Limit na tah
V partii dvou hráčů SHALL hráč na tahu po 60 sekundách bez výstřelu dostat laskavé upozornění. Po dalších 60 sekundách MUST tah propadnout a přejít na soupeře. Po třetím propadnutí v partii SHALL za hráče dohrát počítač. Odpočet se MUST NOT ukazovat. V partii s počítačem limit neplatí.

#### Scenario: Upozornění
- **WHEN** je hráč na `Seat1` na tahu 60 sekund a nevystřelí
- **THEN** uvidí „Jsi na tahu. Vyber políčko a vystřel.“ a tah má dál

#### Scenario: Propadnutí tahu
- **WHEN** hráč na `Seat1` nevystřelí ani 120 sekund od začátku tahu
- **THEN** tah přejde na `Seat2` bez výstřelu, hráč na `Seat1` vidí „Tah přešel na soupeře.“ a hráč na `Seat2` „Soupeř nevystřelil. Jsi na tahu!“

#### Scenario: Třetí propadnutí
- **WHEN** hráči na `Seat1` propadne v jedné partii třetí tah
- **THEN** za něj dál hraje počítač a hráč vidí „Za tebe teď dohraje počítač.“

#### Scenario: Partie s počítačem
- **WHEN** hráč hraje s počítačem a 3 minuty nevystřelí
- **THEN** tah mu zůstane a žádné upozornění nedostane

### Requirement: Soupeř ve zprávách
V partii dvou hráčů SHALL zprávy a texty mluvit o soupeři, v partii s počítačem o počítači. Když za soupeře dohrává počítač, zprávy MUST mluvit o počítači.

#### Scenario: Začátek
- **WHEN** v partii dvou hráčů los určí, že začíná hráč na `Seat2`
- **THEN** hráč na `Seat1` vidí „Začíná soupeř.“

#### Scenario: Výstřel soupeře
- **WHEN** hráč na `Seat2` vystřelí 12 a netrefí
- **THEN** hráč na `Seat1` vidí „Soupeř vystřelil číslo 12. Jen voda. Jsi na tahu!“

#### Scenario: Prohra se soupeřem
- **WHEN** hráč na `Seat2` potopí poslední loď hráče na `Seat1`
- **THEN** hráč na `Seat1` vidí velký nápis „Tentokrát vyhrál soupeř.“ a „Výstřelů: ty 9, soupeř 10.“

### Requirement: Zpráva hned po výstřelu
Hned po výstřelu SHALL info ukázat první část zprávy, třeba „Vystřelil jsi číslo 24.“, a výsledek se MUST doplnit až po dopadu. Výsledek hráčova výstřelu MUST zůstat vidět i během letu střely soupeře, pod ním je první část zprávy soupeře, dokud ji nenahradí jeho výsledek. Platí pro hráče, počítač i soupeře na všech stolech.

#### Scenario: Během letu vlastní střely
- **WHEN** hráč vystřelí 24 a střely ještě letí
- **THEN** info ukazuje „Vystřelil jsi číslo 24.“ bez výsledku

#### Scenario: Po dopadu
- **WHEN** střely čísla 24 dopadnou a jedna trefí loď
- **THEN** info ukazuje „Vystřelil jsi číslo 24. 1 zásah!“

#### Scenario: Během letu střely počítače
- **WHEN** hráč trefil 24 jednou a počítač pak vystřelí 40, jehož střely ještě letí
- **THEN** info ukazuje „Vystřelil jsi číslo 24. 1 zásah!“ a pod tím „Počítač vystřelil číslo 40.“

#### Scenario: Méně efektů
- **WHEN** hráč má Efekty na „méně“ a vystřelí 24
- **THEN** hned vidí celou zprávu „Vystřelil jsi číslo 24. 1 zásah!“

### Requirement: Tlačítko Otočit
Při rozmísťování SHALL tlačítko směru ukazovat kruhovou šipku a obrázek lodě, kterou položí příští klepnutí, ve správné délce a v tom směru, v jakém bude ležet na obrazovce na ploché mřížce i na 3D stole z obou židlí. Klepnutí obrázek otočí o 90°, plynule, s Efekty „méně“ hned. Když jsou všechny lodě položené, MUST být tlačítko neaktivní. Slova „vodorovně“ a „svisle“ hráč MUST NOT vidět. Dotyková plocha je aspoň 44 × 44 bodů.

#### Scenario: Začátek rozmísťování
- **WHEN** hráč začne rozmísťovat a ještě neklepl na Otočit
- **THEN** tlačítko ukazuje loď o 3 dílech naležato a klepnutí na [5,9] ji položí na [5,8], [5,9] a [5,10]

#### Scenario: Otočení
- **WHEN** hráč klepne na tlačítko a pak na [2,4]
- **THEN** obrázek ukazuje loď o 3 dílech nastojato a loď leží na [2,4], [3,4] a [4,4], na mřížce i na 3D stole od `Seat2` nastojato

#### Scenario: Další loď
- **WHEN** hráč s obrázkem nastojato položí loď délky 3
- **THEN** obrázek ukazuje loď o 2 dílech nastojato

#### Scenario: Zvednutí
- **WHEN** hráč má položené všechny tři lodě a zvedne loď délky 2
- **THEN** tlačítko je zase aktivní a ukazuje loď o 2 dílech

#### Scenario: Vše položeno
- **WHEN** hráč položí třetí loď
- **THEN** tlačítko Otočit je neaktivní

#### Scenario: Méně efektů
- **WHEN** hráč s Efekty „méně“ klepne na tlačítko
- **THEN** obrázek je otočený hned, bez animace

### Requirement: Náhled lodě
Při rozmísťování SHALL hráč vidět průhlednou loď, kterou položí příští klepnutí, přesně na políčkách, kam se položí: na počítači pod myší, na dotyku dokud prst drží na vlastním moři. Na dotyku se loď MUST položit až po puštění, puštění mimo vlastní moře nic nepoloží. Na zakázaném místě je náhled červený a loď se nepoloží. Nad položenou lodí náhled není. Platí na ploché mřížce i na 3D stole.

#### Scenario: Myš u kraje
- **WHEN** hráč na počítači bez lodí najede myší naležato na [5,9]
- **THEN** vidí průhlednou loď na [5,8], [5,9] a [5,10] a klepnutí ji tam položí

#### Scenario: Zakázané místo
- **WHEN** leží loď na [5,5] a [5,6] a hráč najede myší na [6,7] s dvojkou naležato
- **THEN** náhled na [6,7] a [6,8] je červený a klepnutí nic nepoloží

#### Scenario: Prst drží a posouvá
- **WHEN** hráč na telefonu položí prst na [2,2], posune ho na [7,3] a pustí
- **THEN** během držení vidí průhlednou loď pod prstem a trojka se položí na [7,3], [7,4] a [7,5]

#### Scenario: Puštění mimo moře
- **WHEN** hráč na telefonu drží prst na [4,4], posune ho mimo vlastní moře a pustí
- **THEN** náhled zmizí a žádná loď se nepoloží

#### Scenario: Krátké klepnutí
- **WHEN** hráč na telefonu krátce klepne na [9,1] s trojkou naležato
- **THEN** loď se hned položí na [9,1], [9,2] a [9,3]

#### Scenario: Nad položenou lodí
- **WHEN** hráč najede myší na položenou loď
- **THEN** náhled není vidět a klepnutí loď zvedne

### Requirement: Začít rozmisťování znovu
Při rozmísťování a před startem SHALL být tlačítko „Začít znovu“, které zvedne všechny položené lodě najednou. MUST být vidět jen tehdy, když leží aspoň jedna loď a hráč neklepl na Hotovo, jinak jeho místo zůstane prázdné. Směr na tlačítku Otočit a odpočet rozmístění se nemění. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Dvě lodě zpátky
- **WHEN** hráč má položenou trojku a dvojku a klepne na Začít znovu
- **THEN** moře je prázdné, tlačítko Otočit ukazuje trojku a tlačítka Začít znovu a Vzít loď zpátky nejsou vidět

#### Scenario: Bez lodí
- **WHEN** hráč začne rozmísťovat a ještě nepoložil žádnou loď
- **THEN** vidí Otočit, Náhodně, Hotovo a odpočet, tlačítka Začít znovu a Vzít loď zpátky nejsou vidět a ostatní tlačítka zůstala na svých místech

#### Scenario: Před startem
- **WHEN** hráč před startem položí dvě lodě a klepne na Začít znovu
- **THEN** moře je prázdné, na molu jsou zase tři lodě a vidí jen Otočit, Náhodně, Odejít a Hrát

#### Scenario: První loď
- **WHEN** hráč po usednutí položí trojku na [1,1]
- **THEN** objeví se tlačítka Začít znovu a Vzít loď zpátky a výška panelu se nezmění

#### Scenario: Hotovo schová
- **WHEN** hráč s třemi loděmi klepne na Hotovo a soupeř ještě rozmisťuje
- **THEN** tlačítka Začít znovu a Vzít loď zpátky nejsou vidět

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `clear`
- **THEN** server lodě nechá na místě

#### Scenario: Odpočet běží dál
- **WHEN** hráč klepne na Začít znovu, když zbývá 40 sekund
- **THEN** dál zbývá 40 sekund a odpočet neběží od začátku

### Requirement: Vzít loď zpátky
Při rozmísťování a před startem SHALL být tlačítko „Vzít loď zpátky“, které zvedne naposledy položenou loď. MUST být vidět jen tehdy, když leží aspoň jedna loď a hráč neklepl na Hotovo, jinak jeho místo zůstane prázdné. Server MUST úkon odmítnout během souboje, po konci partie a po Hotovo.

#### Scenario: Poslední loď
- **WHEN** hráč položí trojku na [1,1] a dvojku na [5,5] a klepne na Vzít loď zpátky
- **THEN** na moři zůstane jen trojka na [1,1] až [1,3], tlačítko Otočit ukazuje dvojku a Vzít loď zpátky je dál vidět

#### Scenario: Poslední loď zpátky
- **WHEN** na moři leží jen trojka a hráč klepne na Vzít loď zpátky
- **THEN** moře je prázdné a tlačítka Vzít loď zpátky a Začít znovu zmizí

#### Scenario: Po Náhodně
- **WHEN** hráč klepne na Náhodně a pak na Vzít loď zpátky
- **THEN** na moři zůstanou dvě lodě a tlačítko Hotovo je neaktivní

#### Scenario: Podvržený úkon po Hotovo
- **WHEN** hráč klepl na Hotovo a klient přesto pošle úkon `undo`
- **THEN** server lodě nechá na místě

#### Scenario: Během souboje
- **WHEN** během souboje klient pošle úkon `undo`
- **THEN** server lodě nechá na místě

### Requirement: Lodě před startem
Hráč, který sedí u stolu bez rozehrané partie, SHALL hned pokládat, zvedat a přesouvat lodě na svém moři jako při rozmísťování, i Otočit, Náhodně, Vzít loď zpátky a Začít znovu. Odpočet MUST NOT běžet a Hotovo se neukáže. Lodě MUST držet a ověřovat server. Odchodem od stolu se lodě MUST smazat.

#### Scenario: První klepnutí
- **WHEN** hráč si sedne na `Seat1` lehkého stolu, nic nestiskne a klepne na [5,9] svého moře
- **THEN** leží tam loď délky 3 na [5,8] až [5,10], zpráva je „Klepni na své moře a polož loď.“ a žádný odpočet není vidět

#### Scenario: Všechny lodě před startem
- **WHEN** hráč před startem klepne na Náhodně
- **THEN** leží tři lodě, zpráva je „Lodě jsou připravené. Klepni na Hrát.“ a tlačítko Hotovo není

#### Scenario: Podvržená poloha
- **WHEN** klient před startem pošle `place` s řádkem 11 nebo s textem místo čísla
- **THEN** server loď nepoloží a lodě zůstanou beze změny

#### Scenario: Podvržené Hotovo
- **WHEN** klient před startem se třemi loděmi pošle úkon `ready`
- **THEN** partie nevznikne a lodě zůstanou

#### Scenario: Odchod před startem
- **WHEN** hráč před startem položí dvě lodě, odejde a znovu si sedne
- **THEN** jeho moře je prázdné

### Requirement: Start s položenými loděmi
Při založení partie SHALL zůstat lodě, které hráč položil před startem. Kdo má všechny lodě, MUST být hned hotový bez Hotovo. Když jsou hotoví oba, souboj MUST začít hned. Jinak rozmísťování pokračuje s položenými loděmi a odpočtem 90 sekund. Hrát MUST jít i bez položené lodi.

#### Scenario: Všechny lodě proti počítači
- **WHEN** hráč má před startem tři lodě a stiskne Hrát s počítačem
- **THEN** hned začne souboj se stejnými loděmi na stejných místech, bez rozmísťování

#### Scenario: Jedna loď
- **WHEN** hráč má před startem loď na [1,1] až [1,3] a stiskne Hrát s počítačem
- **THEN** začne rozmísťování s odpočtem 90 sekund, loď leží na [1,1] až [1,3] a tlačítko Otočit ukazuje dvojku

#### Scenario: Bez lodí
- **WHEN** hráč nepoložil žádnou loď a stiskne Hrát s počítačem
- **THEN** začne rozmísťování s prázdným mořem a odpočtem 90 sekund jako dřív

#### Scenario: Hrát znovu
- **WHEN** partie skončí a hráč stiskne Hrát znovu
- **THEN** rozmísťování začne s prázdným mořem

### Requirement: Moře soupeře před startem
Klepnutí na moře soupeře před startem SHALL ukázat zprávu „Sem budeš střílet, až začne hra.“ a nic jiného nezmění.

#### Scenario: Klepnutí na moře soupeře
- **WHEN** hráč před startem klepne na [3,4] moře soupeře
- **THEN** uvidí „Sem budeš střílet, až začne hra.“, nic se nezamíří a jeho lodě zůstanou

### Requirement: Přetažení lodě
Při rozmísťování SHALL jít položenou loď chytit myší nebo prstem a přetáhnout po vlastním moři, i po Náhodně. Loď se drží za chycené políčko a nechá si svůj směr, klávesa R nebo klepnutí na Otočit ji během tažení otočí. Puštění na povoleném místě loď přesune, jinde se nic nezmění. Klepnutí bez tažení loď zvedne. Server MUST přesun ověřit a odmítnout po Hotovo.

#### Scenario: Přesun po Náhodně
- **WHEN** po Náhodně leží trojka na [2,2] až [2,4] a hráč ji chytí za [2,3] a pustí na [6,6]
- **THEN** trojka leží na [6,5], [6,6] a [6,7] a ostatní lodě zůstaly na místě

#### Scenario: U kraje
- **WHEN** hráč chytí trojku ležící naležato na [2,2] až [2,4] za [2,2] a pustí ji na [9,10]
- **THEN** trojka leží na [9,8], [9,9] a [9,10]

#### Scenario: Otočení při tažení
- **WHEN** hráč táhne trojku chycenou za [2,3], stiskne R a pustí ji na [6,6]
- **THEN** trojka leží nastojato na [5,6], [6,6] a [7,6] a tlačítko Otočit ukazuje stejný směr jako před tažením

#### Scenario: Zakázané místo
- **WHEN** dvojka leží na [8,1] a [8,2] a hráč táhne trojku chycenou za [2,3] na [7,3]
- **THEN** náhled na [7,2] až [7,4] je červený a po puštění trojka zůstane na [2,2] až [2,4]

#### Scenario: Puštění mimo moře
- **WHEN** hráč táhne loď a pustí ji mimo vlastní moře
- **THEN** loď zůstane na původním místě

#### Scenario: Pořadí pro Vzít loď zpátky
- **WHEN** hráč položí trojku a pak dvojku, přetáhne trojku jinam a klepne na „Vzít loď zpátky“
- **THEN** zvedne se dvojka a trojka zůstane na novém místě

#### Scenario: Po Hotovo
- **WHEN** hráč klepl na Hotovo a klient pošle přesun lodě
- **THEN** server ho odmítne a lodě se nezmění
