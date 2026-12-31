## 1. Server a pravidla

- [x] 1.1 `TableMatch`: koncepty lodí `drafts[tableId][side]`, pomocná funkce pro cíl úkonu (partie při `placing`, nebo koncept před startem), `place`, `random`, `clear`, `undo` a `move` nad ní. `ready` před startem odmítnout.
- [x] 1.2 `TableMatch.newMatch`: převzít koncepty, s platnou flotilou strana hned `ready`, s oběma `ready` rovnou `beginBattle` bez odpočtu. Koncepty po převzetí smazat.
- [x] 1.3 `TableMatch`: smazat koncept při uvolnění nebo výměně sedadla a v `playerRemoving`. Hráč s vlastní skončenou partií a stůl s cizí rozehranou partií koncept nemají.
- [x] 1.4 `MatchView.idle`: vlastní lodě a příznak `placing`. `TableMatch.refresh` je posílá jen majiteli.
- [x] 1.5 `TableMatch.publish` a `TableSign.ships`: molo ubývá i ve fázi `none`, `TableSign.code` beze změny.
- [x] 1.6 `Config.LEAVE_GAP = 12`.

## 2. Testy pravidel

- [x] 2.1 `tests/simulace.luau`, sám u stolu: start se třemi loděmi (rovnou souboj, lodě na stejných místech), s jednou lodí (rozmísťování 90 s, loď zůstane, další délka 2), bez lodí (jako dřív).
- [x] 2.2 `tests/simulace.luau`, ve dvou: první má tři lodě a přisedne druhý bez lodí (první je hotový, souboj po Hotovo druhého); oba mají tři lodě a Hrát spolu (rovnou souboj); pohled druhého neobsahuje koncept prvního.
- [x] 2.3 `tests/simulace.luau`: odchod a nové usednutí smaže koncept; výměna hráče na sedadle; Hrát znovu po konci začíná prázdné; podvržené polohy (řádek 11, text, záporné číslo, chybějící pole) a `ready` před startem nic nezmění; `clear` a `undo` během souboje odmítnuty.
- [x] 2.4 `tests/lobby.luau`: molo ubývá před startem a po odchodu je zase plné, cedulka zůstává „Čeká hráč. Přisedni si!“.
- [x] 2.5 `tests/scenare.json`: sekce `pred-startem` (počet lodí při startu → fáze `battle` nebo `placing`, odpočet 90; cedulka a molo před startem) a pravidlo mezery `LEAVE_GAP ≥ 12`, zapojené v testech.

## 3. Klient

- [x] 3.1 `lang/cs.luau` a `lang/en.luau`: `SHIPS_READY_START`, `SHIPS_READY_START_MOUSE`, `FOE_SEA_LATER`, stejné klíče.
- [x] 3.2 `MatchMessages`: zpráva v `idle` (pokládání, plná flotila), tlačítka pro lodě v `idle` s `placing` a k nim leave a start. Úprava `tests/messages.luau`.
- [x] 3.3 `MatchPanel`: v `idle` s `placing` mřížka tlačítek pro lodě na stejném místě jako při rozmísťování (bez Hotovo a odpočtu) a pod ní řádek Odejít a Hrát. Mezera v řádku je `Config.LEAVE_GAP`, i po konci partie.
- [x] 3.4 `Main.client`: pokládání, náhled, přetažení, Otočit a klávesa R i v `idle` s `placing`. Kompaktní pohled ukazuje před startem vlastní moře. Klepnutí na moře soupeře v `idle` ukáže `FOE_SEA_LATER`.
- [x] 3.5 Kontroly: `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 4. Ruční zkouška ve Studiu

- [x] 4.1 Počítač 1280 × 720: po usednutí kliknutí na vlastní moře položí loď, náhled, Otočit, Náhodně, Vzít loď zpátky a Začít znovu fungují, odpočet ani Hotovo nejsou vidět. Kliknutí na moře soupeře ukáže „Sem budeš střílet, až začne hra.“
- [x] 4.2 Start se všemi loděmi (rovnou souboj), s jednou lodí (rozmísťování s odpočtem, loď zůstane), bez lodí. Hrát znovu začíná prázdné. Odchod a nové usednutí: prázdné moře.
- [x] 4.3 Molo ubývá před startem, cedulka ukazuje „Čeká hráč. Přisedni si!“. Dva hráči (dva klienti): lodě prvního zůstanou, druhý je nevidí.
- [x] 4.4 Telefon 667 × 331 na šířku a na výšku a tablet 1024 × 768: kompaktní pohled ukazuje vlastní moře, panel se vejde, Hrát je nejvýraznější, mezi Odejít a Hrát je viditelná mezera.
