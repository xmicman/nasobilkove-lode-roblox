## ADDED Requirements

### Requirement: Popisy objevů pro druhou třídu
Popisy objevů SHALL být krátké věty s čísly, kterým rozumí dítě ve 2. třídě. MUST NOT obsahovat písmena místo čísel (a × b) ani slovo „prvočíslo“ či „prime“. Zrcadlo: „3 × 8 je stejně jako 8 × 3.“ Čtverec: „Vystřel číslo, kde násobíš stejná čísla, třeba 5 × 5.“ Proužek: „Vystřel 2, 3, 5 nebo 7.“ Angličtina stejně jednoduše. Názvy a pravidla objevů se nemění.

#### Scenario: Zrcadlo v albu
- **WHEN** hráč s objevem Zrcadlo otevře album v češtině
- **THEN** u Zrcadla stojí „3 × 8 je stejně jako 8 × 3.“

#### Scenario: Proužek anglicky
- **WHEN** hráč s objevem Proužek otevře album v angličtině
- **THEN** u Proužku (Stripe) stojí „Fire 2, 3, 5 or 7.“

#### Scenario: Čtverec
- **WHEN** hráč s objevem Čtverec otevře album v češtině
- **THEN** u Čtverce stojí „Vystřel číslo, kde násobíš stejná čísla, třeba 5 × 5.“

#### Scenario: Pravidlo se nemění
- **WHEN** hráč poprvé vystřelí 7
- **THEN** získá objev Proužek stejně jako dřív, po výstřelu 9 ho nezíská

## MODIFIED Requirements

### Requirement: Album mimo stůl
Hráč, který nesedí u stolu, SHALL mít vlevo nahoře tlačítko Album a vedle něj mince, které má k utrácení. Album má dvě záložky, Album a Barvy moře. Záložka Album MUST ukázat:
- všech 42 karet: získané s vzácností, nezískané jen jako šedé číslo bez vzácnosti;
- šest objevů s odznakem: získané s názvem a vysvětlením, nezískané jako šedý odznak a otazník;
- dnešní úkol s postupem;
- počet splněných dnů a výher.

Dokud hráč sedí u stolu, tlačítko Album ani okno alba se MUST NOT ukazovat.

#### Scenario: Otevření alba
- **WHEN** hráč s kartami 24 a 49 a objevem zrcadlo klepne na Album
- **THEN** vidí 24 jako běžnou a 49 jako legendární, ostatních 40 čísel šedě, Zrcadlo s barevným odznakem a textem „3 × 8 je stejně jako 8 × 3.“ a pět šedých odznaků s otazníkem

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
