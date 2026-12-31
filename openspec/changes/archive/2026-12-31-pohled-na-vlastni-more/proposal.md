# Proposal

## Why

Při zkoušce se synem 31. 12. 2026 vyšlo najevo, že hráč chce vidět své lodě i ve chvíli, kdy je na tahu a míří. Dnes to nejde. Na vlastním tahu ukazuje plochá mřížka i kamera jen moře soupeře a vlastní moře je vidět, jen když střílí soupeř.

## What Changes

- V souboji na vlastním tahu je v panelu tlačítko „Moje moře“, na telefonu i na počítači. Po klepnutí se změní na „Zpět na střelbu“.
- **Kompaktní pohled na telefonu:** místo moře soupeře se ukáže plochá mřížka vlastního moře.
- **Počítač a standardní pohled na telefonu:** kamera přejede na vlastní moře.
- Při prohlížení je vidět, co hráč už zná: vlastní lodě, zásahy, vraky, voda a zvýrazněný poslední výstřel soupeře.
- Prohlížení je jen dívání:
  - klepnutí na vlastní moře nemíří, nestřílí ani nepokládá loď;
  - tlačítko střelby ani klávesnice se neukazují a klávesy čísel a Enter nic nedělají.
- Po 10 sekundách prohlížení se kamera i panel samy vrátí na střelbu.
- Zamířené políčko i rozepsané číslo po návratu zůstanou.
- Limit na tah běží dál beze změny. Upozornění po 60 sekundách se ukáže i při prohlížení a odpočet se nepřidává (požadavek „Limit na tah“ platí dál).
- Prohlížení se vypne i tehdy, když tah nebo partie skončí. Každý nový tah tedy začne pohledem na moře soupeře.
- Během letu střel se tlačítko „Moje moře“ neukazuje.
- **Mimo rozsah:** trvalý malý náhled vlastního moře, změny na serveru a v `GameLogic.view`.

## Capabilities

### New Capabilities
<!-- žádné -->

### Modified Capabilities
- `hraci-stul`: nový požadavek „Pohled na vlastní moře“.

## Impact

- `src/client/MatchMessages.luau`: kdy jde prohlížet, tlačítka a info při prohlížení. Bez Roblox API, testuje se v Lune.
- `src/shared/Config.luau`: `OWN_SEA_SECONDS = 10`.
- `src/client/Texts.luau`: texty „Moje moře“, „Zpět na střelbu“ a info při prohlížení.
- `src/client/MatchPanel.luau`: tlačítko v akcích a skrytí klávesnice a tlačítka výstřelu při prohlížení.
- `src/client/Main.client.luau`:
  - stav prohlížení;
  - režim ploché mřížky a kamera v `render()`;
  - `onTap` ploché mřížky a klepnutí na 3D stůl v souboji nic nedělají;
  - čísla a Enter se při prohlížení ignorují.
- `tests/sim/Client.luau`, `tests/simulace.luau`, `tests/scenare.json`: tlačítka a vypnutí prohlížení.
- Server, `TableMatch` ani `GameLogic.view` se nemění. Lodě (`ships`) a výstřely soupeře (`foeShots`) klient už má.
