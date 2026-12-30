# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Výsledek až po dopadu
Během letu SHALL hra ukazovat moře ve stavu před výstřelem. Každé políčko MUST změnit vzhled až při svém dopadu a zpráva s výsledkem se MUST ukázat nejpozději 2,2 sekundy po výstřelu. Když během efektu přijde další stav ze serveru, efekt se MUST přeskočit a ukázat nejnovější stav. Na telefonu v kompaktním pohledu se během letu SHALL ukázat 3D stůl a po dopadu vrátit plochá mřížka.

#### Scenario: Políčka se mění postupně
- **WHEN** hráč vystřelí 24 a 1,1 sekundy po výstřelu se podívá na moře soupeře
- **THEN** [3,8] už ukazuje vodu, [4,6], [6,4] a [8,3] ještě vypadají jako před výstřelem a zpráva s výsledkem ještě není vidět

#### Scenario: Zpráva po dopadu
- **WHEN** hráč vystřelí 24
- **THEN** nejpozději za 2,2 sekundy uvidí „Vystřelil jsi 24 = 3 × 8 = 4 × 6.“ s výsledkem

#### Scenario: Přeskočení efektu
- **WHEN** střely hráče ještě letí a ze serveru už přijde stav s dalším výstřelem počítače
- **THEN** střely hráče zmizí, moře hned ukáže výsledek hráčova výstřelu a efekt pokračuje výstřelem počítače

#### Scenario: Telefon v kompaktním pohledu
- **WHEN** hráč na telefonu s plochou mřížkou vystřelí 24
- **THEN** během letu je vidět 3D stůl a nejpozději za 2,2 sekundy se vrátí plochá mřížka
