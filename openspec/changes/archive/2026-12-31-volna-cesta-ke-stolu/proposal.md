# Proposal

## Why

Při hraní 31. 12. 2026 se ukázalo, že mola s loděmi stojí mezi chodníkem a židlemi a překážejí při příchodu ke stolu. Molo je dnes na `moloX = 6.2` od osy lávky, stůl na `tableX = 13.5`, takže molo leží přesně v cestě z chodníku k židli.

## What Changes

- **Volná cesta:** od lávky ke každé ze 12 židlí vede volná cesta široká aspoň 4 study. Nestojí v ní molo, cedulka, stan, stůl ani jiný předmět ze zátoky.
- **Molo za stolem:**
  - stojí za stolem na straně dál od chodníku, srovnané se stolem: naproti polovině desky, kde je moře jeho strany, takže je jasné, ke které židli patří; lodě obou mol stolu míří proti sobě (upřesněno 31. 12. 2026 podle zkoušky);
  - může stát na písku za okrajem paluby, uvnitř ohrady ostrůvku.
- **Molo stojí na zemi:**
  - jeho spodek leží na písku nebo palubě pod ním, nevisí ve vzduchu;
  - nepřekrývá sloupky paluby, stůl, židli ani stan.
- **Molem jde projít:** žádný jeho díl nemá kolize, takže se o něj nikdo nezasekne.
- **Ze židle molo nezakrývá desku stolu.**
- **Beze změny:** ubývání lodí na molu při rozmísťování, počet mol a jejich lodě.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `lobby`:
  - „Molo s loděmi“: poloha za stolem naproti moři své strany, na zemi a průchozí;
  - nový požadavek „Volná cesta ke stolu“.

## Impact

- **Konfigurace:** `src/shared/Config.luau` (`LOBBY.moloX`, nové `LOBBY.pathWidth = 4`).
- **Rozložení:** `src/shared/LobbyLayout.luau` (`molos`, nová funkce `seatPaths` s cestou k sedadlu).
- **Server:** `src/server/TableService.luau` (`buildMolo`: postavení na zem podle paprsku dolů a vypnuté kolize všech dílů).
- **Testy:** `tests/lobby.luau`:
  - kontrola „molo na palubě“ se mění na „molo na ostrůvku uvnitř ohrady“;
  - přibude „molo mimo palubu nepřekrývá okraj paluby“;
  - přibude test volné cesty od lávky ke každému ze 12 sedadel.
- **Ruční stavby:** `Workspace` se nemaže; mola staví server do modelu stolu jako dnes.
