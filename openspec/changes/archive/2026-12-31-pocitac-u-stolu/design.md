# Design

## Context

- O partii rozhoduje `TableMatch` (src/shared, bez Roblox API). Za kterou stranu hraje počítač, říká `match.sides[side].bot`. Počítač přebírá stranu ve třech případech:
  - na začátku hry s počítačem (`newMatch`);
  - po odchodu hráče v souboji dvou hráčů (`leaveMatch`, výsledek `bot`);
  - po třetím propadnutí tahu, kdy hráč dál sedí.
- Stav stolu jde přes `env.onStatus` do `TableService.setStatus`. Podle něj se mění cedulka a mola a podpis `TableSign.signature` brání zbytečnému opakování.
- `TableService` sleduje `Seat.Occupant` a hráče hledá přes `Players:GetPlayerFromCharacter`. Postava, která není hráčem, se tedy jeví jako prázdné sedadlo, což je pro `TableMatch` správně.

## Goals / Non-Goals

**Goals:**
- Kdo u stolu hraje, je vidět ze zátoky.
- Na sedadlo počítače si nikdo nesedne, takže matoucí stav „cizí partie“ po přisednutí nenastane.
- Pravidlo „kdy sedí postava a jak se jmenuje“ se testuje v Lune.

**Non-Goals:**
- Animace střelby, gesta, řeč, chat a oblečení z katalogu.
- Změna textů zpráv nebo cedulky.

## Decisions

1. **Stav stolu nese postavy počítače.** `TableSign.Status` dostane pole `bots` (za kterou stranu hraje počítač) a `names` (jméno postavy strany, "" bez počítače). Kde postava opravdu sedí, říká `TableSign.computerSeats(status)`: jen ve fázi `placing` nebo `battle`, na straně počítače a jen když tam nesedí hráč. Výsledek je i v podpisu, takže změna postavy vyvolá `onStatus`. Pravidlo se ověřuje ve scénářích `cedulka` v `tests/scenare.json`.
   - Zvažovaná alternativa: rozhodovat o postavě v `TableService` podle vlastních pozorování. Zavrženo, protože by pravidlo nešlo testovat v Lune.
2. **Jméno vybírá `TableMatch`.** Výběr přes `match.random` z nového `ComputerCaptain.NAMES` (src/shared, aspoň 8 jmen) ve chvíli, kdy strana dostane `bot = true`. Jméno se uloží do `sides[side].name` a do konce partie se nemění. Text „(AI)“ připojí `ComputerCaptain.display(name)`.
3. **Postavu staví server.**
   - `TableService` si jednou při startu vytvoří šablonu přes `Players:CreateHumanoidModelFromDescription` (R15). Bez věcí z katalogu, jen barvy těla: tmavomodrý trup, bílé paže.
   - Pro každé sedadlo z `computerSeats` šablonu naklonuje, nastaví `Humanoid.DisplayName` na jméno s „(AI)“, umístí ji k sedadlu a posadí ji přes `Seat:Sit`. Pak přehraje animaci sezení přes `Animator`.
   - Postava je v modelu stolu jako `Pocitac1` nebo `Pocitac2`, její díly mají `CanCollide = false` a `CanQuery = false`.
   - Když strana z `computerSeats` zmizí, postava se odstraní a sedadlo se uvolní.
   - Kdyby šablona nešla vytvořit, sedadlo dostane `Disabled = true`. Zůstane tak zablokované, jen bez postavy.
4. **Klient nedostává nic nového.** Postavu vidí díky replikaci jako každý model ve Workspace. `GameLogic.view` se nemění. Klient se o jméno ani stranu počítače nestará.
5. **Stav „cizí partie“ zůstává v kódu jako pojistka.** Normálně už nenastane. Požadavek „Přisednutí k rozehrané partii“ se ze specifikace odstraní.

## Risks / Trade-offs

- **Posazení postavy může vyvolat `Occupant` a `onSeatChange`.** `TableMatch` dostane `player = nil` na straně, kde už hráč není. Nic se nezmění a podpis zabrání smyčce. Ověří se v simulaci: posazení postavy nesmí vyvolat další `onStatus` se změnou.
- **Animace sezení:** pokud ji Studio nepřehraje, postava může stát. Ve Studiu se ověří, že sedí a nezakrývá desku. Nouzově stačí postavu jen přivařit v poloze sedu bez animace.
- **Hráč nebo žebříček by mohl postavu považovat za hráče.** Nehrozí, protože postava není v `Players`. Simulace a hra s ní nepočítají jako s hráčem.
- **Po konci partie s počítačem zůstane hráč u stolu sám.** Postava zmizí a k němu si někdo přisedne. Platí dosavadní chování: oba vidí Hrát spolu.
