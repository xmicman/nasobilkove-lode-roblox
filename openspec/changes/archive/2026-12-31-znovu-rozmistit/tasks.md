## 1. Kód a testy

- [x] 1.1 `TableMatch`: úkony `clear` (lodě `{}`) a `undo` (bez poslední lodi) přes `placingMatch`, událost `placed`.
- [x] 1.2 `Texts.RESTART_PLACING` a `Texts.UNDO_SHIP`. `MatchMessages.buttons` s tlačítky `clear` a `undo` (aktivní při aspoň jedné lodi a před Hotovo).
- [x] 1.3 `MatchPanel`: rozmístění ve dvou řádcích po třech. `Main.client`: `onClear` a `onUndo` pošlou úkon jen při rozmísťování před Hotovo.
- [x] 1.4 Testy:
  - `tests/messages.luau`: tlačítka bez lodí, s loděmi a po Hotovo;
  - `tests/simulace.luau`: `clear` vyprázdní moře, `undo` vezme poslední loď (i po Náhodně), po Hotovo ani jeden nic nezmění, odpočet se nezmění, rychlé opakování omezí četnost;
  - úprava očekávaných seznamů tlačítek.
- [x] 1.5 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Zkouška v Roblox Studiu

- [x] 2.1 Položit dvě lodě, Vzít loď zpátky: zmizí dvojka. Začít znovu: moře prázdné, Otočit ukazuje trojku, odpočet běží dál.
- [x] 2.2 Telefon 667 × 331 na šířku i na výšku: dva řádky po třech tlačítkách, aspoň 44 × 44, text čitelný.
