# Proposal

## Why
Děti už sbírají mince, ale nemají za co je utratit a nevidí, jak si vedou proti ostatním. Zadání (`docs/zadani.md`, kap. 7) proto počítá s barvami moře za mince a se žebříčkem výher a mincí. Ukládání postupu je hotové, takže na něm obojí může stavět.

## What Changes
- **Barvy moře v albu:** okno Album dostane druhou záložku „Barvy moře“. Na výběr bude:
  - Modré moře, zdarma a od začátku;
  - Bonbony za 200 mincí;
  - Korálový útes za 600 mincí;
  - Perleť za 1500 mincí.

  U každé barvy je náhled mřížky (voda, zásah, potopená loď) a cena.
- **Nákup:** po klepnutí na Koupit se hra jednou zeptá („Koupit Bonbony za 200 mincí?“). Po potvrzení se mince odečtou a barva zůstane hráči natrvalo. Když mince nestačí, tlačítko je neaktivní a pod ním je „Ještě 50 mincí.“, bez hodnocení. Koupenou barvu jde kdykoli zvolit tlačítkem Použít.
- **Co barva mění:** jen vodu a mřížku na obrazovce hráče, který ji koupil, a to na lehkém a středním stole (vlastní moře i moře soupeře). Těžký stůl si nechá radar. Soupeř vidí svou vlastní barvu. Zásah, voda a potopená loď se na každé barvě dál liší tvarem i barvou.
- **Mince v rohu:** ukazují, kolik má hráč k utrácení.
- **Žebříček v zátoce:** na ostrůvku stojí tabule se dvěma sloupci:
  - „Výhry“: 10 hráčů s nejvíc výhrami ze všech serverů;
  - „Mince“: 10 hráčů s nejvíc mincemi získanými celkem.

  Utracení za barvu hráče v žebříčku neposune dolů. Jména jsou zobrazovaná jména z Robloxu. Tabule se obnovuje zhruba po minutě.
- **Seznam hráčů vpravo nahoře:** u každého hráče na serveru jsou výhry a mince získané celkem.

Do změny nepatří:
- víc stolů, stany a molo (`lobby`);
- odznaky Robloxu za objevy (`publikovani`);
- nákupy za Robux, náhodné balíčky a výměny mezi hráči;
- týdenní nebo denní žebříčky;
- vlastní pořadí hráče mimo první desítku;
- další barvy, barvy lodí nebo raket.

## Capabilities

### New Capabilities
- `barvy-more`: nabídka, nákup a volba barvy moře a to, kde se barva projeví.
- `zebricek`: tabule v zátoce, seznam hráčů na serveru a co se do žebříčku počítá.

### Modified Capabilities
- `postup-hrace`: mince v rohu ukazují zůstatek k utrácení, album má záložku Barvy moře a ukládají se i koupené a zvolené barvy.
- `hraci-stul`: podoba živého moře na lehkém a středním stole se řídí barvou, kterou si hráč zvolil.

## Impact
- **Sdílené:**
  - `Progress` získá utracené mince, koupené barvy a zvolenou barvu, a k tomu pravidla nákupu a spojení se starším uloženým stavem;
  - `SeaTheme` dostane tři nové podoby živého moře;
  - nový čistý modul `Leaderboard` (úprava řádků tabule);
  - ceny a obnovování v `Config`.
- **Server:**
  - `ProfileCore` a `ProfileService` přijmou nákup a volbu barvy (ověřené, s limitem četnosti);
  - nový `LeaderboardService`: `OrderedDataStore`, tabule v zátoce a `leaderstats`.
- **Klient:** `AlbumView` se záložkou Barvy moře a potvrzením nákupu, `Main.client` volí podobu moře podle zvolené barvy.
- **Testy:** scénáře nákupu a spojení stavu v Lune, průchody v simulaci (nákup, nedostatek mincí, odpojení po nákupu, výpadek úložiště), kontrast barev.
