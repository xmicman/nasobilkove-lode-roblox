# automaticke-testy Specification

## Purpose
Automatické ověření celých partií bez Roblox Studia: simulace v Lune používá skutečný kód partie, postupu a textů pro hráče, virtuální čas a úložiště v paměti.

## Requirements

### Requirement: Spuštění bez Studia
Příkaz `lune run tests/run` SHALL spustit i simulace celých partií, bez Roblox Studia a bez sítě. Simulace MUST používat skutečný kód partie a postupu ze `src/`, ne jeho kopii. Čas MUST běžet virtuálně, aby čekání 90 sekund na rozmístění netrvalo 90 sekund. Celý běh testů MUST skončit do 10 sekund a při stejném kódu dát pokaždé stejný výsledek.

#### Scenario: Celý běh
- **WHEN** vývojář spustí `lune run tests/run`
- **THEN** proběhnou testy pravidel i všechny průchody partií a příkaz skončí do 10 sekund

#### Scenario: Čekání na rozmístění
- **WHEN** simulace nechá hráče 90 sekund nerozmísťovat
- **THEN** server mu lodě doplní a souboj začne, aniž by test čekal skutečný čas

### Requirement: Srozumitelné hlášení chyb
Každá kontrola v simulaci SHALL mít český název, ze kterého je poznat průchod a krok. Při chybě MUST vypsat, co se čekalo a co hráč dostal. Příkaz MUST skončit s nenulovým kódem.

#### Scenario: Rozbitý text po Hotovo
- **WHEN** by klient po Hotovo prvního hráče neukázal čekací text
- **THEN** běh vypíše třeba „CHYBA Ve dvou, Hotovo jen Seat1: info hráče Seat1“, čekaný text „Lodě jsou schované. Za chvilku začneme.“ a skutečný text a skončí chybou

### Requirement: Co hráč vidí
Simulovaný hráč SHALL z každého stavu od serveru spočítat text v infu, popisky viditelných tlačítek a to, jestli jsou aktivní. Musí k tomu použít stejný kód jako klient ve hře. Texty a popisky MUST jít v simulaci ověřit bez vykreslování.

#### Scenario: Hotovo jen u jednoho
- **WHEN** ve dvou klepne na Hotovo jen hráč na `Seat1`
- **THEN** jeho info je „Lodě jsou schované. Za chvilku začneme.“ a tlačítka Hotovo, Otočit a Náhodně jsou neaktivní

#### Scenario: Tlačítko po konci partie
- **WHEN** po partii ve dvou klepne na Hrát znovu jen hráč na `Seat1`
- **THEN** jeho tlačítko Hrát znovu je neaktivní a info obsahuje „Čekáme na soupeře.“

#### Scenario: Tlačítko Otočit v simulaci
- **WHEN** simulovaný hráč začne rozmísťovat a klepne na Otočit
- **THEN** tlačítka jsou Otočit, Náhodně a Hotovo a Otočit popisuje loď délky 3 nastojato

### Requirement: Průchody partií
Simulace SHALL obsahovat aspoň tyto průchody a v každém ověřit stav serveru i to, co hráči vidí:
- partie s počítačem až do výhry hráče a až do výhry počítače;
- partie dvou hráčů od usednutí přes Hotovo obou a střídání až do výhry jednoho;
- odveta, kterou chtějí oba;
- přisednutí k rozehrané partii s počítačem a Hrát spolu po jejím konci.

#### Scenario: Výhra ve dvou
- **WHEN** v simulaci hráč na `Seat1` potopí všech 7 políček lodí hráče na `Seat2`
- **THEN** `Seat1` dostane fázi `finished` s výhrou, `Seat2` s prohrou a lodě soupeře uvidí až teď

#### Scenario: Výhra počítače
- **WHEN** v simulaci hráč proti počítači nestřílí trefně a počítač potopí jeho lodě
- **THEN** hráč dostane fázi `finished` s prohrou a nápis „Tentokrát vyhrál počítač.“

### Requirement: Průchody odchodů a limitu na tah
Simulace SHALL ověřit:
- odchod soupeře při rozmísťování, v souboji a po konci partie;
- limit na tah: upozornění po 60 s, propadnutí po 120 s, převzetí počítačem po třetím propadnutí a žádný limit proti počítači.

#### Scenario: Propadnutí tahu
- **WHEN** hráč na `Seat1` je ve dvou na tahu 120 virtuálních sekund a nevystřelí
- **THEN** tah má `Seat2`, `Seat1` vidí „Tah přešel na soupeře.“ a `Seat2` „Soupeř nevystřelil. Jsi na tahu!“

#### Scenario: Soupeř odejde v souboji
- **WHEN** hráč na `Seat2` během souboje odejde
- **THEN** `Seat1` dostane událost `foe_left`, info obsahuje „Za soupeře teď hraje počítač.“ a počítač vystřelí nejdřív za 4 virtuální sekundy

### Requirement: Odměny a ukládání v simulaci
Simulace SHALL ověřit, že:
- odměny z partie odpovídají výstřelům;
- každý hráč dostane jen své odměny;
- postup přežije odpojení;
- výpadek úložiště nic neztratí.

Úložiště v simulaci MUST umět na požádání selhat při načtení i uložení.

#### Scenario: Odpojení a návrat
- **WHEN** hráč na lehkém stole zasáhne 24 jedním políčkem, odpojí se a znovu připojí
- **THEN** jeho postup má o 10 mincí víc a kartu 24

#### Scenario: Výpadek načtení
- **WHEN** úložiště má pro hráče 500 mincí, první načtení selže, hráč získá 40 mincí a další načtení se povede
- **THEN** hráč má 540 mincí a uložený stav po uložení také 540

### Requirement: Ochrana před klientem
Simulace SHALL posílat i požadavky, které skutečný klient neposílá. Server je MUST zahodit beze změny stavu.

Ověřuje se aspoň:
- výstřel mimo tah;
- výstřel od hráče, který nesedí;
- špatné typy dat;
- požadavek s počtem mincí;
- výstřely rychleji než po 0,5 s.

#### Scenario: Příliš rychlé výstřely
- **WHEN** hráč na tahu pošle dva výstřely 0,2 virtuální sekundy po sobě
- **THEN** server zpracuje jen první

#### Scenario: Cizí strana
- **WHEN** hráč na `Seat1` pošle výstřel, když je na tahu `Seat2`
- **THEN** výstřel se odmítne s kódem `not_your_turn` a tah zůstane `Seat2`

### Requirement: Seznam invariantů
Projekt SHALL mít v `docs/invarianty.md` invarianty M1 až M8, F1 až F3 a U1 až U4. Každý MUST mít číslo, jednu větu, důvod a název testu, nebo větu, proč ho test ověřit nejde a čím se hlídá. Invariant se MUST NOT měnit kvůli jiné změně. Když s ním požadavek koliduje, AI se MUST zastavit a zeptat. Design každé změny MUST uvést, kterých invariantů se týká a proč je neporuší.

#### Scenario: Nová změna
- **WHEN** AI připravuje design změny, která mění výpočet zásahu
- **THEN** design jmenuje M2, M3 a M6 a u každého říká, proč zůstane platit

#### Scenario: Kolize s invariantem
- **WHEN** požadavek chce, aby výstřel 24 odkryl jen [4,6] a [6,4]
- **THEN** AI nic nemění, upozorní, že to porušuje M2 a M3, a zeptá se

### Requirement: Test invariantů
`lune run tests/run` SHALL spouštět `tests/invarianty.luau`. Test MUST počítat očekávané hodnoty sám, nezávisle na ověřovaném kódu. M1 až M5 a M8 MUST ověřit pro všech 100 políček a čísla 1 až 100, M6 pro všechny polohy lodí délky 2 a 3 v obou směrech, M7 a F2 na náhodných platných flotilách s pevnými semínky, U1 a U3 na textech `Texts` v češtině i angličtině. Test invariantu se MUST NOT upravovat, aby prošel.

#### Scenario: Počet čísel
- **WHEN** test projde všech 100 políček
- **THEN** najde 42 různých čísel, každé na 1 až 4 políčkách, a lichý počet políček mají právě 1, 4, 9, 16, 25, 36, 49, 64, 81 a 100

#### Scenario: Výstřel 24
- **WHEN** test vystřelí 24 na prázdné moře
- **THEN** odkryje právě [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Loď délky 3
- **WHEN** test projde všech 160 poloh lodi délky 3 naležato i nastojato
- **THEN** žádné číslo nezasáhne žádnou z nich víc než jedním políčkem

#### Scenario: Soukromí flotil
- **WHEN** test vytvoří 200 partií s náhodnými flotilami ze semínek 1 až 200 a projde pohledy obou stran při rozmísťování a souboji
- **THEN** žádný pohled neobsahuje nezasažené políčko lodi soupeře

#### Scenario: Nepravdivý příklad
- **WHEN** test složí všechny příklady `Texts.equation` pro a, b od 1 do 10 s výsledkem a × b nebo bez výsledku
- **THEN** každý text má nejvýš jedno „=“ a výsledek, když je uvedený, se rovná a × b

#### Scenario: Porušení
- **WHEN** někdo změní `MathUtils.cellsFor` tak, že pro 24 vrátí jen tři políčka
- **THEN** `lune run tests/run` skončí chybou s názvem invariantu „M2“ a čísly 24 a [8,3]

### Requirement: Simulace plné zátoky
Simulace v Lune SHALL rozehrát 6 partií u 6 stolů najednou s 12 hráči a střídat jejich úkony. V jedné partii soupeř uprostřed souboje odejde. Test MUST ověřit, že ostatní partie doběhnou do konce, každý hráč dostal jen stav svého stolu a v žádném pohledu nejsou nezasažené lodě soupeře.

#### Scenario: Šest partií se střídáním
- **WHEN** simulace střídá výstřely 12 hráčů u 6 stolů a u T4 soupeř odejde po 5 výstřelech
- **THEN** u T4 vyhraje ten, kdo zůstal, 5 dalších partií má vítěze a žádný hráč nedostal stav cizího stolu

#### Scenario: Místa pro příchod
- **WHEN** se rozestaví 12 postav na místa pro příchod
- **THEN** všech 12 míst je na prostředním ostrůvku uvnitř ohrady a každá dvě jsou od sebe aspoň 3 study
