# Tasks

## 1. Pravidla panelu (bez Roblox API)

- [x] 1.1 `Texts.luau`: `OWN_SEA` („Moje moře“), `BACK_TO_FIRE` („Zpět na střelbu“) a `OWN_SEA_INFO` („Tvoje lodě. Střílet můžeš po návratu.“).
- [x] 1.2 `MatchMessages`: `Ctx.viewingOwn`, `canViewOwn(payload, ctx)`, pole `canViewOwn` a `viewingOwn` v `panel` a info při prohlížení. Upozornění na limit tahu zůstane nahoře.
- [x] 1.3 `MatchMessages.buttons`: v souboji „Moje moře“ k tlačítku výstřelu. Při prohlížení jen „Zpět na střelbu“.
- [x] 1.4 `tests/scenare.json`: nová sekce `mojeMore` se stavy (na tahu, tah soupeře, letí střela, za hráče hraje počítač, prohlížení, konec partie) a očekávanými tlačítky. Ověřit v `tests/run.luau`.

## 2. Simulace

- [x] 2.1 `tests/sim/Client.luau`: `viewingOwn` a úkon `toggleOwn`. Vypíná se stejným pravidlem jako ve hře.
- [x] 2.2 `tests/simulace.luau`: průchod ve dvou:
  - na tahu „Moje moře“;
  - po 60 s upozornění bez odpočtu;
  - po 120 s propadnutí a vypnutí prohlížení;
  - další tah začíná „Moje moře“, ne „Zpět na střelbu“.

## 3. Klient

- [x] 3.1 `MatchPanel`: tlačítko `OwnSea` (aspoň 44 bodů), řádek nad klávesnicí nebo tlačítkem výstřelu, při prohlížení jen toto tlačítko.
- [x] 3.2 `Main.client.luau`:
  - `viewingOwn` a jeho vypínání v `render()` podle `canViewOwn`;
  - `mode = "own"` a kamera na vlastní moře při prohlížení;
  - zamíření a `typed` beze změny.
- [x] 3.3 `Main.client.luau`: `onTap` ploché mřížky a klepnutí na 3D stůl na vlastní moře jen ve fázi `placing`. `digit`, `delete` a `fire` nic nedělají při prohlížení.
- [x] 3.4 Po každé skupině `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 4. Návrat po 10 sekundách

- [x] 4.1 `Config.OWN_SEA_SECONDS = 10`, `Ctx.viewSeconds` a `MatchMessages.viewingOwn` vypne prohlížení po 10 s. Scénáře v `mojeMore` (9,9 s a 10 s).
- [x] 4.2 Simulace: návrat po 10 s se zamířením, limit na tah při prohlížení od 55 s.
- [x] 4.3 `Main.client`: čas zapnutí, odklad s číslem zapnutí, `render()` po 10 s.

## 5. Ruční zkouška ve Studiu

- [x] 5.1 Počítač: na tahu „Moje moře“. Kamera přejede na vlastní moře, jsou vidět lodě, zásahy a fialově poslední výstřel soupeře. Klepnutí na vlastní moře ani klávesy nic nedělají. „Zpět na střelbu“ vrátí zamíření i rozepsané číslo. Bez klepnutí se po 10 s hra vrátí sama.
- [x] 5.2 Device Simulator 667 × 375 na šířku i na výšku: kompaktní pohled ukáže plochou mřížku vlastního moře, tlačítko je vidět a nic nepřekrývá. Ve standardním pohledu přejede kamera.
- [x] 5.3 2 Players (limit na tah platí jen mezi dvěma lidmi): prohlížení zapnuté v 55. sekundě tahu ukáže v 60. upozornění a v 65. se vrátí na střelbu. Další tah začne mořem soupeře. Během letu střel se tlačítko neukazuje.
