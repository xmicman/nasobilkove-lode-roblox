# hraci-stul Specification

## Purpose
Hrací stůl ve světě Robloxu: jak si k němu hráč sedne, co na něm vidí a jak na mřížce zamíří na políčko na počítači i na telefonu.

## Requirements

### Requirement: Stůl je vždy k dispozici
Server SHALL při startu zajistit, že ve `Workspace` je stůl `GameTable` se sedadly `Seat1` a `Seat2`. Ručně postavený stůl MUST NOT změnit ani smazat.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** objeví se stůl se dvěma židlemi a dvěma mřížkami 10 × 10

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly
- **THEN** server druhý stůl nevytvoří a stávající nechá beze změny

### Requirement: Usednutí a odchod
Hráč SHALL po usednutí vidět stůl shora a šikmo ze své strany, moře soupeře dál od sebe. Dokud sedí, MUST NOT ho skok zvednout, ať už z mezerníku, nebo z tlačítka skoku na telefonu. Od stolu SHALL odejít tlačítkem Odejít. Během rozmísťování a souboje se Odejít MUST nejdřív zeptat „Opravdu odejít? Partie skončí.“, jindy odejde hned. Po odchodu od stolu se MUST vrátit běžná kamera, pohyb i skok.

#### Scenario: Oba konce stolu
- **WHEN** si hráč sedne na `Seat1` nebo na `Seat2`
- **THEN** kamera do jedné sekundy najede na jeho stranu a čísla na okrajích mřížky vidí správně otočená

#### Scenario: Skok u stolu
- **WHEN** hráč sedí u stolu a stiskne mezerník nebo klepne na tlačítko skoku
- **THEN** zůstane sedět, partie pokračuje a na telefonu se tlačítko skoku neukazuje

#### Scenario: Odchod
- **WHEN** hráč před začátkem partie nebo po jejím konci klepne na Odejít
- **THEN** sedadlo se uvolní a hráč má zase běžnou kameru, pohyb i skok

#### Scenario: Odchod během partie
- **WHEN** hráč během rozmísťování nebo souboje klepne na Odejít
- **THEN** uvidí „Opravdu odejít? Partie skončí.“ s volbami Odejít a Zůstat, a od stolu vstane až po potvrzení

#### Scenario: Rozmyslel si to
- **WHEN** hráč v otázce „Opravdu odejít? Partie skončí.“ zvolí Zůstat
- **THEN** otázka zmizí, hráč sedí dál a partie pokračuje beze změny

#### Scenario: Obnovení postavy a odpojení
- **WHEN** se hráči u stolu obnoví postava nebo se odpojí a znovu připojí
- **THEN** sedadlo je volné a nová postava může normálně skákat

### Requirement: Míření na políčko
Klepnutí na políčko v moři soupeře SHALL zamířit, druhé klepnutí na totéž políčko míření zruší. Pruhy vedou od čísla na okraji jen k políčku. Co se při míření ukáže navíc, určuje obtížnost stolu.

#### Scenario: Zamíření na 6 × 5
- **WHEN** hráč klepne na políčko v 6. řádku a 5. sloupci
- **THEN** zvýrazní se řádek 6 po 5. sloupec a sloupec 5 po 6. řádek a ukáže se 6 × 5 = ? a pod ním 5 × 6 = ?

#### Scenario: Čtvercové číslo
- **WHEN** hráč zamíří na políčko [6,6]
- **THEN** příklad 6 × 6 = ? se ukáže jen jednou

#### Scenario: Míří jen ten, kdo sedí
- **WHEN** na mřížku klepne hráč, který u stolu nesedí
- **THEN** nic se nezvýrazní

### Requirement: Plochá mřížka na telefonu
Na dotykovém zařízení SHALL hra po usednutí ukázat plochou mřížku přes obrazovku, pokud hráč nepřepnul na standardní pohled. Tento kompaktní pohled MUST být výchozí. Na šířku je mřížka vlevo přes celou výšku a ovládání vpravo, na výšku je mřížka nahoře a ovládání pod ní.

#### Scenario: Telefon na šířku
- **WHEN** hráč drží telefon na šířku s plochou 667 × 331 bodů
- **THEN** celá mřížka je vidět bez posouvání a políčko má aspoň 26 × 26 bodů

#### Scenario: Otočení telefonu
- **WHEN** hráč s namířeným políčkem otočí telefon
- **THEN** rozložení se přizpůsobí a zamířené políčko zůstane

### Requirement: Přepínač pohledu na telefonu
Na dotykovém zařízení SHALL tlačítko v panelu přepínat mezi kompaktním a standardním pohledem. Ve standardním pohledu se plochá mřížka neukazuje a hráč míří i rozmisťuje lodě klepnutím na 3D stůl, panel MUST zůstat rozvržený pro telefon. Zvolený pohled MUST platit, dokud hráč hru nezavře, i po odchodu od stolu. Na počítači se tlačítko MUST NOT ukazovat.

#### Scenario: Přepnutí na 3D stůl
- **WHEN** hráč na telefonu s namířeným políčkem [6,5] klepne na tlačítko 3D stůl
- **THEN** plochá mřížka zmizí, na 3D stole zůstane zamířené [6,5], panel ukazuje 6 × 5 = ? a 5 × 6 = ? a tlačítko teď nabízí Mřížka

#### Scenario: Míření na 3D stole
- **WHEN** hráč ve standardním pohledu klepne na 3D stole na políčko ve 4. řádku a 7. sloupci moře soupeře
- **THEN** zamíří na [4,7] a ukáže se 4 × 7 = ?

#### Scenario: Rozmísťování na 3D stole
- **WHEN** hráč ve standardním pohledu při rozmísťování klepne na 3D stole na políčko [2,3] svého moře
- **THEN** položí tam loď stejně jako na ploché mřížce

#### Scenario: Pohled zůstane
- **WHEN** hráč přepne na 3D stůl, klepne na Odejít a znovu si sedne
- **THEN** hra je hned ve standardním pohledu bez ploché mřížky

#### Scenario: Počítač
- **WHEN** hráč sedí u stolu na počítači s oknem 1280 × 720 bodů
- **THEN** tlačítko pro přepnutí pohledu se neukazuje

### Requirement: Obtížnost stolu
Každý stůl SHALL mít obtížnost lehký, střední nebo těžký, která platí pro oba hráče u stolu. Bez nastavení MUST být stůl lehký. Hráč u stolu vidí, jakou má stůl obtížnost.

#### Scenario: Výchozí stůl
- **WHEN** se hráč posadí ke stolu bez nastavené obtížnosti
- **THEN** vidí nápis Lehký stůl a nápovědu lehkého stolu

### Requirement: Nápověda podle obtížnosti
Lehký stůl SHALL ukázat hodnotu na každém nezasaženém políčku moře soupeře. Při míření MUST rozsvítit všechna políčka se stejným číslem, obtáhnout obdélník od rohu k zamířenému políčku a vysvětlit číslo opakovaným součtem s výsledkem. Střední stůl MUST výsledek a hodnoty políček skrýt, ale ukázat opakovaný součet, mezisoučty a souseda. Těžký stůl MUST ukázat jen příklad.

#### Scenario: Lehký stůl
- **WHEN** hráč na lehkém stole zamíří na [4,6]
- **THEN** svítí [3,8], [4,6], [6,4] a [8,3], obtažený je obdélník 4 × 6 a nápověda ukáže „Proč je tu 24?“, „4 řady po 6“ a „6 + 6 + 6 + 6 = 24“

#### Scenario: Číslo, které je v tabulce jednou
- **WHEN** hráč na lehkém stole zamíří na [7,7]
- **THEN** svítí jen [7,7]

#### Scenario: Střední stůl
- **WHEN** hráč na středním stole zamíří na [6,5]
- **THEN** ukáže se 6 × 5 = ?, nápověda 6 řad po 5 a 5 + 5 + 5 + 5 + 5 + 5 a v pruhu mezisoučty 5, 10, 15, 20, 25

#### Scenario: Soused
- **WHEN** hráč na středním stole už zasáhl [4,6] a zamíří na [4,7]
- **THEN** nápověda ukáže „od souseda 24: 24 + 4“

#### Scenario: Těžký stůl
- **WHEN** hráč na těžkém stole zamíří na [6,5]
- **THEN** ukáže se jen 6 × 5 = ? a 5 × 6 = ? bez součtu, mezisoučtů a hodnot políček

### Requirement: Moře jako vodní mřížka
Obě desky SHALL ukazovat vodní mřížku 10 × 10 s tenkými linkami a čísly na okrajích. Barva políčka MUST označovat jen jeho stav nebo nápovědu podle obtížnosti stolu, nikdy řádek nebo sloupec. Každý stav se MUST lišit i tvarem nebo obsahem, nejen barvou.

#### Scenario: Nová partie
- **WHEN** hráč na středním nebo těžkém stole začne partii a ještě nikdo nevystřelil
- **THEN** všechna políčka moře soupeře mají stejný vzhled hladiny, liší se jen případnou hodnotou

#### Scenario: Voda a zásah
- **WHEN** hráč vystřelí 24 a trefí jen [4,6]
- **THEN** [4,6] je vyplněné červeně s číslem 24 a [3,8], [6,4] a [8,3] jsou tmavá se dvěma kruhy a bez čísla

#### Scenario: Míření
- **WHEN** hráč na středním stole zamíří na [6,5]
- **THEN** cíl je žlutý s otazníkem, mezisoučty světlé s číslem a políčka mimo obdélník ztlumená

#### Scenario: Křížky při rozmísťování
- **WHEN** leží loď na [5,5] a [5,6] a hráč má ještě co položit
- **THEN** políčka [4,4] až [6,7] kromě lodě jsou ztlumená a mají křížek

### Requirement: Podoba moře podle stolu
Lehký a střední stůl SHALL mít živé moře, těžký stůl radar. Oba hráči u stolu MUST vidět stejnou podobu. Na radaru MUST být lodě obtažené svítivou linkou, aby na tmavém pozadí nezanikly.

#### Scenario: Těžký stůl
- **WHEN** se hráč posadí ke stolu s obtížností těžký
- **THEN** obě desky jsou tmavé se svítivou mřížkou a jeho lodě mají svítivý obrys

#### Scenario: Změna stolu
- **WHEN** hráč odejde od těžkého stolu a posadí se k lehkému
- **THEN** vidí živé moře

### Requirement: Vrak potopené lodě
Potopená loď SHALL zůstat na mřížce jako nakloněný vrak na tmavě červených políčkách, a to na mořích obou hráčů. Vrak ani jeho políčka MUST NOT ukazovat čísla, aby loď nezakrývaly. Klient ji MUST vykreslit jen z údajů o potopení, které mu server poslal.

#### Scenario: Potopení soupeřovy lodě
- **WHEN** hráč zasáhne [9,7] a pak [10,7] a tím potopí loď délky 2
- **THEN** na [9,7] a [10,7] leží vrak bez čísel 63 a 70 a ostatní lodě soupeře dál vidět nejsou

### Requirement: Stejné moře na telefonu
Plochá mřížka SHALL používat stejné barvy a stejná označení stavů jako 3D stůl.

#### Scenario: Přepnutí pohledu
- **WHEN** hráč na telefonu vystřelí a obrazovka přejde z ploché mřížky na 3D stůl
- **THEN** voda, zásah a potopená loď vypadají na obou stejně

### Requirement: Dosah čísla na lehkém stole
Lehký stůl SHALL během souboje rozlišit políčka moře soupeře podle toho, na kolika místech může jejich číslo ještě trefit loď: čím víc, tím světlejší voda a větší číslo. Už zakrytá políčka a okolí potopených lodí se MUST NOT započítat.

#### Scenario: Začátek souboje
- **WHEN** začne souboj a nikdo ještě nevystřelil
- **THEN** políčka s 24 jsou nejsvětlejší, s 36 o stupeň tmavší, s 48 ještě tmavší a [7,7] nemá zesvětlení

#### Scenario: Okolí potopené lodě
- **WHEN** je potopená loď na [9,7] a [10,7]
- **THEN** políčka [8,6], [8,7], [8,8], [9,6], [9,8], [10,6] a [10,8] nemají zesvětlení

### Requirement: Kam střílet po zásahu
Když hráč na lehkém stole zasáhl loď, která ještě není potopená, hra SHALL místo zesvětlení zvýraznit políčka, kde může loď pokračovat. Pro každou takovou loď zvlášť MUST zvýraznit sousedy zásahu, při dvou zásazích v řadě jen její konce. Po potopení poslední zasažené lodi MUST zesvětlení vrátit.

#### Scenario: Jeden zásah
- **WHEN** hráč číslem 24 zasáhl jen [6,4]
- **THEN** zvýrazněná jsou [5,4], [7,4], [6,3] a [6,5]

#### Scenario: Dva zásahy v řadě
- **WHEN** hráč zasáhl [6,4] a [6,5] a loď není potopená
- **THEN** zvýrazněná jsou jen [6,3] a [6,6]

#### Scenario: Dvě zasažené lodě
- **WHEN** hráč zasáhl [6,4] a [6,5] jedné lodi a [9,9] jiné lodi a žádná z nich není potopená
- **THEN** zvýrazněná jsou [6,3] a [6,6] a k tomu [8,9], [10,9], [9,8] a [9,10]

#### Scenario: Po potopení
- **WHEN** hráč loď potopí a žádná jiná zasažená loď nezbývá
- **THEN** zvýraznění zmizí a vrátí se zesvětlení podle dosahu

### Requirement: Let střel
Po každém výstřelu hráče i soupeře SHALL z kraje stolu u střílejícího vyletět jedna střela na každé políčko čísla a obloukem doletět za 1 sekundu, za sebou se stopou kouře. Číslo s jedním nebo dvěma políčky MUST střílet raketou, číslo se třemi a více políčky super-bombou. Kamera MUST během letu i dopadu ukazovat moře, kam se střílí, a zůstat na něm ještě 1 sekundu po konci efektu. Po konci partie MUST kamera zůstat na moři, kam padl poslední výstřel.

#### Scenario: Raketa
- **WHEN** hráč vystřelí 49
- **THEN** z jeho kraje stolu vyletí jedna raketa a za 1 sekundu dopadne na [7,7] v moři soupeře

#### Scenario: Super-bomba
- **WHEN** hráč vystřelí 24
- **THEN** vyletí čtyři super-bomby, na [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Výstřel soupeře
- **WHEN** počítač vystřelí 12 a tah přejde na hráče
- **THEN** střely letí z kraje stolu u počítače na vlastní moře hráče a kamera ukazuje vlastní moře ještě 1 sekundu po konci efektu, teprve pak se přesune na moře soupeře

#### Scenario: Prohra
- **WHEN** počítač vystřelí 72 a potopí hráči poslední loď
- **THEN** kamera po konci efektu zůstane na vlastním moři hráče s potopenou lodí a nepřesune se na moře soupeře

### Requirement: Pořadí dopadů
Políčka a × b, kde a je nejvýš b, SHALL dopadnout 1 sekundu po výstřelu, zrcadlová políčka b × a o 0,4 sekundy později. U čísla se dvěma dvojicemi MUST druhá dvojice dopadnout o 0,2 sekundy později než první. Políčko na úhlopříčce, třeba [6,6], MUST mít jen jeden dopad.

#### Scenario: Číslo se dvěma dvojicemi
- **WHEN** hráč vystřelí 24
- **THEN** [3,8] dopadne v čase 1,0 s, [4,6] v 1,2 s, [8,3] v 1,4 s a [6,4] v 1,6 s

#### Scenario: Druhá mocnina
- **WHEN** hráč vystřelí 36
- **THEN** [4,9] dopadne v 1,0 s, [6,6] v 1,2 s a [9,4] v 1,4 s

### Requirement: Podoba dopadu
Dopad do vody SHALL ukázat sloupec vody a dva rozbíhající se kruhy, pak políčko ztmavne. Zásah SHALL ukázat výbuch z úlomků a jisker a otřást kamerou na 0,2 sekundy. Na zasaženém políčku MUST hořet malé plameny, dokud se loď nepotopí. Potopená loď se MUST naklonit, kouřit a klesnout do polohy vraku. Při dopadu super-bomby SHALL se nad stolem na chvíli ukázat nápis „Super-bomba!“.

#### Scenario: Zásah a plameny
- **WHEN** hráč vystřelí 24 a soupeř má loď na [4,6] a [4,7]
- **THEN** na [4,6] je v 1,2 s výbuch a otřes kamery, pak tam hoří plameny, a [3,8], [6,4] a [8,3] ukážou vodu

#### Scenario: Potopení
- **WHEN** hráč potom vystřelí 28 a trefí [4,7]
- **THEN** plameny na [4,6] zhasnou a loď se nakloní, kouří a klesne do polohy vraku

#### Scenario: Nápis Super-bomba
- **WHEN** počítač vystřelí 12
- **THEN** při dopadu se nad stolem ukáže „Super-bomba!“ a ve zprávě s výsledkem není

#### Scenario: Plameny po návratu ke stolu
- **WHEN** hráč s nepotopenou zasaženou lodí soupeře na [4,6] odejde a znovu si sedne
- **THEN** na [4,6] hoří plameny bez nového letu a výbuchu
