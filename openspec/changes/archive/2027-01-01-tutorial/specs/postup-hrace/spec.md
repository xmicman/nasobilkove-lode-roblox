## MODIFIED Requirements

### Requirement: Uložení postupu
Server SHALL uložit mince získané celkem, utracené mince, výhry, karty, objevy, dnešní úkol, počet splněných dnů, koupené barvy, zvolenou barvu, nastavení (Jazyk, Efekty, Zobrazení, Hudba) a stav tutoriálu tak, aby přežily odpojení i nový server. Ukládá se po konci partie, po nákupu, při odchodu hráče ze hry, při vypínání serveru a průběžně nejpozději po 60 sekundách od poslední změny. Nic jiného se MUST NOT ukládat.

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

#### Scenario: Tutoriál na jiném serveru
- **WHEN** nový hráč splní v tutoriálu kroky až po výstřel a připojí se na jiný server téže hry
- **THEN** tutoriál běží dál a splněné kroky se neukážou
