## MODIFIED Requirements

### Requirement: Uložení postupu
Server SHALL uložit mince získané celkem, utracené mince, výhry, karty, objevy, dnešní úkol, počet splněných dnů, koupené barvy, zvolenou barvu a nastavení (Jazyk, Efekty, Zobrazení) tak, aby přežily odpojení i nový server. Ukládá se po konci partie, po nákupu, při odchodu hráče ze hry, při vypínání serveru a průběžně nejpozději po 60 sekundách od poslední změny. Nic jiného se MUST NOT ukládat.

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

#### Scenario: Uložený stav bez nastavení
- **WHEN** se připojí hráč, který má uložený postup z doby před nastavením
- **THEN** má Efekty „vše“ a na telefonu Mřížku a jeho mince a karty zůstanou

#### Scenario: Nastavení na jiném serveru
- **WHEN** hráč nastaví Efekty na „méně“ a připojí se na jiný server téže hry
- **THEN** má Efekty „méně“

#### Scenario: Nastavení bez jazyka
- **WHEN** se připojí hráč s uloženým nastavením Efekty „méně“ z doby před volbou jazyka
- **THEN** má Efekty „méně“ a jazyk podle Robloxu a zařízení

### Requirement: Klient vidí jen svůj postup
Server SHALL posílat každému klientovi jen jeho vlastní mince, výhry, karty, objevy, denní úkol a barvy. Postup jiných hráčů a nic z uloženého stavu soupeře MUST NOT dostat, kromě jmen, výher a získaných mincí v žebříčku. Klient nemůže mince ani karty změnit, jen si vyžádat svůj stav, koupit barvu, zvolit barvu a změnit nastavení. Server u nastavení MUST ověřit typy, povolené hodnoty a četnost.

#### Scenario: Partie dvou hráčů
- **WHEN** hráč na `Seat1` dostane souhrn na konci partie
- **THEN** obsahuje jen jeho odměny, ne odměny hráče na `Seat2`

#### Scenario: Podvržený požadavek
- **WHEN** klient pošle serveru požadavek s počtem mincí
- **THEN** server ho zahodí a mince se nezmění

#### Scenario: Příliš časté nákupy
- **WHEN** klient pošle 10 požadavků na nákup během 0,5 sekundy
- **THEN** server zpracuje nejvýš ten první a barvu prodá nejvýš jednou

#### Scenario: Neplatné nastavení
- **WHEN** klient pošle nastavení s Efekty „hodně“ nebo s polem mince
- **THEN** server ho celé zahodí a uložené nastavení se nezmění

#### Scenario: Příliš časté změny nastavení
- **WHEN** klient pošle 10 změn nastavení během 0,5 sekundy
- **THEN** server zpracuje nejvýš první z nich

#### Scenario: Rychlé přepínání
- **WHEN** hráč během 0,3 sekundy přepne Efekty na „méně“, „vše“ a „méně“
- **THEN** po připojení na jiný server má Efekty „méně“

#### Scenario: Neznámý jazyk
- **WHEN** klient pošle nastavení s jazykem „de“
- **THEN** server ho celé zahodí a uložené nastavení se nezmění
