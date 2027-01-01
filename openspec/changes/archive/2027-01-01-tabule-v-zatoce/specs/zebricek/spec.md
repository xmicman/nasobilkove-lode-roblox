## MODIFIED Requirements

### Requirement: Tabule v zátoce
Server SHALL postavit na ostrůvku tabuli ve stylu tabulí zátoky s pohárem v medailonu a dvěma sloupci: „Výhry“ a „Mince“, nadpisy v jazyce hráče. V každém je nejvýš 10 hráčů ze všech serverů hry od nejvyššího čísla, s pořadím, jménem z Robloxu a číslem. Hráč s 0 se ve sloupci MUST NOT objevit. Tabule MUST stát čelem k místu startu, MUST NOT být v záběru hráče u stolu a MUST NOT blikat ani se hýbat. Ručně postavenou `Zebricek` server MUST NOT stavět znovu.

#### Scenario: Plná tabule
- **WHEN** ve hře je 15 hráčů s výhrami 1 až 15
- **THEN** sloupec Výhry ukazuje pořadí 1 až 10 s výhrami 15 až 6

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

## ADDED Requirements

### Requirement: Výsledek hráče na tabuli
Dole na tabuli žebříčku SHALL být zelený řádek s výhrami a mincemi hráče, který se dívá, podle jeho hodnot v seznamu hráčů. Každý hráč MUST vidět svůj řádek. Řádek MUST NOT prozradit výsledky jiného hráče, než jaké už ukazuje seznam hráčů.

#### Scenario: Dva hráči u tabule
- **WHEN** hráč A s 5 výhrami a 120 mincemi a hráč B s 0 výhrami a 30 mincemi stojí u tabule
- **THEN** A vidí dole „Ty: 🏆 5 · 🪙 120“ a B „Ty: 🏆 0 · 🪙 30“

#### Scenario: Nová výhra
- **WHEN** hráč A vyhraje partii a má 6 výher
- **THEN** jeho řádek dole ukáže 6 nejpozději do 2 sekund, sloupce nahoře se obnoví jako dosud
