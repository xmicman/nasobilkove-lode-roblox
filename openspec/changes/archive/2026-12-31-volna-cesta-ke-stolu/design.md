# Design

## Context

- **Souřadnice ostrůvku** (`LobbyLayout`, místní): osa lávky je `x = 0`, lávka přichází od `+z`, stan stojí na `z = -23`.
  - stoly jsou na `x = ±13.5`, `z = 0`;
  - židle jsou na `z = ±8.8` (`CHAIR_DISTANCE`), strana 1 blíž lávce;
  - paluba má poloměr `14.2 × 1.4 = 19.88`;
  - ohrada na písku má střed `(0, -2.8)` a poloměr `23.2 × 1.4 = 32.48`.
- **Molo** je dnes na `x = ±6.2`, `z = ±8.8`. Ve zkoušce zabírá čtverec s poloviční stranou `2.2 × 1.5 = 3.3` a výšku `3.75`.
- **Cedulka** stojí na `x = ±6.5`, `z = 0`, deska je široká 6 studů napříč.
- **`buildMolo`** postaví molo na podlahu ve výšce paluby (`placeOnFloor`) a vypne kolize jen lodím, dřevo kolize má.

## Goals / Non-Goals

**Goals:**
- cesta od lávky ke každé židli bez překážky;
- molo jasně patří ke své židli;
- automatická kontrola cesty v Lune.

**Non-Goals:**
- přesun stolů, židlí, cedulek nebo stanu;
- změna modelu mola nebo ubývání lodí.

## Decisions

1. **Cesta k sedadlu** (`LobbyLayout.seatPaths(layout)`):
   - pro každou židli lomená čára ze dvou úseků:
     - po ose chodníku od konce lávky na palubě `(0, 19.88)` do `(0, zŽidle)`;
     - napříč ke stolu do `(±(tableX − 4), zŽidle)`, tedy k okraji stolu s židlí;
   - šířka cesty `Config.LOBBY.pathWidth = 4`;
   - šikmá přímka by u strany 2 (`z = -8.8`) vedla přes stůl, proto lomená.
2. **Poloha mola:**
   - `moloX = 24.5`, `z = ±PLATE_Z` (±3.6) jako střed moře jeho strany, natočení jako dnes;
   - molo je za stolem srovnané s polovinou desky své strany; první verze ve řadě židle (`z = ±8.8`) při zkoušce působila nesrovnaně;
   - mezi oběma moly zůstane mezera 0,6 studu;
   - molo strany 2 je otočené o půl otáčky (`yaw − π/2` místo `yaw + π/2`), takže lodě obou mol míří proti sobě;
   - nejbližší roh mola je od středu ostrůvku aspoň `19.88 + 1`, takže je celé mimo palubu a jejích sloupků;
   - nejvzdálenější roh je od středu ohrady nejvýš `32.48 − 0.5`, takže je uvnitř ohrady;
   - číslo je laditelné v `Config`; test ověří obě meze, kdyby se změnilo.
3. **Na zemi:**
   - `buildMolo` pošle paprsky dolů z výšky 20 nad molem, ze středu a ze čtyř rohů (`Workspace:Raycast`, filtr vylučuje postavy, stůl a samotné molo, jen `CanCollide` díly);
   - spodek mola se postaví na nejnižší zásah, takže na svahu se kraj zaboří, ale nevisí; když paprsky nic nenajdou, zůstane výška paluby jako dnes a do výstupu se zapíše `warn`.
4. **Průchozí molo:** `CanCollide = false` všem dílům mola, `CanQuery` zůstává. Lodě už kolize nemají.
5. **Pohled ze židle:** kamera u stolu se dívá podél osy `z` přes desku. Molo je za stolem 7 studů od jeho okraje, do strany od osy pohledu hráče. Ověří se ve Studiu.
6. **Test volné cesty** (`tests/lobby.luau`):
   - každý úsek cesty se převede na kvádr (šířka 4, výška 6) v souřadnicích zátoky;
   - kvádr se porovná se stávajícími překážkami testu (stoly s židlemi, mola, stany, cedulky) funkcí `overlaps`;
   - výjimkou je jen stůl s cílovou židlí, ke kterému cesta končí (úsek končí na jeho okraji);
   - 12 cest × 2 úseky, chyba vypíše jméno cesty a překážky.

## Risks / Trade-offs

- **Molo na písku je dál od chodníku.** Ze stolu je vidět, ale hůř z lávky. Přijatelné, protože překážení je horší.
- **Písek pod molem nemusí být rovný.** Nejnižší z pěti zásahů: na svahu se jeden kraj mola zaboří do písku. Zkouška ukáže, jestli to vadí.
- **Průchozí dřevo** může působit zvláštně, když hráč projde molem. U dětské hry je důležitější, aby se nikdo nezasekl.
