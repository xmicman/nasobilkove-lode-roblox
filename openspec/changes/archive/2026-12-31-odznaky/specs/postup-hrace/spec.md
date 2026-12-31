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
- **THEN** vidí 24 jako běžnou a 49 jako legendární, ostatních 40 čísel šedě, Zrcadlo s barevným odznakem a textem „Na pořadí nezáleží: a × b = b × a.“ a pět šedých odznaků s otazníkem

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

### Requirement: Souhrn na konci partie
Po konci partie SHALL velký nápis kromě výsledku ukázat na jednom krátkém řádku, co hráč v této partii získal: všechny mince včetně denního úkolu, novou kartu s vzácností (při více kartách jen jejich počet), nové objevy s názvem a splněný denní úkol. Když nezískal nic nového kromě mincí, ukáže jen mince. Pod řádkem SHALL být odznaky nových objevů v pořadí jako v albu, nejvýš šest. Když žádný nový objev nezískal, žádný odznak se MUST NOT ukázat.

#### Scenario: Výhra s novou kartou a objevem
- **WHEN** hráč na lehkém stole vyhrál se 7 zásahy, poprvé zasáhl číslem 49 a poprvé získal čtverec
- **THEN** pod výsledkem vidí „+120 mincí · Nová karta: 49 (legendární) · Objev: Čtverec“ a pod tím jeden odznak Čtverec

#### Scenario: Hodně nových věcí
- **WHEN** hráč na lehkém stole vyhrál se 7 zásahy, získal 7 nových karet a objevy Zrcadlo a Soused a splnil denní úkol
- **THEN** pod výsledkem vidí „+220 mincí · 7 nových karet · Objevy: Zrcadlo, Soused · Denní úkol splněn“ a pod tím odznaky Zrcadlo a Soused v tomto pořadí

#### Scenario: Prohra bez nových věcí
- **WHEN** hráč prohrál se 3 zásahy na středním stole a nic nového nezískal
- **THEN** pod výsledkem vidí jen „+60 mincí“ a žádný odznak

## ADDED Requirements

### Requirement: Podoba odznaků
Každý ze šesti objevů SHALL mít vlastní odznak: kulatou medaili vlastní barvy se značkou. Žádné dva odznaky MUST NOT mít stejnou barvu. Odznaky MUST být nakreslené z prvků rozhraní hry, bez obrázků nahraných na Roblox, a MUST vypadat stejně na počítači, telefonu i ve webové verzi. Nezískaný objev má šedou medaili s otazníkem, která neprozradí jeho barvu ani značku.

#### Scenario: Šest různých odznaků
- **WHEN** hráč má všech šest objevů a otevře album
- **THEN** vidí šest odznaků v šesti různých barvách: Zrcadlo, Čtverec, Trojice, Proužek, Soused a Dvojitý zásah

#### Scenario: Velikost na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** každý odznak má aspoň 28 × 28 bodů a značka je v něm celá vidět
