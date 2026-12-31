# Proposal

## Why

Při zkoušce 31. 12. 2026 dítě nevědělo, co znamená tlačítko „Vodorovně“. Tlačítko navíc neukazuje, že jde o směr příští lodě. Obrázek lodě, která je na řadě, je srozumitelný i bez čtení a funguje v každém jazyce.

Hráč navíc před položením nevidí, kde přesně loď bude ležet: loď u kraje se posune dovnitř a na zakázané místo se nepoloží. Průhledná loď pod myší nebo pod prstem to ukáže dopředu (požadavek z 31. 12. 2026).

## What Changes

- **Obrázek místo slova:** tlačítko směru ukáže kruhovou šipku a obrázek lodě, která je na řadě, ve správné délce a směru. Slova „Vodorovně“ a „Svisle“ ze hry zmizí.
- **Klepnutí** loď na obrázku plynule otočí o 90°. S „Efekty: méně“ se otočí hned.
- **Směr na obrázku** odpovídá tomu, jak loď bude ležet na obrazovce, na ploché mřížce i na 3D stole a z obou židlí.
- **Obrázek sleduje lodě:**
  - po položení lodě ukáže další loď ve stejném směru;
  - po zvednutí lodě ukáže tu, kterou příští klepnutí položí;
  - když jsou položené všechny lodě, je tlačítko neaktivní.
- **Náhled lodě:**
  - na počítači je pod myší nad vlastním mořem průhledná loď, kterou příští klepnutí položí, přesně na políčkách, kam se položí;
  - na telefonu je náhled vidět, dokud prst drží na moři, a posouvá se s prstem; loď se položí až po puštění;
  - puštění mimo vlastní moře nic nepoloží;
  - krátké klepnutí položí loď hned, jako dnes;
  - na zakázaném místě je náhled červený a klepnutí loď nepoloží;
  - nad položenou lodí náhled není, klepnutí ji zvedne jako dnes;
  - platí na ploché mřížce i na 3D stole.
- **Krátký název „Otočit“:** pro jazykové verze, testy a simulaci. Na tlačítku je vidět, když se vejde vedle obrázku.
- **Dotyková plocha** aspoň 44 × 44 bodů.
- **Beze změny:** pravidla pokládání, server ani zpráva `place`. Na 3D stole se loď položí po puštění, ne po stisku.
- **Mimo rozsah:** otáčení už položené lodě. Hráč ji zvedne, otočí obrázek a položí znovu.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `prubeh-partie`: nové požadavky „Tlačítko Otočit“ a „Náhled lodě“.
- `automaticke-testy`: „Co hráč vidí“, scénář s tlačítkem Otočit místo Vodorovně.

## Impact

- **Klient:**
  - `src/client/MatchPanel.luau` (tlačítko `Direction` s obrázkem);
  - nový `src/client/ShipIcon.luau` (kreslení a otočení);
  - `src/client/MatchMessages.luau` (`buttons`: název „Otočit“ a popis lodě);
  - `src/client/Texts.luau` (`ROTATE` místo `HORIZONTAL`/`VERTICAL`);
  - `src/client/Main.client.luau` (`onDirection`, předání délky a efektů, stisk, pohyb a puštění nad vlastním mořem);
  - `src/client/BoardFlat.luau` a `src/client/SeaSurface.luau` (políčko pod bodem obrazovky, vzhled náhledu);
  - `src/client/Board3D.luau` (průhledná loď).
- **Sdílené moduly:** `src/shared/Placement.luau` (`Placement.preview`, bez Roblox API).
- **Konfigurace:** `src/shared/Config.luau` (`ROTATE_SECONDS`).
- **Testy:** `tests/messages.luau`, `tests/simulace.luau`, `tests/texts.luau`, `tests/run.luau` a `tests/scenare.json` (sekce `nahled`).
- **Server:** beze změny.
