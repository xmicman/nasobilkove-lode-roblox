# Design

## Context

- **Akce při rozmísťování** jsou v `MatchPanel` ve dvou řádcích po dvou: Otočit | Náhodně a Hotovo | odpočet.
- **Server** má úkony `place`, `random` a `ready` v `TableMatch` přes `placingMatch` (rozmísťování a ještě ne Hotovo), četnost hlídá `ACTION_COOLDOWN`.
- **Zvednutí jedné lodě** je klepnutí na ni (`Placement.tap` → „lifted“).

## Goals / Non-Goals

**Goals:** jedním klepnutím prázdné moře, bez změny pravidel rozmístění.

**Non-Goals:** potvrzovací otázka, vrácení kroku zpět.

## Decisions

1. **Úkon `clear`:**
   - v `TableMatch` vedle `random`: `placingMatch`, pak `ships = {}` a událost `placed`;
   - žádná data se nečtou, jiná data než tabulka nebo nil se ignorují.
2. **Úkon `undo`:** `placingMatch`, pak se odebere poslední loď ze seznamu (`table.remove(ships)`) a pošle se událost `placed`. Server lodě ukládá v pořadí položení (`Placement.tap` přidává na konec), takže poslední je naposledy položená. Po Náhodně je to poslední loď z náhodného rozmístění.
3. **Rozložení:**
   - dva řádky po třech stejných sloupcích:
     - první řádek: Otočit (na úzkém tlačítku jen obrázek, název „Otočit“ se schová pod 150 bodů), Náhodně, Začít znovu;
     - druhý řádek: Vzít loď zpátky, Hotovo, odpočet;
   - výška ani počet řádků se nemění, takže se nemění ani rozložení panelu na telefonu.
4. **Druh tlačítka:** jako Náhodně (pomocné). Ve změně `vzhled-ui` se zařadí ke stejnému druhu.
5. **`MatchMessages.buttons`:** pořadí Otočit, Náhodně, Začít znovu, Vzít loď zpátky, Hotovo. Obě nová tlačítka mají `enabled = #ships > 0 and not placingDone`.
6. **Texty:** `Texts.RESTART_PLACING = "Začít znovu"` a `Texts.UNDO_SHIP = "Vzít loď zpátky"`. Nehodnotí („Smazat“ by znělo jako chyba).

## Risks / Trade-offs

- **Omylem stisknuté tlačítko** smaže rozmístění bez otázky. Přijatelné: rozmístění jsou tři klepnutí a odpočet běží dál.
- **Na telefonu na výšku** mají tlačítka třetinu šířky, asi 120 bodů. Text „Začít znovu“ se zmenší, dotyková plocha zůstane aspoň 44 × 44.
