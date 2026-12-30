# Proposal

## Why
Barevné bubliny pocházejí z pop-itu, který děti mačkají v ruce. V Robloxu nic neznamenají: barva sloupců odvádí pozornost od toho, kde je voda, zásah a loď. Moře má na první pohled vypadat jako moře.

## What Changes
- Obě desky ukazují vodní mřížku místo bublin. Barva políčka znamená jen jeho stav nebo nápovědu podle obtížnosti stolu (zesvětlení na lehkém stole přidá `lehky-stul-bez-pocitani`), nikdy řádek nebo sloupec.
- Lehký a střední stůl mají živé moře, těžký stůl radar. Vzhled ukazují `reference/04-zive-more.png` a `reference/05-radar.png`.
- Potopená loď soupeře se ukáže jako vrak hned po potopení, ne až po konci partie.
- Stejný vzhled má plochá mřížka na telefonu.
- Do změny nepatří: nápověda a ovládání lehkého stolu (změna `lehky-stul-bez-pocitani`), střely, výbuchy, zrcadlo a zvuky (viz `docs/more-a-efekty.md`).

## Capabilities

### New Capabilities
Žádné.

### Modified Capabilities
- `hraci-stul`: přibývá vzhled moře, jeho podoba podle stolu a vrak potopené lodě

## Impact
- **Klient:** nový `SeaSurface` kreslí hladinu na desku. `Board3D` přestane hledat koule a značky z modelů nahradí stavem políčka. `BoardFlat` dostane stejné barvy.
- **Sdílené:** nový `SeaTheme` s barvami obou podob, otestovaný v Lune. `BoardModel` a pravidla se nemění.
- **Modely:** `stul` je bez koulí. `policko`, `voda`, `potopena`, `mireni`, `mezisoucet` a `zakaz` se přestanou používat, soubory zatím zůstanou.
- **Server:** beze změny.
