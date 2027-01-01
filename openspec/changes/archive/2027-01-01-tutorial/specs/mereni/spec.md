## MODIFIED Requirements

### Requirement: Události partie
Server SHALL posílat vlastní události: `ZacatekPartie` a `KonecPartie` s obtížností a soupeřem (počítač, nebo hráč), `OdchodUprostred` s obtížností, soupeřem a fází (rozmísťování, nebo souboj), `ChybnyVysledek` s počtem za partii a obtížností, `OtevreniAlba` a `Tutorial` s tím, jak skončil a odkud se spustil. Událostí MUST být nejvýš 6 názvů a každá nejvýš 3 vlastní pole. Počet chybných výsledků a otevření alba hlásí klient a server je MUST ověřit.

#### Scenario: Partie s počítačem
- **WHEN** hráč u středního stolu začne hru s počítačem a dohraje ji
- **THEN** odejde `ZacatekPartie` a `KonecPartie` s poli „Obtížnost - 2“ a „Soupeř - počítač“

#### Scenario: Odchod při souboji
- **WHEN** hráč v souboji dvou hráčů u těžkého stolu klepne na Odejít
- **THEN** odejde `OdchodUprostred` s poli „Obtížnost - 3“, „Soupeř - hráč“ a „Fáze - souboj“, `KonecPartie` za něj ne

#### Scenario: Chybné výsledky
- **WHEN** hráč v partii třikrát napíše chybný výsledek a partie skončí
- **THEN** odejde jedna událost `ChybnyVysledek` s hodnotou 3, tah ani mince se tím nezmění

#### Scenario: Podvržené hlášení
- **WHEN** klient pošle počet chybných výsledků -5, text „abc“, 100 000, nebo druhé hlášení za stejnou partii
- **THEN** server hlášení zahodí a nic nepošle

#### Scenario: Album
- **WHEN** hráč 5× za 2 sekundy otevře album
- **THEN** odejde nejvýš jedna událost `OtevreniAlba`

#### Scenario: Dokončený tutoriál
- **WHEN** nový hráč dokončí tutoriál krokem s trefou
- **THEN** odejde jedna událost `Tutorial` s poli „Konec - dokončený“ a „Spuštění - nový hráč“ a trychtýř první hry má stejné kroky jako bez tutoriálu

#### Scenario: Zavřený z Nastavení
- **WHEN** hráč zapne tutoriál v Nastavení a pak ho zavře křížkem
- **THEN** odejde `Tutorial` s poli „Konec - zavřený“ a „Spuštění - Nastavení“

#### Scenario: Nedokončený
- **WHEN** nový hráč dohraje první partii bez zásahu lodě
- **THEN** odejde `Tutorial` s poli „Konec - nedokončený“ a „Spuštění - nový hráč“

### Requirement: Soukromí měření
Události MUST NOT obsahovat jména, ID, čísla výstřelů, mince, výhry ani jiné výsledky hráče. Pole mají jen kódy obtížnosti, soupeře, fáze a konce a spuštění tutoriálu. Nic MUST NOT odejít mimo Roblox.

#### Scenario: Obsah polí
- **WHEN** se projdou všechny události ze simulace 6 partií a tří tutoriálů
- **THEN** každé pole je jedna z hodnot „Obtížnost - 1/2/3“, „Soupeř - počítač/hráč“, „Fáze - rozmísťování/souboj“, „Konec - dokončený/zavřený/nedokončený“ a „Spuštění - nový hráč/Nastavení“
