# Design

## Context
`MatchService` dnes drží jednu partii na stůl a v ní jednoho hráče (`match.player`, `match.side`). Druhou stranu vždy hraje počítač (`bot(match) = 3 - side`).
- Odchod ze sedadla (`onSeatChange`) partii vždy zruší.
- Druhý hráč u stolu dostane `MatchView.idle(level, canStart = false)` a klient ukáže `SEAT_TAKEN`.
- `GameLogic` už má oba hráče a `view(state, player)` pro kteroukoli stranu.
- Klient všude předpokládá soupeře „počítač“ (`Texts.FOE_STARTS`, `Texts.shot`, `Texts.shotCount`, `LOST`, `not_your_turn`).

Sezení a atributy `TableId` a `Side` řeší `TableService` a ten se nemění.

## Goals / Non-Goals

**Goals:**
- Partie se dvěma stranami, kde každou hraje člověk nebo počítač, a přechod strany z člověka na počítač během souboje.
- Rozhodovací pravidla (odchod podle fáze, limit na tah, propadnutí) jako čisté moduly s testy v Lune.
- Klient pozná soupeře z pohledu a podle toho mluví.

**Non-Goals:**
- Lobby a víc stolů, ukládání mincí, jména hráčů, sledování partie.
- Odpočet tahu na obrazovce.

## Decisions

### Strany partie na serveru
`Match` dostane místo `player`/`side` pole stran:

```
sides: { [number]: { player: Player?, bot: boolean, forfeits: number, again: boolean } }
```

- **Partie s počítačem:** jedna strana `bot = true` od začátku.
- **Partie dvou hráčů:** obě strany mají hráče.
- **Odchod během souboje:** straně se vymaže `player` a nastaví `bot = true`. Od té chvíle za ni střílí stávající `scheduleBot` se stejným `BOT_DELAY` a `GameLogic.botOptions`. Ten čte jen vlastní výstřely, takže počítač nic nezjistí z lodí hráče.
- **Rozesílání:** `send(match, event)` pošle `MatchView.build` každé straně s hráčem zvlášť. Každý dostane jen `GameLogic.view` své strany, takže lodě soupeře během partie nedostane nikdo.
- **Rozmístění:** při partii dvou hráčů se lodě počítači nedoplňují. Souboj začne, až mají `ready` obě strany. Po `PLACING_SECONDS` server doplní chybějící lodě oběma, stejně jako dnes jednomu.

Alternativa byla dvě oddělené partie s počítačem a jejich propojení. Zavrhnuta: stav musí být jeden, jinak by se výstřely rozešly.

### Pravidla v `src/shared/TableRules.luau`
Čisté funkce bez hodin, testované přes `tests/scenare.json` (nová část `stul`):
- `onLeave(phase, vsComputer)` vrátí `"cancel"` (rozmísťování, nebo partie s počítačem), `"bot"` (souboj dvou hráčů) nebo `"keep"` (po konci partie).
- `turnStep(elapsed)` vrátí `"ok"`, `"warn"` (od `TURN_WARN` 60 s) nebo `"forfeit"` (od `TURN_WARN + TURN_FORFEIT` 120 s).
- `afterForfeit(count)` vrátí `"continue"`, nebo `"bot"` od `FORFEITS_TO_BOT` (3).
- `startTogether(sides)`: obě sedadla obsazená a stůl bez partie, nebo obě strany chtějí odvetu.

`GameLogic.pass(state, player)` provede propadnutí: přepne `turn` a vrátí chybový kód jako `fire` (`not_your_turn`, `wrong_phase`). Počet propadnutí si drží `MatchService` ve straně, `GameLogic.State` se nemění.

### Limit na tah
Po každé změně tahu (start, výstřel, propadnutí) `MatchService` naplánuje dvě kontroly přes `task.delay`: v `TURN_WARN` a v `TURN_WARN + TURN_FORFEIT`.
- **Platnost:** kontrola platí jen pro stejnou partii (`generation`) a stejný tah (`turnId`, roste s každou změnou tahu).
- **Kdy neběží:** když je na tahu počítač, nebo když je soupeřem počítač od začátku (partie s počítačem).
- **Při nahrazení:** když počítač převezme stranu po odchodu nebo po třetím propadnutí, limit pro tu stranu přestane platit.

Server neví o míření (je jen na klientovi), proto se nečinnost měří od začátku tahu.

### Spouštění partie a odveta
- **Začátek dvou hráčů:** `onSeatChange` při obsazení sedadla zkontroluje `startTogether`. Když jsou oba hráči a stůl nemá žádnou partii, založí partii dvou hráčů.
- **Odveta:** akce `again` od hráče po konci partie nastaví jeho straně `again = true`.
  - Partie s počítačem a soupeř nesedí: nová partie s počítačem hned, jako dnes.
  - Sedí dva: čeká se, až `again` mají obě strany, pak partie dvou hráčů.
- **Přisednutí:** hráč, který si sedne k rozehrané partii s počítačem, není v partii. Dostane `MatchView.idle` s `reason = "busy"`.
  - Po konci té partie dostane `reason = "together"` a tlačítko Hrát spolu. Jeho akce `start` se počítá jako jeho `again`, hráč z partie klepne na Hrát znovu.
  - Partie začne, až chtějí oba.
- **Odchod podle fáze:** `onSeatChange` při uvolnění sedadla použije `TableRules.onLeave`:
  - `cancel` partii zruší (zbylý hráč dostane `idle` s Hrát s počítačem);
  - `bot` předá stranu počítači a pošle událost `foe_left`;
  - `keep` jen zruší čekání na odvetu a zbylému hráči nabídne Hrát s počítačem.

### Co dostane klient
`MatchView.build` přidá k `GameLogic.view`:
- `foe`: `"computer"` (soupeř byl počítač od začátku) nebo `"player"` (i když za něj teď dohrává počítač; klient pak s `foeReplaced` mluví o počítači a připomíná to řádkem v infu);
- `foeReplaced`: za soupeře hraje počítač;
- `youReplaced`: za tebe hraje počítač po třetím propadnutí, Vystřelit je neaktivní;
- `waitingAgain`: klepl jsi na Hrát znovu a čeká se na soupeře;
- `turnWarning`: od upozornění do konce tahu;
- `alone` a `together` (jen po konci): druhé sedadlo je prázdné (tlačítko Hrát s počítačem), nebo na něm sedí někdo nový (Hrát spolu).

Nové události:
- `{ kind = "forfeit", by = "you" | "foe" }`: propadnutí tahu;
- `{ kind = "foe_left" }`: soupeř odešel;
- `{ kind = "replaced" }`: za tebe dohraje počítač.

`MatchView.idle(level, canStart, reason)` dostane `reason`:
- `"alone"`: Hrát s počítačem;
- `"busy"`: čekej na konec partie;
- `"together"`: Hrát spolu, s `waitingAgain`, když hráč už klepl.

Nic z toho neobsahuje lodě ani jména.

### Klient
- **Texty:** `Texts` dostane funkce podle soupeře: `foeStarts`, `foeTurn`, `foeFlying`, `lost`, `shot(byYou, foe, …)`, `shotCount(you, foeCount, foe)`, `error("not_your_turn", …, foe)`. Konstanty s „počítač“ zůstanou jen pro partii s počítačem.
- **Panel:** tlačítko startu ukáže „Hrát s počítačem“ nebo „Hrát spolu“. Při `waitingAgain` je Hrát znovu neaktivní a info říká „Čekáme na soupeře.“ Upozornění na tah jde do infa, odpočet se nikde neukazuje.
- **Efekty:** efekty výstřelu, kamera i nápis na konci se nemění, výstřel soupeře je pro klienta stejná událost `shot` s `by = "foe"`.

### Ověření vstupů
Akce zůstávají `sync`, `start`, `place`, `random`, `ready`, `fire`, `leave` a `again` se stejnými kontrolami typů a četnosti. Každá akce se ověří proti straně, na které hráč podle `TableService.occupant` opravdu sedí. Strana s `bot = true` nepřijímá akce od nikoho.

## Risks / Trade-offs
- **Přepis `MatchService`:** je to největší zásah od začátku projektu a dosavadní chování s počítačem se nesmí rozbít. Proto se nejdřív převede partie s počítačem na nový tvar stran a vyzkouší se, až pak se přidají dva hráči.
- **Zkouška se dvěma hráči:** jde jen ve Studiu (Test → 2 Players) nebo se dvěma účty, Lune pokryje jen pravidla.
- **Časování limitu:** `task.delay` se nezruší, kontroly se proto zahazují podle `turnId`. Při mnoha stolech by to bylo hodně čekajících úloh, pro jeden stůl to nevadí.
- **Sedadlo obsazené počítačem:** když za odešlého hraje počítač, může si na jeho místo sednout někdo nový. Neudělá nic, dostane `reason = "busy"` a počká na konec. Převzít rozehranou partii nejde.
