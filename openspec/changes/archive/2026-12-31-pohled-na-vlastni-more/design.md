# Design

## Context

- Všechno běží na klientovi. Server ani `GameLogic.view` se nemění. Klient už má v pohledu `ships` (vlastní lodě) a `foeShots` (výstřely soupeře včetně zásahů a potopení).
- `Main.client.luau`, `render()`:
  - režim ploché mřížky (`mode`): `"own"` při rozmísťování, `"enemy"` na vlastním tahu, jinak `"hidden"`;
  - kamera (`ownView`): vlastní moře při rozmísťování, při tahu soupeře a po prohře.
- **Klepnutí:** `BoardFlat.onTap` při `flat.mode == "own"` volá `placeAt` a klepnutí na 3D stůl s `desk == "own"` taky. `placeAt` dnes kontroluje fázi `placing`, takže v souboji nic nepošle. Pravidlo ale má být výslovné, aby ho budoucí změna nerozbila.
- **Texty a tlačítka:** počítá je `MatchMessages` (bez Roblox API). Používá ho i simulace v `tests/sim/Client.luau`.

## Goals / Non-Goals

**Goals:**
- Na vlastním tahu jde jedním klepnutím přepnout na vlastní moře a zpět, bez ztráty zamíření a rozepsaného čísla.
- Kdy jde prohlížet a co ukazuje panel, rozhoduje čistá funkce testovaná v Lune.

**Non-Goals:**
- Trvalý malý náhled vlastního moře.
- Odpočet tahu (požadavek „Limit na tah“ ho zakazuje a zůstává).
- Prohlížení mimo vlastní tah (tehdy kamera vlastní moře ukazuje sama).

## Decisions

1. **Stav prohlížení je jen na klientovi.** `Main.client` má `viewingOwn: boolean`. Server o něm neví a limit na tah běží beze změny.
2. **Kdy jde prohlížet, říká `MatchMessages.canViewOwn(payload, ctx)`:** souboj, hráč je na tahu (`myTurn`), za hráče nehraje počítač a neletí žádná střela (`ctx.effectBy == nil`).
   - `Ctx` dostane `viewingOwn: boolean?`.
   - `render()` na začátku nastaví `viewingOwn = viewingOwn and canViewOwn(...)`. Jakmile tah skončí (výstřel, propadnutí), začne let střel nebo partie skončí, prohlížení se vypne samo a další tah začne mořem soupeře.
   - Alternativa „vypínat při každé události ze serveru“ zavržena: snadno by se zapomněla nějaká událost.
3. **Návrat po 10 sekundách.** `Config.OWN_SEA_SECONDS = 10`. `Ctx` dostane `viewSeconds` (jak dlouho hráč prohlíží). `MatchMessages.viewingOwn` vrátí false, jakmile `viewSeconds >= OWN_SEA_SECONDS`, takže pravidlo je v Lune testu i simulaci. `Main.client` si při zapnutí zapamatuje `os.clock()` a přes `task.delay(OWN_SEA_SECONDS)` zavolá `render()`. Starý odklad pozná podle čísla zapnutí, že už neplatí (hráč mezitím přepnul zpět a znovu).
4. **Panel:**
   - `MatchMessages.panel` přidá `canViewOwn` a `viewingOwn`.
   - `MatchMessages.buttons` v souboji vrátí:
     - při prohlížení jen `{ name = "own", text = "Zpět na střelbu" }`;
     - jinak dosavadní tlačítko výstřelu a navíc `{ name = "own", text = "Moje moře" }`, když `canViewOwn`.
   - Info při prohlížení: `Texts.OWN_SEA_INFO` („Tvoje lodě. Střílet můžeš po návratu.“). Upozornění na limit tahu je dál nahoře, jako dnes.
5. **MatchPanel:**
   - Nové tlačítko `OwnSea` v akcích.
   - Na vlastním tahu leží v jednom řádku nad klávesnicí (střední a těžký stůl) nebo nad tlačítkem výstřelu (lehký stůl). Výška akcí naroste o jeden řádek.
   - Při prohlížení jsou klávesnice i tlačítko výstřelu skryté a v akcích je jen „Zpět na střelbu“.
   - Tlačítko má aspoň 44 bodů na výšku.
6. **Mřížka a kamera v `render()`:**
   - Při prohlížení je `mode = "own"` (kompaktní pohled telefonu) a kamera `ownView = true`. To pokrývá počítač i standardní pohled.
   - Fialově zvýrazněný poslední výstřel soupeře (`foeFresh`) a zásahy (`foeMarks`) už vlastní moře kreslí.
   - Zamíření (`aim`) a `typed` se při přepnutí nemění.
7. **Klepnutí a klávesy:**
   - `onTap` ploché mřížky i 3D stůl na `desk == "own"` volají `placeAt` jen ve fázi `placing`. V souboji nedělají nic.
   - `digit`, `delete` a `fire` při `viewingOwn` hned skončí.

## Risks / Trade-offs

- **Vyšší akce na telefonu na šířku:** o řádek vyšší akce můžou zmenšit info. Ověří se v Device Simulatoru 667 × 375. Kdyby se to nevešlo, tlačítko přijde vedle tlačítka výstřelu (lehký stůl) nebo do řádku s Delete (klávesnice).
- **Plochá mřížka v režimu `own`** dnes slouží rozmísťování. Řádky příkladu k zamířenému políčku se při prohlížení neukazují, protože patří k moři soupeře. Po návratu se vrátí, protože `aim` zůstal.
