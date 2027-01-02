## MODIFIED Requirements

### Requirement: Uložení postupu
Server SHALL uložit mince získané celkem, utracené mince, výhry, karty, objevy, dnešní úkol, počet splněných dnů, koupené barvy, zvolenou barvu, nastavení (Jazyk, Efekty, Zobrazení, Hudba) a stav tutoriálu tak, aby přežily odpojení i nový server. Ukládá se po konci partie, po nákupu, při odchodu hráče ze hry, při vypínání serveru a průběžně nejpozději po 60 sekundách od poslední změny. Nic jiného server MUST NOT přidávat.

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

## ADDED Requirements

### Requirement: Uložení při vypínání serveru
Když se server vypíná, SHALL uložit postup všech hráčů na serveru i těch, kteří odešli a jejich postup se ještě neuložil. Nepovedené uložení MUST zkoušet znovu, dokud se nepovede, nejdéle 25 sekund od začátku vypínání. Hráčům se nic nehlásí.

#### Scenario: Vypínání serveru s výpadkem
- **WHEN** hráč má uloženo 100 mincí, v partii získá 40 mincí, server se začne vypínat, první uložení selže a druhé se povede
- **THEN** server se vypne až po povedeném uložení a po připojení na jiný server má hráč 140 mincí

#### Scenario: Hráč odešel těsně před vypnutím
- **WHEN** hráč s uloženými 100 mincemi získá 30 mincí a odejde, uložení při odchodu selže a hned potom se server začne vypínat
- **THEN** server to uložení zkusí znovu ještě před vypnutím a po novém připojení má hráč 130 mincí

#### Scenario: Limit vypínání
- **WHEN** se server vypíná a uložení selhává pořád
- **THEN** server zkouší ukládat nejdéle 25 sekund a pak se vypne, hra hráčům nic nehlásí

### Requirement: Pole od novějšího serveru
Pole uloženého postupu, kterým server nerozumí (zapsal je novější server téže hry), MUST při každém zápisu zůstat beze změny.

#### Scenario: Pole od novějšího serveru
- **WHEN** je v uloženém postupu hráče 300 mincí a pole `pets`, kterému server nerozumí, a hráč na tomto serveru získá 20 mincí a postup se uloží
- **THEN** uložený postup má 320 mincí a pole `pets` beze změny

### Requirement: Postup před načtením
Dokud postup hráče není načtený, server MUST NOT vyhodnotit denní úkol ani ohlásit kartu nebo objev jako nové. Čísla dnešní řady, karty a objevy z té doby se zapamatují a po načtení se započtou. Denní odměnu hráč SHALL dostat za jeden den nejvýš jednou.

#### Scenario: Denní úkol splněný už dříve
- **WHEN** je 30. prosince 2026 (řada 5), hráč má uloženo 500 mincí a dnešní úkol už splněný, načtení při připojení selže a hráč na lehkém stole vystřelí 15, 40 a 50 do vody
- **THEN** po povedeném načtení má 500 mincí a stejný počet splněných dnů jako předtím

#### Scenario: Denní úkol dokončený po načtení
- **WHEN** je 30. prosince 2026 (řada 5), hráč má uloženo 500 mincí a dnes vystřelené jen 15, načtení selže a hráč vystřelí 40 a 50 do vody
- **THEN** po povedeném načtení má úkol splněný, 600 mincí a o 1 splněný den víc

#### Scenario: Karta, kterou už má
- **WHEN** hráč má uloženou kartu 24, načtení při připojení selže a hráč v partii poprvé zasáhne číslem 24
- **THEN** na konci partie se u 24 neukáže „Nová karta“

#### Scenario: Nová karta během výpadku
- **WHEN** hráč nemá kartu 49, načtení při připojení selže, hráč zasáhne číslem 49 a potom se načtení povede
- **THEN** na konci partie se 49 jako nová neohlásí, ale v albu ji hráč má

### Requirement: Načtení a uložení se nepotkají
Načtení a uložení postupu téhož hráče MUST NOT běžet současně. Postup v paměti MUST NOT po načtení ukázat méně, než je uloženo.

#### Scenario: Načtení během ukládání
- **WHEN** hráč má uloženo 200 mincí, získá 30 mincí a jejich uložení ještě běží, když se spustí opakované načtení
- **THEN** po obojím ukazuje album 230 mincí a uloženo je 230 mincí
