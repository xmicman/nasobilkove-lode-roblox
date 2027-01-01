## MODIFIED Requirements

### Requirement: Tabule v zátoce
Server SHALL postavit na ostrůvku tabuli ve stylu tabulí zátoky s pohárem v medailonu a sloupci „Výhry“ a „Mince“ v jazyce hráče. V každém je nejvýš 10 hráčů ze všech serverů hry od nejvyššího čísla, s pořadím a jménem z Robloxu vlevo a číslem vpravo. Čísla MUST být pod sebou zarovnaná doprava. Hráč s 0 se ve sloupci MUST NOT objevit. Tabule MUST stát čelem ke startu, mimo záběr hráče u stolu, a MUST NOT blikat ani se hýbat. Ručně postavenou `Zebricek` server MUST NOT stavět znovu.

#### Scenario: Plná tabule
- **WHEN** ve hře je 15 hráčů s výhrami 1 až 15
- **THEN** sloupec Výhry ukazuje pořadí 1 až 10 s výhrami 15 až 6

#### Scenario: Zarovnaná čísla
- **WHEN** ve sloupci Mince je „1. Ema“ s 3 250 a „2. Tomas_2019“ s 1 380
- **THEN** jména začínají pod sebou vlevo a čísla „3 250“ a „1 380“ končí pod sebou vpravo

#### Scenario: Málo hráčů
- **WHEN** výhru má zatím jen jeden hráč a mince tři hráči
- **THEN** ve sloupci Výhry je jeden řádek a ve sloupci Mince tři

#### Scenario: Pohled od stolu
- **WHEN** hráč sedí na `Seat1` nebo na `Seat2` a míří na moře soupeře
- **THEN** tabuli nevidí a deska zůstává celá vidět

#### Scenario: Tabule v angličtině
- **WHEN** hráč s angličtinou přijde k tabuli
- **THEN** vidí anglický nadpis a nadpisy sloupců, jména a čísla jsou stejná jako u hráče s češtinou

#### Scenario: Ze startu
- **WHEN** se hráč objeví na místě startu
- **THEN** vidí tabuli zepředu a přečte nadpis i řádky, aniž by šel blíž

### Requirement: Seznam hráčů na serveru
Server SHALL v seznamu hráčů vpravo nahoře ukázat u každého hráče na serveru jeho výhry a mince získané celkem a změnit je hned po každé změně. Sloupce jsou společné pro všechny hráče, proto MUST mít názvy bez jazyka: „🏆“ pro výhry a „💰“ pro mince. Název MUST NOT obsahovat emoji, které Roblox neumí nakreslit, třeba „🪙“. Do seznamu MUST NOT dávat nic jiného z postupu.

#### Scenario: Zásah
- **WHEN** hráč na středním stole zasáhne 2 políčka
- **THEN** v seznamu hráčů má hned o 40 mincí víc

#### Scenario: Nákup
- **WHEN** hráč se 700 mincemi koupí Korálový útes
- **THEN** v seznamu hráčů má dál 700 mincí

#### Scenario: Názvy sloupců
- **WHEN** na serveru hraje hráč s češtinou a hráč s angličtinou
- **THEN** oba vidí v seznamu hráčů sloupce „🏆“ a „💰“

### Requirement: Výsledek hráče na tabuli
Dole na tabuli žebříčku SHALL být zelený řádek s výhrami a mincemi hráče, který se dívá, podle jeho hodnot v seznamu hráčů, jen ikony a čísla bez oslovení „Ty:“ a bez oddělovací tečky, text svisle uprostřed pruhu. Mince MUST mít ikonu „💰“, ne „🪙“. Každý hráč MUST vidět svůj řádek. Řádek MUST NOT prozradit výsledky jiného hráče, než jaké už ukazuje seznam hráčů.

#### Scenario: Dva hráči u tabule
- **WHEN** hráč A s 5 výhrami a 120 mincemi a hráč B s 0 výhrami a 30 mincemi stojí u tabule
- **THEN** A vidí dole „🏆 5    💰 120“ (mezi výhrami a mincemi jen mezera, bez tečky) a B „🏆 0    💰 30“

#### Scenario: Nová výhra
- **WHEN** hráč A vyhraje partii a má 6 výher
- **THEN** jeho řádek dole ukáže 6 nejpozději do 2 sekund, sloupce nahoře se obnoví jako dosud
