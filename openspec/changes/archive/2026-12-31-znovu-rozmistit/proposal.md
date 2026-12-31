# Proposal

## Why

Hráč, který si lodě rozestaví špatně, je teď musí zvedat jednu po druhé, nebo klepnout na Náhodně, které rozmístí všechny lodě za něj. Chybí rychlá cesta, jak začít ruční rozmisťování znovu (požadavek z 31. 12. 2026).

## What Changes

- **Tlačítko „Začít znovu“:** při rozmísťování vedle Otočit a Náhodně. Zvedne všechny položené lodě najednou a hráč rozmisťuje od první lodi.
- **Tlačítko „Vzít loď zpátky“:** zvedne naposledy položenou loď. Další klepnutí na moře položí zase ji, ve směru z tlačítka Otočit.
- **Obě tlačítka jsou aktivní** jen když leží aspoň jedna loď a hráč ještě neklepl na Hotovo.
- **Směr** na tlačítku Otočit zůstane, jak ho hráč nastavil.
- **Server** dostane nové úkony `clear` a `undo`. Ověří je jako ostatní úkony: jen při rozmísťování, před Hotovo, s omezením četnosti `ACTION_COOLDOWN`.
- **Odpočet rozmístění** běží dál, nezačíná znovu.
- **Mimo rozsah:** potvrzovací otázka. Krok jde vrátit jen ručním položením lodí, ale rozmístění trvá pár klepnutí, takže potvrzení by zdržovalo víc, než chrání.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `prubeh-partie`: nové požadavky „Začít rozmisťování znovu“ a „Vzít loď zpátky“.

## Impact

- **Klient:**
  - `src/client/MatchPanel.luau`: tlačítka při rozmísťování ve dvou řádcích po třech (Otočit, Náhodně, Začít znovu a Vzít loď zpátky, Hotovo, odpočet);
  - `src/client/MatchMessages.luau` (`buttons`);
  - `src/client/Texts.luau` (`RESTART_PLACING`, `UNDO_SHIP`);
  - `src/client/Main.client.luau` (`onClear`, `onUndo`).
- **Server:** `src/shared/TableMatch.luau` (obsluha `clear` a `undo`).
- **Testy:** `tests/messages.luau`, `tests/simulace.luau` (úkon, podvržení po Hotovo, četnost), `tests/sim/Client.luau`.
