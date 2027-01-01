# prostredi Specification

## Purpose
Okolí hracího stolu: ostrůvek v zátoce, den a noc podle obtížnosti stolu a pohyb hráče po ostrůvku. Na pravidla hry nemá vliv.

## Requirements

### Requirement: Ostrůvek kolem stolu
Server SHALL při startu postavit zátoku se středním ostrůvkem a třemi ostrůvky obtížností spojenými lávkami. Paluby ostrůvků a lávky MUST být v úrovni podlahy stolů. Ručně postavené věci ve `Workspace` MUST NOT změnit ani smazat. Když už tam zátoka nebo ručně postavený stůl je, další nestaví.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** všechny stoly a židle stojí na palubách, kolem je písek a moře a šedá deska není vidět

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je model `Zatoka`
- **THEN** server druhou nevytvoří a stávající nechá beze změny

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly a žádná `Zatoka`
- **THEN** server zátoku nepostaví a stůl i jeho okolí zůstanou beze změny

### Requirement: Klid kolem mřížky
Sedící hráč SHALL mít kolem desky klidné barvy. Barvy okolí MUST mít sytost nanejvýš `WORLD_MAX_SATURATION` (0,65), aby moře na stole zůstalo nejvýraznější. V záběru za soupeřem MUST NOT nic blikat ani se hýbat. Prostředí MUST NOT zakrýt mřížku ani zachytit klepnutí na políčko.

#### Scenario: Pohled z obou stran
- **WHEN** hráč sedí na `Seat1` nebo na `Seat2` a míří na moře soupeře
- **THEN** na obou stranách vidí celou desku, strom ani jeho stín na ni nezasahují a klepnutí na [6,5] zamíří na [6,5]

#### Scenario: Moře na stole nejvýraznější
- **WHEN** hráč sedí u lehkého stolu s modrým mořem ve dne a pak v noci
- **THEN** moře na stole je sytější než voda kolem ostrůvků, písek, dřevo i koruna stromu a jasnější než voda kolem ostrůvků

### Requirement: Den a noc podle stolu
U lehkého a středního stolu SHALL být den, u těžkého noc, podle obtížnosti v pohledu ze serveru. Dokud pohled nepřijde, MUST být den. Během rozehrané partie se den a noc MUST NOT přepnout. Změna MUST platit jen pro hráče, který u stolu sedí, a po jeho odchodu se MUST vždy vrátit den. Přechod trvá nejvýš 2 sekundy. Čísla na mřížce MUST být v noci stejně čitelná jako ve dne.

#### Scenario: Usednutí k těžkému stolu
- **WHEN** se hráč posadí ke stolu a server pošle pohled s obtížností 3
- **THEN** do 2 sekund je noc, svítí 4 lampiony a maják a mřížka je stejně jasná jako ve dne

#### Scenario: Před pohledem ze serveru
- **WHEN** se hráč posadí k těžkému stolu a pohled ze serveru ještě nepřišel
- **THEN** je pořád den

#### Scenario: Změna obtížnosti během partie
- **WHEN** hráč hraje u stolu s obtížností 2 a obtížnost stolu se během souboje změní na 3
- **THEN** zůstane den, noc nastane až s novou partií

#### Scenario: Dva hráči na serveru
- **WHEN** jeden hráč sedí u těžkého stolu a druhý stojí na ostrůvku
- **THEN** první vidí noc a druhý den

#### Scenario: Odchod od těžkého stolu
- **WHEN** hráč klepne na Odejít nebo se mu obnoví postava
- **THEN** do 2 sekund je zase den a lampiony nesvítí

### Requirement: Okolí s méně efekty
S Efekty nastavenými v Nastavení na „méně“ se mraky, lampiony ani světlo majáku MUST NOT hýbat a den a noc se MUST přepnout hned, bez přechodu. Lampiony a maják v noci dál svítí. Volba platí i po odchodu od stolu a příště.

#### Scenario: Těžký stůl s méně efekty
- **WHEN** hráč má Efekty na „méně“ a posadí se k těžkému stolu
- **THEN** noc nastane hned, lampiony a maják svítí, ale světlo majáku se neotáčí a lampiony se nehoupou

#### Scenario: Po odchodu
- **WHEN** hráč s Efekty na „méně“ odejde od stolu a stojí na ostrůvku
- **THEN** je hned den a mraky ani lampiony se nehýbou

#### Scenario: Příští hra
- **WHEN** hráč nastaví Efekty na „méně“ a druhý den se připojí znovu
- **THEN** na ostrůvku se mraky ani lampiony nehýbou hned od připojení

### Requirement: Stůl v noci
Vlastní lodě, vraky, plameny a mlha SHALL být v noci dobře vidět. Mlha MUST NOT oslňovat. Lodě se MUST NOT zesvětlovat vlastními světly, jen celkovým osvětlením noci.

#### Scenario: Lodě a vraky v noci
- **WHEN** hráč u těžkého stolu rozmístí lodě a později mu počítač jednu potopí
- **THEN** vlastní lodě i vrak jsou zřetelně vidět a plameny na zasažených políčkách svítí

#### Scenario: Mlha v noci
- **WHEN** hráč u těžkého stolu rozmísťuje lodě
- **THEN** mlha nad mořem soupeře je vidět, ale nesvítí jasněji než mřížka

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

### Requirement: Teplé barvy zátoky
Dřevo palub a lávek, písek, kmen a koruna stromu a voda kolem ostrůvků SHALL mít teplejší a sytější barvy z jedné palety v `Config.WORLD_COLORS`, laděné k `UiTheme`. Paleta platí jen pro zátoku, kterou staví server. Barvy moře na stole (`SeaTheme`), rozložení, materiály a chování MUST zůstat beze změny. Změna MUST NOT přidat díly, světla, částice ani textury.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** paluby, lávky, písek, strom a voda kolem ostrůvků mají barvy z `Config.WORLD_COLORS` a počet dílů zátoky je stejný jako před změnou

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je model `Zatoka`
- **THEN** server jeho barvy nezmění

#### Scenario: Moře na stole beze změny
- **WHEN** hráč usedne ke stolu s mořem Perleť
- **THEN** moře na stole má stejné barvy jako před změnou

### Requirement: Tabule jednoho stylu
Tabule obtížností, žebříček a cedulky u stolů SHALL mít jeden styl: oranžový dřevěný rám se zaoblenou horní lištou, žluté rohy, modré patky, plochu 173a5c a bílé tučné písmo s obrysem 14182a jako `UiTheme`. Velké tabule MUST mít nahoře kulatý žlutý medailon s ikonou. Text MUST být stejně jasný ve dne i v noci a MUST NOT se lesknout. Nápisy MUST skládat klient z `Texts`, server posílá jen kódy a čísla.

#### Scenario: Den a noc
- **WHEN** hráč usedne k těžkému stolu a v zátoce je noc
- **THEN** nápisy na tabulích mají stejnou bílou barvu jako ve dne

#### Scenario: Angličtina
- **WHEN** hráč s angličtinou přijde k tabuli Lehký
- **THEN** vidí „Easy“ a „× 1“, hráč s češtinou na stejné tabuli „Lehký“ a „× 1“

#### Scenario: Telefon
- **WHEN** hráč na telefonu chodí po zátoce se všemi tabulemi
- **THEN** tabule přidají dohromady nejvýš 200 dílů a 24 SurfaceGui

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je ručně postavená zátoka `Zatoka`
- **THEN** server do ní tabule nestaví a nic v ní nemění
