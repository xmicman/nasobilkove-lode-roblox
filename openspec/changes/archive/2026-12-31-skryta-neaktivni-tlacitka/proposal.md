## Why

Při rozmísťování a před startem jsou vidět šedá tlačítka „Začít znovu“ a „Vzít loď zpátky“, i když ještě neleží žádná loď. Dítě je vidí, ale nemůže je použít, a odvádějí pozornost od toho, co má udělat: položit loď.

## What Changes

- „Začít znovu“ a „Vzít loď zpátky“ nejsou vidět, dokud neleží aspoň jedna loď, a po Hotovo. Objeví se s první položenou lodí.
- Platí před startem i při rozmísťování po startu.
- Místo schovaných tlačítek zůstane prázdné. Ostatní tlačítka ani výška panelu se nehýbou, ať dítěti nic neuskakuje pod prstem.
- Ostatní tlačítka (Otočit, Náhodně, Hotovo, Odejít, Hrát) se chovají jako dřív. Server dál odmítá úkony `clear` a `undo` bez lodí i po Hotovo.

## Capabilities

### New Capabilities

### Modified Capabilities
- `prubeh-partie`: „Začít rozmisťování znovu“ a „Vzít loď zpátky“ jsou bez lodí a po Hotovo schované místo neaktivních.

## Impact

- `src/client/MatchPanel.luau`: viditelnost tlačítek Clear a Undo.
- `src/client/MatchMessages.luau`: seznam tlačítek pro testy a simulaci vynechá schovaná tlačítka.
- `tests/simulace.luau`, `tests/messages.luau`: očekávané seznamy tlačítek („Začít znovu (neaktivní)“ zmizí).
- Server, `src/shared` ani texty se nemění.
