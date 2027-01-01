# hraci-stul Specification

## Purpose
Hrací stůl ve světě Robloxu: jak si k němu hráč sedne, co na něm vidí a jak na mřížce zamíří na políčko na počítači i na telefonu.

## Requirements

### Requirement: Stůl je vždy k dispozici
Server SHALL při startu zajistit stoly ve `Workspace`. Když tam žádný stůl není, MUST postavit 7 stolů podle rozložení zátoky, každý se sedadly `Seat1` a `Seat2` a s obtížností v atributu `Level`. Ručně postavený stůl `GameTable` MUST NOT změnit ani smazat a další stoly k němu nestaví.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** objeví se 7 stolů, každý se dvěma židlemi a dvěma mřížkami 10 × 10

#### Scenario: Ručně postavený stůl
- **WHEN** ve `Workspace` už je `GameTable` s oběma sedadly
- **THEN** server žádný další stůl nevytvoří a stávající nechá beze změny

#### Scenario: Dva stoly zároveň
- **WHEN** u jednoho lehkého stolu hrají dva hráči a u druhého lehkého stolu hraje třetí hráč s počítačem
- **THEN** obě partie běží samostatně a každý hráč vidí jen svou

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
Na dotykovém zařízení SHALL volba Zobrazení v okně Nastavení přepínat mezi Mřížka (kompaktní pohled) a 3D stůl (standardní pohled). Ve standardním pohledu se plochá mřížka neukazuje a hráč míří i rozmisťuje lodě klepnutím na 3D stůl, panel MUST zůstat rozvržený pro telefon. Zvolený pohled se MUST uložit a platit i po odchodu od stolu a příště. Na počítači se volba MUST NOT ukazovat.

#### Scenario: Přepnutí na 3D stůl
- **WHEN** hráč na telefonu s namířeným políčkem [6,5] otevře Nastavení a zvolí 3D stůl
- **THEN** plochá mřížka zmizí, na 3D stole zůstane zamířené [6,5], panel ukazuje 6 × 5 = ? a 5 × 6 = ? a volba ukazuje 3D stůl

#### Scenario: Míření na 3D stole
- **WHEN** hráč ve standardním pohledu klepne na 3D stole na políčko ve 4. řádku a 7. sloupci moře soupeře
- **THEN** zamíří na [4,7] a ukáže se 4 × 7 = ?

#### Scenario: Rozmísťování na 3D stole
- **WHEN** hráč ve standardním pohledu při rozmísťování klepne na 3D stole na políčko [2,3] svého moře
- **THEN** položí tam loď stejně jako na ploché mřížce

#### Scenario: Pohled zůstane
- **WHEN** hráč zvolí 3D stůl, odejde ze hry a druhý den se vrátí a sedne si
- **THEN** hra je hned ve standardním pohledu bez ploché mřížky

#### Scenario: Počítač
- **WHEN** hráč sedí u stolu na počítači s oknem 1280 × 720 bodů
- **THEN** na hrací ploše ani v Nastavení není volba pohledu

### Requirement: Obtížnost stolu
Každý stůl SHALL mít obtížnost lehký, střední nebo těžký, která platí pro oba hráče u stolu. Bez nastavení MUST být stůl lehký. Obtížnost hráč pozná podle ostrůvku, na kterém stůl stojí, a podle nápovědy. Nápis s obtížností se u stolu MUST NOT ukazovat, aby na telefonu zbylo víc místa na moře.

#### Scenario: Výchozí stůl
- **WHEN** se hráč posadí ke stolu bez nastavené obtížnosti
- **THEN** vidí nápovědu lehkého stolu a vedle Odejít jen tlačítko Nastavení, bez nápisu Lehký stůl

#### Scenario: Mřížka na telefonu na výšku
- **WHEN** hráč na telefonu 375 × 667 bodů rozmisťuje lodě
- **THEN** plochá mřížka je široká skoro jako obrazovka a mezi ní a zprávou není prázdné místo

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
Lehký a střední stůl SHALL mít živé moře v barvě, kterou si hráč zvolil, bez koupené barvy modré. Těžký stůl SHALL mít radar. Oba hráči u stolu MUST vidět stejnou podobu, živé moře, nebo radar, barvu živého moře ale každý svou. Na radaru MUST být lodě obtažené svítivou linkou, aby na tmavém pozadí nezanikly.

#### Scenario: Těžký stůl
- **WHEN** se hráč posadí ke stolu s obtížností těžký
- **THEN** obě desky jsou tmavé se svítivou mřížkou a jeho lodě mají svítivý obrys

#### Scenario: Změna stolu
- **WHEN** hráč odejde od těžkého stolu a posadí se k lehkému
- **THEN** vidí živé moře

#### Scenario: Zvolená barva
- **WHEN** hráč se zvoleným Korálovým útesem sedne k lehkému stolu
- **THEN** obě jeho desky na 3D stole i na ploché mřížce mají vodu Korálového útesu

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

### Requirement: Záblesk na úhlopříčce
Políčko na úhlopříčce SHALL se při svém dopadu krátce zablesknout. Přes mřížku MUST NOT běžet žádná čára zrcadla, výstřel ukazují jen střely a jejich dopady.

#### Scenario: Druhá mocnina
- **WHEN** hráč vystřelí 36
- **THEN** políčko [6,6] se při dopadu v 1,2 s zableskne a [4,9] a [9,4] ukážou jen svůj dopad

#### Scenario: Číslo mimo úhlopříčku
- **WHEN** hráč vystřelí 24
- **THEN** žádné políčko se nezableskne a přes mřížku neběží žádná čára

### Requirement: Mlha nad mořem soupeře
Při rozmísťování SHALL moře soupeře zakrývat mlha. Na začátku souboje se MUST rozestoupit do stran a za 1,2 sekundy zmizet. Když si hráč sedne ke stolu s partií, která už je v souboji, mlha MUST NOT být vidět.

#### Scenario: Rozmísťování
- **WHEN** hráč klepne na Začít a rozmísťuje lodě
- **THEN** nad mořem soupeře je mlha a jeho moře není vidět

#### Scenario: Začátek souboje
- **WHEN** hráč klepne na Hotovo a začne souboj
- **THEN** mlha se rozestoupí do stran a 1,2 sekundy po začátku souboje už není vidět

#### Scenario: Návrat během souboje
- **WHEN** hráč během souboje odejde a znovu si sedne
- **THEN** moře soupeře je vidět bez mlhy

### Requirement: Zvuky výstřelu
Výstřel SHALL mít zvuk odpalu, každý dopad do vody šplouchnutí a každý zásah výbuch, vždy v okamžiku dopadu svého políčka. Super-bomba MUST mít hlubší šplouchnutí a silnější výbuch než raketa a při nápisu „Super-bomba!“ krátkou fanfáru. Potopení lodi MUST zaznít s posledním dopadem výstřelu.

#### Scenario: Zvuky čísla 24
- **WHEN** hráč vystřelí 24 a soupeř má loď jen na [4,6]
- **THEN** v 0 s zazní odpal super-bomby, v 1,0 s velké šplouchnutí a fanfára, v 1,2 s silný výbuch a v 1,4 a 1,6 s velké šplouchnutí

#### Scenario: Potopení
- **WHEN** hráč vystřelí 28 a potopí loď na [4,6] a [4,7]
- **THEN** výbuch na [4,7] zazní v 1,0 s a zvuk potopení v čase posledního dopadu 28, tedy 1,4 s

### Requirement: Zvuky mimo výstřel
Hra SHALL přehrát jemné ťuknutí při klepnutí na políčko při míření i rozmísťování, neutrální tón u neplatného výstřelu, houkačku na začátku souboje a znělku při výhře i prohře. Tón neplatného výstřelu MUST NOT znít jako chyba a znělka prohry MUST být klidná, ne smutná.

#### Scenario: Neplatný výstřel
- **WHEN** hráč na lehkém stole zamíří na 24, které už vystřelil, a klepne na Vystřelit
- **THEN** zazní neutrální tón a ukáže se „24 už jsi zkusil, vyber jiné číslo.“

#### Scenario: Konec partie
- **WHEN** hráč potopí poslední loď počítače
- **THEN** po zvuku potopení zazní veselá znělka, při prohře místo ní klidná znělka

### Requirement: Přehrávání zvuků
Stejný zvuk SHALL hrát najednou nejvýš dvakrát. Zvuky MUST slyšet jen hráč u stolu. Zvuk bez nastaveného souboru se MUST přeskočit bez chyby.

#### Scenario: Nejvýš dva stejné
- **WHEN** při čísle se čtyřmi dopady do vody hrají ještě dvě šplouchnutí a přijde čas třetího
- **THEN** třetí šplouchnutí se přeskočí

#### Scenario: Chybějící zvuk
- **WHEN** zvuk houkačky ještě nemá nastavený soubor a začne souboj
- **THEN** houkačka se nepřehraje, nic nespadne a ostatní zvuky hrají

### Requirement: Moře na prázdném stole
Stůl, u kterého hráč nesedí, SHALL mít na obou deskách prázdné moře v podobě toho stolu: živé moře na lehkém a středním, radar na těžkém. Na prázdném moři MUST NOT být lodě, značky výstřelů ani čísla na políčkách, ani když u stolu hrají jiní hráči. Okraj s čísly 1 až 10 SHALL zůstat.

#### Scenario: Nikdo nesedí
- **WHEN** hráč přijde k lehkému stolu, u kterého nikdo nesedí
- **THEN** obě desky ukazují vodní mřížku 10 × 10 s čísly 1 až 10 na okrajích a žádná bílá plocha není vidět

#### Scenario: U stolu hrají jiní
- **WHEN** u stolu hrají dva jiní hráči a jeden už trefil [4,6]
- **THEN** hráč stojící vedle vidí na obou deskách jen prázdné moře bez zásahu a bez lodí

#### Scenario: Usednutí a odchod
- **WHEN** hráč usedne na `Seat1`, zahraje si a pak odejde
- **THEN** při sezení vidí svou partii a po odchodu zase prázdné moře

### Requirement: Efekty a zvuky na všech zařízeních
Výbuch, plameny, kouř a zvuky SHALL vypadat a znít stejně v aplikaci na počítači, na telefonu i ve webové verzi Robloxu. Hra MUST brát jejich textury a zvuky jen z obsahu nahraného na Roblox, ne ze souborů nainstalované aplikace.

#### Scenario: Zásah ve webové verzi
- **WHEN** hráč ve webové verzi vystřelí 24 a trefí loď na [4,6]
- **THEN** na [4,6] je vidět výbuch s jiskrami a pak tam hoří plameny jako v aplikaci

#### Scenario: Potopení ve webové verzi
- **WHEN** hráč ve webové verzi potopí loď na [9,7] a [10,7]
- **THEN** vrak kouří a ozve se zvuk výbuchu

### Requirement: Pohled na vlastní moře
V souboji na vlastním tahu SHALL být v panelu tlačítko „Moje moře“, na telefonu i na počítači. Po klepnutí se MUST ukázat vlastní moře: v kompaktním pohledu telefonu na ploché mřížce, jinak kamerou na 3D stole. Tlačítko se MUST změnit na „Zpět na střelbu“. Vidět MUST být vlastní lodě, zásahy, vraky, voda a zvýrazněný poslední výstřel soupeře. Během letu střel a mimo vlastní tah se tlačítko MUST NOT ukazovat.

#### Scenario: Prohlížení na telefonu
- **WHEN** hráč v kompaktním pohledu telefonu je na tahu, zamíří na [6,5] a klepne na „Moje moře“
- **THEN** plochá mřížka ukáže jeho moře s loděmi, panel nabízí „Zpět na střelbu“ a tlačítko výstřelu ani klávesnice nejsou vidět

#### Scenario: Prohlížení na počítači
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů je na tahu a klikne na „Moje moře“
- **THEN** kamera do 1 sekundy přejede na jeho moře a tlačítko se změní na „Zpět na střelbu“

#### Scenario: Co je vidět
- **WHEN** soupeř předtím vystřelil 12 a zasáhl loď hráče na [3,4] a hráč klepne na „Moje moře“
- **THEN** na [3,4] je zásah, políčka čísla 12 jsou zvýrazněná fialově a lodě hráče jsou vidět

### Requirement: Prohlížení vlastního moře je jen dívání
Při prohlížení vlastního moře MUST NOT klepnutí na vlastní moře mířit, střílet ani pokládat loď. Tlačítko výstřelu ani klávesnice se MUST NOT ukazovat a klávesy čísel a Enter MUST NOT nic dělat. Po návratu MUST zůstat zamířené políčko i rozepsané číslo.

#### Scenario: Klepnutí při prohlížení
- **WHEN** hráč při prohlížení klepne na políčko [2,3] svého moře nebo stiskne 2, 4 a Enter
- **THEN** nic se nezamíří, nevystřelí ani nepoloží a tah má dál

#### Scenario: Návrat ke střelbě
- **WHEN** hráč zamíří na [6,5], napíše 3, klepne na „Moje moře“ a pak na „Zpět na střelbu“
- **THEN** je zase vidět moře soupeře se zamířeným [6,5] a tlačítko „Vystřelit 3“

### Requirement: Konec prohlížení vlastního moře
Po 10 sekundách prohlížení se MUST hra sama vrátit na střelbu, stejně jako po klepnutí na „Zpět na střelbu“. Prohlížení se MUST vypnout i tehdy, když tah nebo partie skončí, takže každý nový tah začíná mořem soupeře. Limit na tah MUST běžet beze změny.

#### Scenario: Návrat po 10 sekundách
- **WHEN** hráč zamíří na [6,5], klepne na „Moje moře“ a 10 sekund nic neudělá
- **THEN** kamera i panel se vrátí na střelbu se zamířeným [6,5] a tlačítkem „Moje moře“, po 9,9 sekundy ještě prohlíží

#### Scenario: Limit na tah při prohlížení
- **WHEN** hráč v partii dvou hráčů klepne na „Moje moře“ 55 sekund od začátku tahu
- **THEN** v 60. sekundě uvidí „Jsi na tahu. Vyber políčko a vystřel.“ bez odpočtu a v 65. sekundě je zpět na střelbě

#### Scenario: Další tah
- **WHEN** hráč prohlíží své moře, tah propadne a soupeř vystřelí
- **THEN** na začátku dalšího tahu hráč vidí moře soupeře a tlačítko „Moje moře“

#### Scenario: Mimo vlastní tah
- **WHEN** střílí soupeř nebo letí střela hráče
- **THEN** tlačítko „Moje moře“ se neukazuje

### Requirement: Tlačítko a okno Nastavení
Vpravo nahoře u pravého okraje SHALL být čtvercové šedé tlačítko s ozubeným kolem bez nápisu, u stolu i mimo stůl na stejném místě, aspoň 44 × 44 bodů. Otevře okno „Nastavení“ s volbami Jazyk, Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned. Okno zavře křížek i klepnutí mimo ně a MUST NOT propustit klepnutí ani klávesy do hry, zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

#### Scenario: Otevření u stolu
- **WHEN** hráč s namířeným [6,5] a rozepsaným číslem 3 klepne na tlačítko s ozubeným kolem
- **THEN** otevře se okno „Nastavení“ s Jazyk, Efekty a na telefonu Zobrazení, panel dál ukazuje 6 × 5 = ? a tlačítko „Vystřelit 3“

#### Scenario: Klepnutí mimo okno
- **WHEN** hráč s otevřeným oknem klepne mimo okno na políčko [2,2] moře soupeře
- **THEN** okno se zavře, zamířené zůstane [6,5] a číslo 3

#### Scenario: Změna bez potvrzení
- **WHEN** hráč v okně zvolí Efekty „méně“ a zavře okno křížkem
- **THEN** méně efektů platí hned po klepnutí a volba ukazuje „méně“

#### Scenario: Klávesa s otevřeným oknem
- **WHEN** hráč na počítači s otevřeným oknem stiskne 7
- **THEN** rozepsané číslo se nezmění

#### Scenario: Mimo stůl
- **WHEN** hráč stojí na ostrůvku a nesedí u stolu
- **THEN** vlevo nahoře vidí Album a mince, vpravo nahoře šedé tlačítko s ozubeným kolem

#### Scenario: U stolu v rohu
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů usedne ke stolu
- **THEN** tlačítko s ozubeným kolem zůstane na stejném místě v pravém horním rohu, 44 × 44 bodů, bez nápisu, a seznam hráčů je skrytý

#### Scenario: Mimo stůl bez seznamu hráčů
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na ostrůvku a seznam hráčů je zavřený
- **THEN** tlačítko s ozubeným kolem je u pravého okraje, ne uprostřed horního okraje

#### Scenario: Mimo stůl se seznamem hráčů
- **WHEN** hráč na počítači stojí na ostrůvku a seznam hráčů je otevřený
- **THEN** seznam hráčů tlačítko nepřekrývá a tlačítko nepřekrývá seznam

#### Scenario: Počítač
- **WHEN** hráč otevře Nastavení na počítači s oknem 1280 × 720 bodů
- **THEN** okno má Jazyk a Efekty, bez Zobrazení

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů otevře Nastavení
- **THEN** celé okno je vidět i s křížkem a všechna tlačítka mají aspoň 44 × 44 bodů

#### Scenario: Telefon na šířku se všemi volbami
- **WHEN** hráč na telefonu 667 × 331 bodů při rozmísťování otevře Nastavení
- **THEN** celé okno je vidět i s křížkem, řádky Jazyk, Efekty, Zobrazení a odpočtem, a všechna tlačítka mají aspoň 44 × 44 bodů

### Requirement: Limity s otevřeným nastavením
S otevřeným oknem Nastavení SHALL běžet odpočet rozmísťování i limit na tah dál. Okno MUST samo ukazovat zbývající čas rozmísťování a upozornění na tah, když je hráč na tahu a upozornění dostal. Odpočet tahu při souboji se MUST NOT ukazovat ani v okně.

#### Scenario: Rozmísťování
- **WHEN** hráč při rozmísťování se 40 sekundami do konce otevře Nastavení
- **THEN** okno ukazuje „Zbývá 40 s“ a čas dál ubíhá

#### Scenario: Upozornění na tah
- **WHEN** hráč v partii dvou hráčů má otevřené Nastavení a je na tahu 60 sekund
- **THEN** okno ukazuje „Jsi na tahu. Vyber políčko a vystřel.“ a po dalších 60 sekundách tah propadne

### Requirement: Volba Efekty
Volba Efekty (vše/méně) SHALL být jen v okně Nastavení a MUST ukazovat, co platí teď. Efekty „méně“ MUST vynechat let střel, otřes kamery, záblesky a mlhu a nechat jen změnu políček, zvuky dál hrají. Volba se MUST uložit a platit i po odchodu od stolu a příště. Hra MUST NOT mít vlastní přepínač zvuku, hlasitost řídí nabídka Robloxu.

#### Scenario: Méně efektů
- **WHEN** hráč v Nastavení přepne Efekty na „méně“ a vystřelí 24 do moře s lodí na [4,6]
- **THEN** nevyletí žádné střely, kamera se neotřese, [4,6] hned ukazuje zásah a ostatní tři políčka vodu a ozve se výbuch a šplouchnutí

#### Scenario: Volba zůstane
- **WHEN** hráč nastaví Efekty na „méně“, odejde ze hry a připojí se znovu na jiný server
- **THEN** Efekty jsou dál „méně“

#### Scenario: Telefon na šířku
- **WHEN** hráč sedí u stolu na telefonu 667 × 375 bodů
- **THEN** na hrací ploše nejsou přepínače Zvuk, Efekty ani 3D stůl/Mřížka, jen Odejít a Nastavení

### Requirement: Vlastní moře na telefonu před startem
V kompaktním pohledu na telefonu SHALL plochá mřížka před startem ukazovat vlastní moře hráče, aby mohl hned pokládat lodě. Moře soupeře se MUST ukázat až po startu souboje, jako dosud.

#### Scenario: Usednutí na telefonu
- **WHEN** hráč na telefonu 667 × 331 bodů v kompaktním pohledu usedne ke stolu
- **THEN** plochá mřížka ukazuje jeho moře a klepnutí na [2,3] tam položí loď

#### Scenario: Start souboje
- **WHEN** hráč má před startem tři lodě a stiskne Hrát s počítačem
- **THEN** po začátku souboje mřížka ukazuje moře soupeře

### Requirement: Ovládání před startem
Před startem SHALL panel ukázat tlačítka pro lodě (Otočit, Náhodně, Začít znovu, Vzít loď zpátky) menší a na stejném místě jako při rozmísťování a pod nimi řádek Odejít a Hrát. Hrát MUST zůstat nejvýraznější. Panel se MUST vejít na telefon 667 × 331 i na tablet bez překryvu s mřížkou.

#### Scenario: Telefon na šířku
- **WHEN** hráč na telefonu 667 × 331 bodů usedne ke stolu
- **THEN** zpráva, čtyři tlačítka pro lodě a řádek Odejít a Hrát s počítačem jsou vidět celé, tlačítka mají aspoň 44 bodů na výšku a Hrát s počítačem je vyšší a širší než tlačítka pro lodě

#### Scenario: Tablet
- **WHEN** hráč na tabletu 1024 × 768 bodů usedne ke stolu
- **THEN** tlačítka pro lodě, Odejít a Hrát s počítačem jsou vidět celé a nepřekrývají moře

#### Scenario: Stejné místo po startu
- **WHEN** hráč s jednou lodí stiskne Hrát s počítačem
- **THEN** tlačítka Otočit, Náhodně, Začít znovu a Vzít loď zpátky zůstanou na stejném místě a místo Odejít a Hrát se ukáže Hotovo a odpočet

### Requirement: Mezera mezi Odejít a hlavní akcí
V řádku s Odejít a hlavní akcí (Hrát s počítačem, Hrát spolu, Hrát znovu) SHALL být mezi tlačítky mezera aspoň 12 bodů na telefonu, tabletu i počítači.

#### Scenario: Před startem
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů sedí u stolu před startem
- **THEN** mezi pravým okrajem Odejít a levým okrajem Hrát s počítačem je aspoň 12 bodů

#### Scenario: Po konci partie
- **WHEN** partie skončí na telefonu 667 × 331 bodů
- **THEN** mezi Odejít a Hrát znovu je aspoň 12 bodů

### Requirement: Umístění Odejít a Nastavení
Odejít SHALL být červené s ikonou dveří se šipkou ven a nápisem. Během rozmísťování a souboje MUST být vlevo nahoře, na telefonu vlevo v řádku nad panelem nebo nad mřížkou. Mezi Odejít a Nastavením MUST být aspoň 88 bodů. Obě mají aspoň 44 × 44 bodů, MUST NOT být v dolní třetině obrazovky u levého ani pravého kraje a MUST NOT překrývat tlačítka Robloxu, seznam hráčů, mřížku ani panel. Na počítači a tabletu je Nastavení vpravo v řádku lišty Robloxu.

#### Scenario: Počítač při souboji
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů střílí
- **THEN** Odejít je vlevo nahoře s ikonou a nápisem, Nastavení vpravo nahoře a mezi nimi je přes 1000 bodů

#### Scenario: Tablet
- **WHEN** hráč na tabletu 1024 × 768 nebo 768 × 1024 bodů rozmísťuje lodě
- **THEN** Odejít je vlevo nahoře, Nastavení vpravo nahoře a žádné není v dolní třetině obrazovky

#### Scenario: Telefon na šířku
- **WHEN** hráč na telefonu 667 × 331 bodů rozmísťuje lodě
- **THEN** Odejít je vlevo a Nastavení vpravo v řádku nad panelem, mezi nimi je aspoň 88 bodů a mřížka má stejnou velikost jako před změnou

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů střílí
- **THEN** řádek s Odejít a Nastavením je nad mřížkou, dole pod panelem žádné z nich není

#### Scenario: Otázka na odchod
- **WHEN** hráč při souboji klepne na Odejít vlevo nahoře
- **THEN** zeptá se „Opravdu odejít? Partie skončí.“ jako dosud

### Requirement: Odejít u hlavních akcí
Před startem partie a po jejím konci SHALL být Odejít v řádku s hlavní akcí („Hrát s počítačem“, „Hrát spolu“ nebo „Hrát znovu“) a odejít hned, bez otázky. Hlavní akce MUST být širší než Odejít. Tlačítko Odejít vlevo nahoře se v té době MUST NOT ukazovat. Odejít MUST NOT zakrýt nápis s výsledkem ani odznaky.

#### Scenario: Před startem
- **WHEN** hráč usedne sám ke stolu
- **THEN** vidí v jednom řádku „Hrát s počítačem“ na dvou třetinách šířky a Odejít na třetině, vlevo nahoře Odejít není

#### Scenario: Po konci partie
- **WHEN** partie skončí a ukáže se nápis s výsledkem a odznak
- **THEN** pod nimi je řádek „Hrát znovu“ a Odejít a nápis ani odznak nejsou zakryté

#### Scenario: Odchod po konci
- **WHEN** hráč po konci partie klepne na Odejít vedle „Hrát znovu“
- **THEN** zvedne se od stolu bez otázky

### Requirement: Seznam hráčů u stolu
Seznam hráčů Robloxu SHALL být u stolu skrytý a po odchodu od stolu MUST zase být vidět. Mimo stůl MUST Nastavení ležet vedle seznamu, ne přes něj.

#### Scenario: Usednutí a odchod
- **WHEN** hráč na počítači usedne ke stolu a pak odejde
- **THEN** u stolu seznam hráčů není vidět, po odchodu je zase vpravo nahoře

#### Scenario: Mimo stůl
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na ostrůvku se zapnutým seznamem hráčů
- **THEN** Nastavení je vlevo od seznamu a nepřekrývá ho

### Requirement: Příklad bez rozepsaného čísla
Příklad u zamířeného políčka SHALL ukazovat „?“, dokud výsledek není známý z dřívějšího výstřelu. Napsané číslo MUST NOT být součástí příkladu, ukazuje se jen na tlačítku výstřelu („Vystřelit 35“). Hra tak nikdy neukáže nepravdivý příklad (invariant U1). Známý výsledek se dál ukáže v příkladu.

#### Scenario: Rozepsané číslo
- **WHEN** hráč na středním stole zamíří na [6,5] a napíše 3
- **THEN** příklady jsou 6 × 5 = ? a 5 × 6 = ? a tlačítko ukazuje „Vystřelit 3“

#### Scenario: Celé špatné číslo
- **WHEN** hráč zamíří na [6,5] a napíše 35
- **THEN** příklady jsou dál 6 × 5 = ? a 5 × 6 = ? a tlačítko ukazuje „Vystřelit 35“

#### Scenario: Správné číslo
- **WHEN** hráč zamíří na [6,5] a napíše 30
- **THEN** příklady jsou dál 6 × 5 = ? a 5 × 6 = ?, po výstřelu je zápis 6 × 5 = 30 ve výpisu výstřelů

#### Scenario: Známý výsledek
- **WHEN** hráč už vystřelil 30 a znovu zamíří na [6,5]
- **THEN** příklady jsou 6 × 5 = 30 a 5 × 6 = 30

### Requirement: Čitelná čísla na moři
Číslo na políčku moře SHALL mít proti svému políčku kontrast aspoň 4,5 včetně zesvětlení podle dosahu, a to ve všech barvách moře, na 3D stole i na ploché mřížce. Na zesvětleném políčku MUST být tmavé číslo se světlým obrysem, pokud je čitelnější než bílé. Číslo MUST zabrat aspoň 70 % výšky políčka. Deska u stolu MUST vyplnit celou volnou část obrazovky a čísla na okrajích mřížky MUST zůstat vidět celá.

#### Scenario: Nejsvětlejší zesvětlení v moři Bonbony
- **WHEN** hráč s mořem Bonbony vidí na lehkém stole políčko 24 s nejvyšším stupněm zesvětlení
- **THEN** číslo 24 je tmavé se světlým obrysem a kontrast proti políčku je aspoň 4,5 (bílé by mělo 1,4)

#### Scenario: Políčko bez zesvětlení
- **WHEN** políčko 49 na lehkém stole nemá zesvětlení
- **THEN** číslo 49 zůstane bílé s tmavým obrysem jako dnes

#### Scenario: Usednutí na počítači
- **WHEN** hráč usedne ke stolu na obrazovce 1920 × 1080
- **THEN** deska vyplní volnou část obrazovky na šířku nebo na výšku (dnes 90 %) a čísla 1 až 10 na okrajích jsou vidět celá
