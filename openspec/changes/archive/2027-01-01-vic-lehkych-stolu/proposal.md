## Proč

Na lehkém ostrůvku jsou dnes dva stoly, tedy 4 místa z 12 na serveru. Lehký stůl je pro nejmladší děti a noví hráči na něj míří jako první (rozcestník, tutoriál v první partii). Když na server přijde parta dětí, polovina se u lehkých stolů nevejde a dítě bez volného místa spíš odejde, než aby šlo k těžšímu stolu. Chceme to vyřešit dřív než `publikovani`.

## Co se změní

- Lehký ostrůvek dostane třetí stůl `StulLehky3` se dvěma židlemi, dvěma moly s loděmi a cedulkou stavu.
- V zátoce bude 7 stolů a 14 míst: 3 lehké, 2 střední, 2 těžké. Střední a Těžký ostrůvek se nemění.
- Lehký ostrůvek se zvětší, aby se třetí stůl vešel i s volnou cestou ke každé židli. Tabule obtížnosti zůstane naproti lávce a nebude v cestě.
- Limit serveru zůstane 12 hráčů (nastavuje se v Creator Hubu). Dvě volná místa navíc znamenají, že při plném serveru nikdo nemusí čekat na stůl.
- Míst pro příchod zůstane 12.
- Dokumenty: `docs/publikovani.md` a `docs/zadani.md` uvedou 7 stolů a 14 míst.

Do změny nepatří:
- víc stolů na Středním nebo Těžkém ostrůvku;
- zvýšení limitu hráčů na server;
- řazení hráčů podle obtížnosti nebo fronta na stůl;
- změna vzhledu stolů, mol nebo cedulek.

## Schopnosti

### Nové schopnosti
Žádné.

### Změněné schopnosti
- `lobby`: tři lehké stoly na Lehkém ostrůvku, cesty ke 14 židlím, 7 stolů v plné zátoce, tabule naproti lávce za všemi stoly.
- `hraci-stul`: server v prázdném Baseplate postaví 7 stolů místo 6.
- `prostredi`: hráč dojde ke všem 14 židlím bez skákání.

## Dopad

- `src/shared/Config.luau` (`LOBBY`: rozměry a počet stolů Lehkého ostrůvku) a `src/shared/LobbyLayout.luau` (rozmístění stolů, mol, cedulek, tabule, ohrady a cest).
- `src/server/TableService.luau` staví stoly podle rozložení, měnit by se nemusel. `EnvironmentService` staví ostrůvky a ohrady podle rozložení.
- Testy: `tests/lobby.luau` (počty, překryvy, cesty, paluba). Simulace plné zátoky zůstává na 12 hráčích u 6 stolů, sedmý stůl zůstane volný.
- Marketingové záběry Lehkého ostrůvku budou po změně vypadat trochu jinak. Kampaň používá hlavně záběry stolu zblízka, takže to nevadí.
