# Proposal

## Why
V zátoce je dnes jediný stůl. Zadání (`docs/zadani.md`, kap. 3) chce víc stolů od každé obtížnosti. U stolu má být vidět, jestli tam někdo čeká, a lodě se mají brát z mola u stolu. Když přijde víc hráčů, dnes čekají na jediný stůl a obtížnost se nedá vybrat chůzí.

## What Changes
- **Tři ostrůvky s lávkami:**
  - uprostřed zůstane dnešní ostrůvek se stromem, majákem a tabulí žebříčku, hráč tu začíná;
  - kolem něj jsou tři menší ostrůvky, Lehký, Střední a Těžký, spojené se středem dřevěnými lávkami;
  - na každém stojí naproti lávce stan s nápisem obtížnosti („Lehký stůl, čísla jsou vidět“, „Střední stůl, mince 2×“, „Těžký stůl, mince 3×“) a po stranách chodníku k němu dva stoly. Celkem je tedy 6 stolů.
- **Cedulka u stolu:** z lávky i z ostrůvku je u každého stolu vidět, co se u něj děje. Jmen se neukazují.
  - „Volno“: nikdo nesedí;
  - „Čeká hráč. Přisedni si!“: sedí jeden a nehraje;
  - „Hraje s počítačem“: sedí jeden a hraje s počítačem;
  - „Hraje se“: sedí dva.
- **Molo s loděmi:** u každé židle je malé molo se třemi loděmi. Jak hráč při rozmísťování pokládá lodě, na jeho molu ubývají. Po konci partie se lodě vrátí.
- **Moře na deskách:** všech 6 stolů má na prázdných deskách moře v podobě své obtížnosti (radar u těžkého).
- Usednutí, partie, odchod, odveta a den a noc fungují u každého stolu stejně jako dnes.

Do změny nepatří:
- přecházení mezi servery nebo hledání soupeře;
- sledování cizí partie;
- jména hráčů na cedulkách;
- nové obtížnosti nebo jiný počet stolů podle počtu hráčů;
- čluny nebo plavání mezi ostrůvky.

## Capabilities

### New Capabilities
- `lobby`: rozložení zátoky (střed, tři ostrůvky, lávky, stany), cedulky u stolů a mola s loděmi.

### Modified Capabilities
- `hraci-stul`: server místo jednoho stolu staví šest, dva od každé obtížnosti. Ručně postavený stůl zůstává beze změny.
- `prostredi`: zátoka má čtyři ostrůvky spojené lávkami, pohyb a začátek hry se týkají všech.

## Impact
- **Sdílené:**
  - nový čistý modul `LobbyLayout`: polohy ostrůvků, lávek, stanů, stolů, mol a cedulek z `Config`;
  - nový čistý modul `TableSign`: text cedulky podle obsazení a stavu partie;
  - rozměry a vzdálenosti v `Config`.
- **Server:**
  - `EnvironmentService` postaví střed, tři ostrůvky a lávky a ohradí okraje;
  - `TableService` postaví šest stolů s obtížností v atributu `Level`, cedulky a mola a hlídá všechna sedadla;
  - `MatchService` dá cedulce a molu stav partie;
  - `LeaderboardService` postaví tabuli na středním ostrůvku.
- **Klient:** prázdné moře je lehčí verze (12 desek místo 2), cedulka stolu se skryje, když u něj hráč sedí. Kamera a obrazovka zůstanou.
- **Testy:** rozložení v Lune (nic se nepřekrývá, lávky vedou na ostrůvky, židle stojí na palubě), texty cedulky ve `scenare.json`, v simulaci více stolů najednou.
