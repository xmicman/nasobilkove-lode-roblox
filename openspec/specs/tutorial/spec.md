# tutorial Specification

## Purpose

Tutoriál v první partii nového hráče: vždy jedna krátká věta a jedna šipka provedou dítě od usednutí ke stolu přes rozmístění lodí a první výstřel až k první trefě. Nic neblokuje, dá se zavřít a znovu zapnout v Nastavení, stav ukládá server a partie zůstává férová.

## Requirements

### Requirement: Tutoriál jen pro nového hráče
Hráč, který přijde s prázdným uloženým postupem, SHALL mít tutoriál zapnutý. Stav tutoriálu (běží, skončil, splněné kroky) MUST server uložit s postupem, aby přežil odpojení i nový server. Hráč, který má uložený postup z doby před tutoriálem, ho MUST NOT uvidět, dokud si ho sám nezapne.

#### Scenario: Nový hráč
- **WHEN** se poprvé připojí hráč bez uloženého postupu
- **THEN** nahoře uprostřed vidí „Sedni si ke stolu.“ a nad nejbližším volným lehkým stolem šipku

#### Scenario: Dřívější hráč
- **WHEN** se připojí hráč s uloženými 900 mincemi z doby před tutoriálem
- **THEN** žádná věta ani šipka tutoriálu se neukáže

#### Scenario: Odpojení uprostřed
- **WHEN** nový hráč si sedne, položí lodě, odpojí se a připojí znovu
- **THEN** tutoriál běží dál a „Sedni si ke stolu.“ ani „Schovej svoje lodě.“ se už neukážou

### Requirement: Věta a ukazatel
Tutoriál SHALL ukazovat vždy jen jednu krátkou větu a nejvýš jeden ukazatel: šipku u místa, kam klepnout, nebo svícení políček. Krok MUST zmizet, jakmile ho hráč splní. Tlačítko Další MUST NOT být. Šipka MUST NOT zakrýt čísla na moři, klávesnici, tlačítko výstřelu ani Odejít a při letu střely je schovaná.

#### Scenario: Náhodně
- **WHEN** nový hráč sedí u lehkého stolu a nemá položenou žádnou loď
- **THEN** hláška je „Schovej svoje lodě.“ a šipka ukazuje na tlačítko Náhodně

#### Scenario: Splněný krok
- **WHEN** hráč v tu chvíli klepne na Náhodně
- **THEN** věta „Schovej svoje lodě.“ zmizí a hláška je „Lodě jsou schované. Klepni na Hrát.“ se šipkou na Hrát s počítačem

### Requirement: Kroky na lehkém stole
Na lehkém stole SHALL tutoriál po začátku souboje vést takto: na tahu bez míření „Vyber číslo.“ se šipkou na moře soupeře, po zamíření „Trefíš všechna místa s tímhle číslem.“ se šipkou na tlačítko výstřelu. Šipka na moře MUST stát u jeho okraje, ne na políčkách.

#### Scenario: První tah
- **WHEN** nový hráč na lehkém stole je poprvé na tahu a nemíří
- **THEN** hláška je „Vyber číslo.“ a šipka stojí u horního okraje moře soupeře

#### Scenario: Zamířeno
- **WHEN** hráč zamíří na [4,6]
- **THEN** hláška je „Trefíš všechna místa s tímhle číslem.“, šipka ukazuje na tlačítko „Vystřelit 24“ a nápověda „Proč je tu 24?“ zůstává pod větou

### Requirement: Kroky na středním a těžkém stole
Na středním a těžkém stole SHALL tutoriál vést: bez míření „Klepni na políčko, ukáže příklad.“ se šipkou na moře soupeře, po zamíření „Spočítej příklad a napiš číslo.“ se šipkou na klávesnici, po první číslici „Trefíš všechna místa s tímhle číslem.“ se šipkou na Vystřelit. Věta ani šipka MUST NOT prozradit výsledek příkladu.

#### Scenario: Střední stůl
- **WHEN** nový hráč na středním stole zamíří na [6,5]
- **THEN** hláška je „Spočítej příklad a napiš číslo.“, příklad ukazuje 6 × 5 = ? a nikde není 30

#### Scenario: Po číslici
- **WHEN** hráč pak napíše 3
- **THEN** hláška je „Trefíš všechna místa s tímhle číslem.“ a šipka ukazuje na Vystřelit

### Requirement: Počet míst po prvním výstřelu
Když dopadne první výstřel hráče, tutoriál SHALL napsat, na kolika místech číslo vyšlo, podle skutečného výstřelu, a nechat svítit jeho políčka. Věta zmizí po 4 sekundách, při dalším výstřelu nebo když hráč zamíří.

#### Scenario: Čtyři místa
- **WHEN** první výstřel hráče je 24
- **THEN** hláška je „Jeden výstřel, 4 místa!“ a svítí [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Jedno místo
- **WHEN** první výstřel hráče je 49
- **THEN** hláška je „Tohle číslo je tu jen jednou.“ a svítí [7,7]

#### Scenario: Anglicky
- **WHEN** hráč s angličtinou vystřelí poprvé 12
- **THEN** hláška je „One shot, 4 spots!“

### Requirement: Kam dál po prvním zásahu
Po prvním zásahu lodě SHALL tutoriál na dalším tahu hráče napsat „Trefa! Loď pokračuje hned vedle.“ a nechat svítit jen sousední políčka zasažené nepotopené lodě, která ještě nejsou odkrytá, na každém stole. Dalším výstřelem je tutoriál dokončený.

#### Scenario: Zásah na [6,4]
- **WHEN** hráč zasáhl číslem 24 loď jen na [6,4], [5,4] je už odkryté a hráč je znovu na tahu
- **THEN** hláška je „Trefa! Loď pokračuje hned vedle.“ a svítí [7,4], [6,3] a [6,5], ne [5,4]

#### Scenario: Dokončení
- **WHEN** hráč pak vystřelí
- **THEN** tutoriál skončí a neukáže se už ani v další partii

### Requirement: Nic neblokuje
Tutoriál MUST NOT zakázat žádný úkon. Když hráč udělá kroky v jiném pořadí, tutoriál SHALL ukázat první nesplněný krok, jehož podmínka teď platí, a splněné kroky MUST NOT ukázat znovu.

#### Scenario: Výstřel bez míření
- **WHEN** nový hráč na středním stole bez míření napíše 24 a vystřelí
- **THEN** věty „Klepni na políčko, ukáže příklad.“ a „Spočítej příklad a napiš číslo.“ se už neukážou a po dopadu je „Jeden výstřel, 4 místa!“

#### Scenario: Lodě ručně
- **WHEN** nový hráč položí všechny tři lodě klepáním místo Náhodně
- **THEN** „Schovej svoje lodě.“ zmizí stejně jako po Náhodně

### Requirement: Jedna hláška najednou
Věta tutoriálu SHALL u stolu nahradit běžnou hlášku partie, obě se MUST NOT ukázat. Přednost před ní má jen varování limitu tahu, zpráva při prohlížení vlastního moře a vysvětlení odmítnutého výstřelu, dokud hráč znovu nezamíří nebo nenapíše číslici. Nápovědy lehkého stolu zůstávají pod větou.

#### Scenario: Chybný výsledek
- **WHEN** nový hráč míří na [6,5], napíše 35 a stiskne Vystřelit
- **THEN** hláška je jen „To není ono, zkus to znovu.“ a po smazání a napsání 3 je zase „Trefíš všechna místa s tímhle číslem.“

### Requirement: Konec tutoriálu
Tutoriál SHALL skončit dokončením kroku s trefou, zavřením, nebo koncem první partie, která začala s běžícím tutoriálem. Odchod od stolu uprostřed partie MUST NOT tutoriál ukončit, pokračuje v další partii.

#### Scenario: Partie bez zásahu
- **WHEN** nový hráč dohraje první partii, aniž by zasáhl loď
- **THEN** tutoriál skončí a v druhé partii se neukáže

#### Scenario: Odchod uprostřed
- **WHEN** nový hráč v souboji první partie klepne na Odejít a znovu si sedne
- **THEN** tutoriál běží dál od nesplněných kroků

### Requirement: Zavření a zapnutí znovu
U věty tutoriálu SHALL být křížek s dotykovou plochou aspoň 44 × 44 bodů, který tutoriál ukončí. V záhlaví okna Nastavení SHALL být tlačítko „Ukázat, jak se hraje“ („Show me how to play“), které tutoriál zapne znovu se všemi kroky nesplněnými.

#### Scenario: Křížek
- **WHEN** nový hráč u věty „Vyber číslo.“ klepne na křížek
- **THEN** věta i šipka zmizí a hláška partie je zase běžná

#### Scenario: Zapnutí z Nastavení
- **WHEN** hráč, který tutoriál dokončil, stojí v zátoce a klepne v Nastavení na „Ukázat, jak se hraje“
- **THEN** okno se zavře a nahoře je „Sedni si ke stolu.“ se šipkou nad volným lehkým stolem

### Requirement: Poctivá partie s tutoriálem
Partie s tutoriálem SHALL mít stejná pravidla, stejného počítače a stejné rozmístění lodí jako jindy. Tutoriál MUST číst jen vlastní pohled hráče, nikdy polohu nezasažené lodě soupeře (F2), a MUST NOT nic poslat do partie.

#### Scenario: Stejné výstřely, jiné lodě soupeře
- **WHEN** dvě partie mají stejné výstřely hráče a jeho zásahy, ale jinak rozmístěné nezasažené lodě soupeře
- **THEN** tutoriál ukáže v obou stejnou větu a stejná svítící políčka

### Requirement: Tutoriál ve hře dvou hráčů
Ve hře dvou hráčů SHALL každý vidět jen svůj tutoriál podle svého stavu. Limit na tah MUST běžet stejně jako bez tutoriálu.

#### Scenario: Jeden nový hráč
- **WHEN** nový hráč hraje proti hráči, který tutoriál nemá, a je na tahu
- **THEN** nový hráč vidí „Vyber číslo.“ a druhý hráč „Soupeř míří…“ bez tutoriálu

### Requirement: Ukazatel s méně efekty
S Efekty „méně“ SHALL šipka stát na místě a jen svítit, bez pohupování. S Efekty „vše“ se MUST pohupovat o 6 bodů s periodou 1 sekundy.

#### Scenario: Méně efektů
- **WHEN** nový hráč má Efekty „méně“ a sedí u stolu bez lodí
- **THEN** šipka u Náhodně stojí na místě

### Requirement: Ověření hlášení tutoriálu
Server SHALL přijmout od klienta jen splněný krok 1 až 8, zavření, dokončení se splněným krokem trefy a zapnutí z Nastavení, nejvýš jedno hlášení za 0,2 sekundy. Jiné typy a hodnoty MUST zahodit. Hlášení MUST NOT změnit partii, mince ani nic jiného z postupu.

#### Scenario: Podvržené hlášení
- **WHEN** klient pošle krok 9, text „abc“, dokončení bez splněného kroku trefy, nebo 20 hlášení za sekundu
- **THEN** server je zahodí a stav tutoriálu se nezmění
