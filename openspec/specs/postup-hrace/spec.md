# postup-hrace Specification

## Purpose
Co hráč během partie získá, jak se to uloží a jak se to ukáže na konci partie a v albu. Výpočet odměn je v `odmeny`.

## Requirements

### Requirement: Mince za partii
Server SHALL hráči po každém jeho výstřelu připsat 10 mincí za každé zasažené políčko a po výhře 50 mincí, vše vynásobené stolem (lehký 1×, střední 2×, těžký 3×). Platí stejně proti počítači i proti hráči. Za výstřely, které za hráče udělal počítač, a za výhru, kterou za něj dohrál počítač, MUST NOT dostat nic. Počet výher SHALL vzrůst o 1 po každé výhře hráče.

#### Scenario: Zásah na středním stole
- **WHEN** hráč na středním stole vystřelí 24 a zasáhne 2 políčka
- **THEN** má o 40 mincí víc

#### Scenario: Výhra proti počítači na těžkém stole
- **WHEN** hráč na těžkém stole potopí poslední loď počítače jedním zásahem
- **THEN** dostane 30 mincí za zásah a 150 za výhru a má o 1 výhru víc

#### Scenario: Za hráče hrál počítač
- **WHEN** hráči třikrát propadl tah a počítač za něj pak partii vyhrál
- **THEN** za výstřely počítače ani za výhru nedostane nic, mince z vlastních zásahů mu zůstanou

### Requirement: Karty v albu
Hráč SHALL získat kartu čísla při prvním výstřelu tím číslem, který něco zasáhl. Každé ze 42 čísel tabulky má jednu kartu. Kartu, kterou už má, MUST NOT dostat znovu.

#### Scenario: První zásah číslem
- **WHEN** hráč nemá kartu 24 a číslem 24 zasáhne loď
- **THEN** získá kartu 24 s vzácností běžná

#### Scenario: Voda kartu nedá
- **WHEN** hráč vystřelí 49 a nic nezasáhne
- **THEN** kartu 49 nezíská

#### Scenario: Karta už je v albu
- **WHEN** hráč má kartu 24 a znovu číslem 24 zasáhne loď
- **THEN** počet jeho karet se nezmění a na konci partie se 24 neukáže jako nová

### Requirement: Objevy
Hráč SHALL získat objev, na který dosáhl kterýkoli jeho výstřel, nejvýš jednou. Během partie se o objevech MUST NOT mluvit, pojmenují se až v souhrnu na konci partie.

#### Scenario: Nový objev
- **WHEN** hráč, který ještě nemá žádný objev, vystřelí 36
- **THEN** získá zrcadlo, čtverec a trojici a během partie o nich nevidí žádnou zprávu

#### Scenario: Objev podruhé
- **WHEN** hráč má zrcadlo a vystřelí 48
- **THEN** žádný nový objev nezíská

### Requirement: Denní úkol během hry
Server SHALL každý den v UTC počítat různá čísla dnešní řady, která hráč vystřelil, ať zasáhla, nebo ne. Po třetím různém čísle je úkol splněný: počet splněných dnů vzroste o 1 a hráč dostane 100 mincí, za každý sedmý splněný den 400. Jeden den MUST jít splnit jen jednou. Další den se počítá znovu od nuly.

#### Scenario: Splnění
- **WHEN** je 30. prosince 2026 (řada 5) a hráč vystřelí 15, 15, 40 a 50
- **THEN** po čísle 50 je úkol splněný a hráč dostane 100 mincí

#### Scenario: Číslo mimo řadu
- **WHEN** je 30. prosince 2026 a hráč vystřelí 15, 40 a 21
- **THEN** úkol splněný není, má 2 ze 3

#### Scenario: Podruhé týž den
- **WHEN** hráč dnes úkol splnil a vystřelí další 3 čísla dnešní řady
- **THEN** mince ani splněné dny se nezmění

### Requirement: Souhrn na konci partie
Po konci partie SHALL velký nápis kromě výsledku ukázat na jednom krátkém řádku, co hráč v této partii získal: všechny mince včetně denního úkolu, novou kartu s vzácností a jejím důvodem (při více kartách jen jejich počet), nové objevy s názvem a splněný denní úkol. Když nezískal nic nového kromě mincí, ukáže jen mince. Pod řádkem SHALL být odznaky nových objevů v pořadí jako v albu, nejvýš šest. Když žádný nový objev nezískal, žádný odznak se MUST NOT ukázat.

#### Scenario: Výhra s novou kartou a objevem
- **WHEN** hráč na lehkém stole vyhrál se 7 zásahy, poprvé zasáhl číslem 49 a poprvé získal čtverec
- **THEN** pod výsledkem vidí „+120 mincí · Nová karta: 49, legendární (jen 1 místo) · Objev: Čtverec“ a pod tím jeden odznak Čtverec

#### Scenario: Hodně nových věcí
- **WHEN** hráč na lehkém stole vyhrál se 7 zásahy, získal 7 nových karet a objevy Zrcadlo a Soused a splnil denní úkol
- **THEN** pod výsledkem vidí „+220 mincí · 7 nových karet · Objevy: Zrcadlo, Soused · Denní úkol splněn“ a pod tím odznaky Zrcadlo a Soused v tomto pořadí

#### Scenario: Prohra bez nových věcí
- **WHEN** hráč prohrál se 3 zásahy na středním stole a nic nového nezískal
- **THEN** pod výsledkem vidí jen „+60 mincí“ a žádný odznak

#### Scenario: Běžná nová karta
- **WHEN** hráč prohrál se 2 zásahy na lehkém stole a poprvé zasáhl číslem 24
- **THEN** pod výsledkem vidí „+20 mincí · Nová karta: 24, běžná (4 místa)“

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

### Requirement: Výpadek ukládání
Když uložený stav nejde načíst nebo uložit, hra SHALL běžet dál beze změny a hráči MUST NOT nic hlásit. Odměny se drží v paměti serveru a načtení i uložení se zkouší znovu. Uložený stav MUST NOT přepsat prázdným nebo starším stavem. Co hráč získal během výpadku, se po úspěšném načtení přičte.

#### Scenario: Načtení selže
- **WHEN** hráč má uloženo 500 mincí, načtení při připojení selže, hráč získá 40 mincí a další pokus o načtení se povede
- **THEN** má 540 mincí

#### Scenario: Studio bez přístupu k ukládání
- **WHEN** hra běží ve Studiu bez zapnutého přístupu k API
- **THEN** partie i odměny v souhrnu fungují a ve výstupu je jen upozornění pro vývojáře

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

### Requirement: Podoba odznaků
Každý ze šesti objevů SHALL mít vlastní odznak: kulatou medaili vlastní barvy se značkou. Žádné dva odznaky MUST NOT mít stejnou barvu. Odznaky MUST být nakreslené z prvků rozhraní hry, bez obrázků nahraných na Roblox, a MUST vypadat stejně na počítači, telefonu i ve webové verzi. Nezískaný objev má šedou medaili s otazníkem, která neprozradí jeho barvu ani značku.

#### Scenario: Šest různých odznaků
- **WHEN** hráč má všech šest objevů a otevře album
- **THEN** vidí šest odznaků v šesti různých barvách: Zrcadlo, Čtverec, Trojice, Proužek, Soused a Dvojitý zásah

#### Scenario: Velikost na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** každý odznak má aspoň 28 × 28 bodů a značka je v něm celá vidět

### Requirement: Detail karty
Klepnutí na získanou kartu v albu SHALL otevřít detail s číslem, vzácností, malou tabulkou 10 × 10 s vyznačenými políčky čísla, větou o počtu míst a vzácnosti a pod ní příklady, každý zvlášť. Klepnutí na nezískanou kartu MUST ukázat jen výzvu k zásahu, bez vzácnosti a bez políček. Žádný text MUST NOT obsahovat dvě „=“. Detail zavře křížek i klepnutí mimo něj.

#### Scenario: Legendární karta
- **WHEN** hráč s kartou 49 na ni klepne
- **THEN** vidí „49“, „legendární“, v tabulce vyznačené [7,7], větu „49 je v tabulce jen na 1 místě. Proto je legendární.“ a pod ní „7 × 7“

#### Scenario: Běžná karta
- **WHEN** hráč s kartou 24 na ni klepne
- **THEN** vidí vyznačené [3,8], [4,6], [6,4] a [8,3], větu „24 je v tabulce na 4 místech. Proto je běžná.“ a příklady „3 × 8“, „4 × 6“, „6 × 4“ a „8 × 3“

#### Scenario: Nezískaná karta
- **WHEN** hráč bez karty 49 na ni klepne
- **THEN** vidí jen šedé „49“ a „Tref loď číslem 49 a získáš tuhle kartu.“, žádnou vzácnost ani vyznačené políčko

#### Scenario: Zavření
- **WHEN** hráč s otevřeným detailem klepne mimo něj
- **THEN** detail se zavře a album zůstane otevřené na záložce Album

### Requirement: Vysvětlení v albu
Záložka Album SHALL mít nahoře větu, jak kartu získat, s počtem karet hráče. Vysvětlivka vzácností MUST NOT v albu být, důvod vzácnosti ukazuje detail karty. Karty MUST jít otevřít klepnutím a mít na telefonu dotykovou plochu aspoň 44 × 44 bodů včetně mezery. Celé album MUST zůstat vidět bez posouvání.

#### Scenario: Úvodní věta a vzácnosti
- **WHEN** hráč se 3 kartami otevře album
- **THEN** nahoře vidí „Tref loď číslem a získáš jeho kartu. Máš 3 ze 42.“ a žádné štítky „běžná: 4 místa“ ani jiné vzácnosti s počtem míst

#### Scenario: Dotyk karty na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** každá karta má dotykovou plochu aspoň 44 × 44 bodů včetně mezery a úvodní věta i všech 42 karet je vidět bez posouvání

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

### Requirement: Dny a výhry jako štítky v albu
Album SHALL ukázat splněné dny a výhry jako dva štítky vedle sebe: ikonu, velké číslo a krátký popisek. Splněné dny MUST mít modrý štítek s kalendářem se zaškrtnutím, výhry zlatý štítek s pohárem. Číslo MUST mít oddělené tisíce jako mince (česky „1 250“, anglicky „1,250“). Na telefonu na šířku 667 × 375 MUST být oba štítky celé vidět bez posouvání.

#### Scenario: Album s dny a výhrami
- **WHEN** hráč se 4 splněnými dny a 12 výhrami otevře album v češtině
- **THEN** vidí modrý štítek s kalendářem, číslem 4 a popiskem „splněné dny“ a vedle něj zlatý štítek s pohárem, číslem 12 a popiskem „výhry“

#### Scenario: Velké číslo a angličtina
- **WHEN** hráč s 1250 výhrami má zvolenou angličtinu
- **THEN** zlatý štítek ukazuje „1,250“ a popisek „wins“

#### Scenario: Telefon
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** oba štítky jsou celé vidět vedle sebe pod denním úkolem a nepřekrývají ho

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
