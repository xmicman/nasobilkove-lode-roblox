## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Odchod soupeře během souboje
Když během souboje dvou hráčů jeden odejde, SHALL za něj dohrát počítač se stejnými pravidly a prodlevou jako počítačový soupeř. Zbylý hráč MUST vidět „Soupeř odešel. Dohraje za něj počítač.“ a do konce souboje „Za soupeře teď hraje počítač.“ Partie MUST pokračovat ze stejného stavu a výhra se počítá stejně.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč na `Seat2` během souboje odejde a hráč na `Seat1` je na tahu
- **THEN** hráč na `Seat1` vidí „Soupeř odešel. Dohraje za něj počítač.“, vystřelí a počítač za `Seat2` odpoví nejdřív za 4 sekundy

#### Scenario: Po dalším výstřelu
- **WHEN** za odešlého hráče na `Seat2` vystřelil počítač číslo 12 a netrefil
- **THEN** hráč na `Seat1` vidí „Počítač vystřelil číslo 12. Jen voda. Jsi na tahu!“ a pod tím „Za soupeře teď hraje počítač.“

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
