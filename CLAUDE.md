# Násobilkové lodě

Hra v Robloxu pro dva hráče, kde se střílí součiny. Komunikuj česky.

## Jak se tu pracuje
Projekt používá spec-driven development s OpenSpec. Kód se nepíše bez schválené změny.

1. `/openspec-propose <co>` připraví změnu v `openspec/changes/`. Zastav se a počkej na schválení.
2. `/openspec-apply-change` změnu naprogramuje podle `tasks.md`.
3. Člověk ji vyzkouší v Roblox Studiu.
4. `/openspec-archive-change` přenese požadavky do `openspec/specs/`.

Nejasnosti se řeší přes `/openspec-explore`. Pořadí změn je v `docs/plan.md`.

## Kde co je
- `docs/zadani.md`: produktové zadání, zdroj pravdy pro vše, co ještě nemá specifikaci
- `docs/invarianty.md`: pravidla matematiky, férovosti a učení, která musí platit vždy
- `openspec/specs/`: chování, které už je hotové
- `src/shared/`: pravidla bez Roblox API
- `src/server/`: serverové služby (stoly, partie, profily, prostředí)
- `src/client/`: klient, texty v `src/client/lang/`
- `assets/models/`: modely, v Robloxu `ReplicatedStorage.Assets`
- `reference/prototyp.html`: hratelný webový prototyp

## Příkazy
- `lune run tests/run`: testy pravidel, musí skončit bez chyb
- `rojo build -o build.rbxl`: kontrola projektu
- `rojo serve`: propojení se Studiem
- `openspec validate --all --strict`: kontrola specifikací

## Zásady
- Invarianty jsou v `docs/invarianty.md`. Invariant se nemění kvůli jiné změně. Když s ním požadavek koliduje, zastav se a zeptej se. Test invariantu se neupravuje, aby prošel.
- Server rozhoduje o všem. Klient dostane jen výsledek `GameLogic.view`, nikdy polohu nezasažených lodí soupeře.
- Vstupy od klienta se na serveru vždy ověří, včetně typů a četnosti.
- V `src/shared` se nepoužívá Roblox API ani `script`, jen `require("./Modul")`. Jinak přestanou fungovat testy.
- Laditelná čísla patří jen do `Config.luau`.
- Texty pro děti jsou krátké, česky a anglicky (`src/client/lang/cs.luau` a `en.luau` se stejnými klíči) a nikdy nehodnotí dítě („to není ono, zkus to znovu“, ne „špatně“). Server posílá jen kódy a čísla, texty skládá klient.
- Žádný chat, nákupy za Robux, náhodné balíčky ani odměny za pouhé přihlášení.
- `Workspace` má `$ignoreUnknownInstances`. Ručně postavené věci se nesmějí mazat.
