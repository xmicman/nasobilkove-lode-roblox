## ADDED Requirements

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
Záložka Album SHALL mít nahoře větu, jak kartu získat, s počtem karet hráče a u každé vzácnosti důvod, na kolika místech tabulky číslo je. Karty MUST jít otevřít klepnutím a mít na telefonu dotykovou plochu aspoň 44 × 44 bodů včetně mezery. Celé album MUST zůstat vidět bez posouvání.

#### Scenario: Úvodní věta a vzácnosti
- **WHEN** hráč se 3 kartami otevře album
- **THEN** nahoře vidí „Tref loď číslem a získáš jeho kartu. Máš 3 ze 42.“ a u vzácností „běžná: 4 místa“, „neobvyklá: 3 místa“, „epická: 2 místa“ a „legendární: 1 místo“

#### Scenario: Dotyk karty na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** každá karta má dotykovou plochu aspoň 44 × 44 bodů včetně mezery a úvodní věta, vzácnosti i všech 42 karet je vidět bez posouvání

## MODIFIED Requirements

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
