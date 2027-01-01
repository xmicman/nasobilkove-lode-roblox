## Context

- **Partie:** `TableMatch` drží partie v tabulkách podle `tableId` a strany. `MatchService` posílá stav přes `stateEvent:FireClient(player, payload)`, jen hráči u stolu.
- **Simulace:** `tests/sim/World.luau` už umí víc stolů (`World.sit(client, side, tableId)`).
- **Cedulka:** stav cizích stolů jde přes `TableService.setStatus`. Obsahuje jen obsazenost a jména. Lodě v ní nejsou, ověřuje to test F2.
- **Klient:** `Board3D`, `ShotFx` a `SoundFx` se vážou jen k vlastnímu stolu (`Board3D.new(model, side)`).
- **Příchod:** jediné místo `Start` je `SpawnLocation` 6 × 3,5 studu uprostřed zátoky. `EnvironmentService` ostatní místa pro začátek vypíná a postavy, které se objevily dřív, přesouvá na Start.

## Goals / Non-Goals

**Goals:**
- Doložit testem, že 6 partií běží nezávisle a každý dostává jen svůj stav.
- Rozestavit nově příchozí na volná místa na prostředním ostrůvku.

**Non-Goals:**
- Měnit limit serveru v kódu, ten se nastavuje v Creator Hubu.
- Přidávat stoly nebo čekací frontu.
- Měnit pravidla partie, odchodu nebo limitu na tah.

## Decisions

- **Místa pro příchod spočítá `SpawnSpots`.** Je to čistý modul v `src/shared` bez Roblox API:
  - `SpawnSpots.layout()` dá `Config.SPAWN_SPOTS` (12) bodů na kružnici o poloměru `Config.SPAWN_RADIUS` (9) kolem středu paluby prostředního ostrůvku. Paluba leží uvnitř ohrady a strom i maják jsou mimo ni. První místo míří ke Startu.
  - `SpawnSpots.pick(spots, others)` vrátí první místo aspoň `SPAWN_GAP` studů od všech postav, jinak místo nejdál od ostatních.
  - Server ho zavolá v `CharacterAdded` a postavu přesune přes `PivotTo`.
  - Alternativa „vypnout srážky mezi hráči“ je zamítnutá. Postavy by pořád stály v sobě, jen by se nestrkaly.
- **`SpawnLocation` zůstane.** Roblox potřebuje místo pro začátek. Přesun na volné místo proběhne hned po objevení, než se postava stihne strčit.
- **Nezávislost partií se ověří simulací.** `World` se 6 stoly a 12 klienty střídá výstřely. Po každém úkonu se kontroluje:
  - každý klient dostal jen payload svého stolu;
  - pohled neobsahuje nezasažené lodě soupeře, stejnou kontrolou jako F2.
- **Cizí stoly se ověří zdrojem.** Test projde `src/server` a ověří, že stav partie (`stateEvent`) se posílá jen přes `FireClient`. Efekty běží jen z vlastního payloadu, takže z cizího stolu nemají z čeho vzniknout.

### Invarianty

- **F2:** simulace ho ověří i pro 12 hráčů najednou. Klient nedostane nic nového.
- **F3:** server dál rozhoduje o všem a místo pro příchod také vybírá server.
- **M1 až M8, F1, U1 až U4:** partie, texty ani učení se nemění.

## Risks / Trade-offs

- **Studio nespustí 12 klientů.** Lokální zkouška zvládne nanejvýš 8 hráčů. Ruční zkouška proto proběhne se 4 klienty a plnou zátoku pokryje simulace.
- **Rozestavění přidá serveru práci při příchodu.** Jde o 12 bodů a 12 vzdáleností, zanedbatelné.
- **Velikost ostrůvku.** Místa musí být uvnitř ohrady a mimo strom a maják. Test to ověří proti `LobbyLayout`.
