# Design

## Context

- **Dnes:** `Placement.tap(ships, row, col, vertical)` na lodi loď zvedne („lifted“), jinak položí další chybějící loď (`Placement.nextLength`) ve směru z tlačítka Otočit. `Placement.preview` počítá náhled stejně.
- **Klient** (`Main.client`): stisk na vlastním moři si pamatuje `holding`, pohyb myši nebo prstu posouvá náhled (`pointerAt`), puštění na vlastním moři pošle `place`. Na lodi náhled není.
- **Server** (`TableMatch.handlers.place`): jen ve fázi rozmístění a před Hotovo (`placingMatch`), výsledek pošle jen hráči (`kind = "placed"` nebo `error`).
- **`GameLogic.shipCells`** posune loď u kraje dovnitř (počátek nejvýš `GRID_SIZE − délka + 1`).

## Goals / Non-Goals

**Goals:**
- přetažení položené lodě s náhledem a ověřením na serveru;
- stejný výpočet pro náhled a server, testovatelný v Lune.

**Non-Goals:**
- přesun po Hotovo nebo během souboje;
- přetažení lodě z mola na moře;
- změna klepnutí (zvednutí) a pokládání nových lodí.

## Decisions

1. **`Placement.move(ships, from, to, vertical)`:**
   - `from` = políčko, za které hráč loď chytil, `to` = políčko pod ukazatelem při puštění, `vertical` = směr přetahované lodě;
   - najde loď s políčkem `from`, index úchopu `i` = pořadí `from` v lodi (políčka jsou od počátku);
   - nový počátek = `to` minus `i` ve směru `vertical`, nejméně 1, a políčka podle `GameLogic.shipCells` (u kraje posun dovnitř);
   - ověří `GameLogic.fits` proti ostatním lodím (bez přesouvané);
   - vrátí nové lodě a kód: „moved“, „same“ (stejné místo), „blocked“, „bad“ (typy, mimo mřížku, `from` není na lodi);
   - loď zůstane na stejném místě v seznamu, takže „Vzít loď zpátky“ zvedá dál naposledy položenou.
2. **`Placement.movePreview(ships, from, to, vertical)`:** stejný výpočet, vrátí `{ cells, ok }` pro náhled.
3. **Úkon `move`:**
   - data `{ from = { row, col }, to = { row, col }, vertical }`, server ověří typy a celá čísla v mřížce (`rawget`, jako `place`);
   - jen přes `placingMatch`, četnost jako ostatní úkony (`Config.ACTION_COOLDOWN`);
   - „moved“ pošle `kind = "placed"`, „same“ nic, „blocked“ a „bad“ chybu `blocked`.
4. **Klient:**
   - stisk na položené lodi zapamatuje `grab = { row, col, vertical }` (směr lodě podle jejích políček);
   - tažení začne, až se ukazatel přesune na jiné políčko; do té doby je to klepnutí;
   - během tažení náhled z `movePreview`, přetahovaná loď na mřížce i na 3D stole zeslabená;
   - puštění: tažení na vlastním moři s `ok` pošle `move`, jinak nic; klepnutí bez tažení pošle `place` jako dnes (zvednutí);
   - klávesa R nebo klepnutí na Otočit během tažení přepne `grab.vertical`; směr příští lodě (`vertical`) se nemění; tlačítko Otočit je během tažení aktivní, i když jsou položené všechny lodě;
   - otevřené Nastavení, Hotovo nebo konec rozmísťování tažení zruší.
5. **Myš na počítači:** tah s levým tlačítkem, náhled sleduje myš i bez tažení jako dnes. Kamera u stolu se myší neotáčí, takže tažení s ní nekoliduje.

## Risks / Trade-offs

- **Druhý prst na Otočit** je na telefonu méně objevný. Otočit jde dál i zvednutím a novým položením.
- **Klepnutí × tažení:** malý pohyb uvnitř políčka zůstává klepnutím, tažení začne až na jiném políčku. Tím se nezmění dnešní zvedání klepnutím.
- **Odpočet 90 s:** když vyprší během tažení, server rozmístění dokončí s lodí na původním místě.

## Odchylky při implementaci

- **Seznam úkonů** tvoří `TableMatch.handlers`, `TableService` se proto neměnil. Četnost hlídá společný `ACTION_COOLDOWN`.
- **Tlačítko Otočit** během tažení ukazuje přetahovanou loď v jejím směru. Po puštění zase příští loď ve směru z doby před tažením.
- **`BoardFlat.onTap`** na vlastním moři už nepokládá. Pokládání, zvedání i přetažení řeší stisk a puštění, dřív se klepnutí na telefonu posílalo dvakrát a druhé zahodil jen limit četnosti na serveru.
- **`Placement.isVertical`** zjistí směr chycené lodě.
- **Náhled a přetahovaná loď nejsou průhledné, jen světlejší.** Moře je SurfaceGui na průhledné desce a Roblox řadí průhledné věci podle vzdálenosti středu. Průhledný náhled v řádcích 1 až 5 (dál od kamery než střed moře) se schoval pod moře a zbyl z něj jen stěžeň. Chyba byla v náhledu už od `otoceni-lode`, přetahování ji jen ukázalo častěji.
