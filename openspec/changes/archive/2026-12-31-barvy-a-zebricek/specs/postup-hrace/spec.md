## MODIFIED Requirements

### Requirement: Album mimo stůl
Hráč, který nesedí u stolu, SHALL mít vlevo nahoře tlačítko Album a vedle něj mince, které má k utrácení. Album má dvě záložky, Album a Barvy moře. Záložka Album MUST ukázat:
- všech 42 karet: získané s vzácností, nezískané jen jako šedé číslo bez vzácnosti;
- šest objevů: získané s názvem a vysvětlením, nezískané jako otazník;
- dnešní úkol s postupem;
- počet splněných dnů a výher.

Dokud hráč sedí u stolu, tlačítko Album ani okno alba se MUST NOT ukazovat.

#### Scenario: Otevření alba
- **WHEN** hráč s kartami 24 a 49 a objevem zrcadlo klepne na Album
- **THEN** vidí 24 jako běžnou a 49 jako legendární, ostatních 40 čísel šedě, Zrcadlo s textem „Na pořadí nezáleží: a × b = b × a.“ a pět otazníků

#### Scenario: Dnešní úkol v albu
- **WHEN** je 30. prosince 2026 a hráč dnes vystřelil 15 a 40
- **THEN** album ukáže „Dnes: vystřel 3 různá čísla z násobilky 5. Máš 2 ze 3.“

#### Scenario: Usednutí s otevřeným albem
- **WHEN** má hráč otevřené album a sedne si ke stolu
- **THEN** album se zavře a tlačítko Album zmizí, po odchodu od stolu se tlačítko vrátí

#### Scenario: Telefon
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** všech 42 karet je vidět bez posouvání stránky a okno jde zavřít tlačítkem aspoň 44 bodů velkým

#### Scenario: Mince po nákupu
- **WHEN** hráč s 250 mincemi koupí Bonbony
- **THEN** vedle tlačítka Album hned vidí 50

#### Scenario: Záložka barev na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře záložku Barvy moře
- **THEN** vidí všechny čtyři barvy s náhledem a tlačítky aspoň 44 bodů velkými bez posouvání stránky

### Requirement: Uložení postupu
Server SHALL uložit mince získané celkem, utracené mince, výhry, karty, objevy, dnešní úkol, počet splněných dnů, koupené barvy a zvolenou barvu tak, aby přežily odpojení i nový server. Ukládá se po konci partie, po nákupu, při odchodu hráče ze hry, při vypínání serveru a průběžně nejpozději po 60 sekundách od poslední změny. Nic jiného se MUST NOT ukládat.

#### Scenario: Odpojení uprostřed partie
- **WHEN** hráč v partii získal 30 mincí a kartu 24 a pak se odpojí
- **THEN** po novém připojení má o 30 mincí víc a kartu 24

#### Scenario: Nový server
- **WHEN** hráč má 500 mincí a připojí se na jiný server téže hry
- **THEN** vidí 500 mincí a stejné album

#### Scenario: Odpojení po nákupu
- **WHEN** hráč s 700 mincemi koupí Korálový útes a hned se odpojí
- **THEN** po novém připojení má 100 mincí a Korálový útes koupený a zvolený

#### Scenario: Uložený stav z dřívějška
- **WHEN** se připojí hráč, který má z doby před barvami uloženo 900 mincí
- **THEN** má 900 mincí k utrácení, 900 získaných celkem a Modré moře

### Requirement: Klient vidí jen svůj postup
Server SHALL posílat každému klientovi jen jeho vlastní mince, výhry, karty, objevy, denní úkol a barvy. Postup jiných hráčů a nic z uloženého stavu soupeře MUST NOT dostat, kromě jmen, výher a získaných mincí v žebříčku. Klient nemůže mince ani karty změnit, jen si vyžádat svůj stav, koupit barvu a zvolit barvu.

#### Scenario: Partie dvou hráčů
- **WHEN** hráč na `Seat1` dostane souhrn na konci partie
- **THEN** obsahuje jen jeho odměny, ne odměny hráče na `Seat2`

#### Scenario: Podvržený požadavek
- **WHEN** klient pošle serveru požadavek s počtem mincí
- **THEN** server ho zahodí a mince se nezmění

#### Scenario: Příliš časté nákupy
- **WHEN** klient pošle 10 požadavků na nákup během 0,5 sekundy
- **THEN** server zpracuje nejvýš ten první a barvu prodá nejvýš jednou
