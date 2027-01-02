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
- `stylua --check src tests`: kontrola stylu, jen pro informaci (kód se zatím hromadně neformátuje)
- `selene src`: kontrola kódu, jen pro informaci
- `rojo sourcemap default.project.json -o sourcemap.json` a `luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions=@roblox=globalTypes.d.luau src`: kontrola typů, jen pro informaci
- Totéž běží na GitHubu v `.github/workflows/kontrola.yml`. Testy, sestavení a specifikace musí projít.

## Zásady
- Invarianty jsou v `docs/invarianty.md`. Invariant se nemění kvůli jiné změně. Když s ním požadavek koliduje, zastav se a zeptej se. Test invariantu se neupravuje, aby prošel.
- Server rozhoduje o všem. Klient dostane jen výsledek `GameLogic.view`, nikdy polohu nezasažených lodí soupeře.
- Vstupy od klienta se na serveru vždy ověří, včetně typů a četnosti.
- V `src/shared` se nepoužívá Roblox API ani `script`, jen `require("./Modul")`. Jinak přestanou fungovat testy.
- Laditelná čísla patří jen do `Config.luau`.
- Texty pro děti jsou krátké, česky a anglicky (`src/client/lang/cs.luau` a `en.luau` se stejnými klíči) a nikdy nehodnotí dítě („to není ono, zkus to znovu“, ne „špatně“). Server posílá jen kódy a čísla, texty skládá klient.
- Žádný chat, nákupy za Robux, náhodné balíčky ani odměny za pouhé přihlášení.
- `Workspace` má `$ignoreUnknownInstances`. Ručně postavené věci se nesmějí mazat.

## Pluginy
- `roblox-dev:new-system` a `roblox-dev:setup` se nikdy nepoužívají, ani ručně, ani opsáním jejich postupu. Nové systémy vznikají jen přes OpenSpec.
- `product-management:write-spec` se nepoužívá. Specifikace se píšou jen v OpenSpec.
- `roblox-dev:review` a ostatní skilly roblox-dev slouží ke kontrole a jako rada. Když odporují CLAUDE.md, invariantům nebo specifikacím, platí projekt.
- Nálezy z kontroly se neopravují rovnou. Nejdřív se připraví změna přes `/openspec-propose`.
- Přes Studio MCP se pracuje jen s místem Math Fleet. Nepublikuje se a ručně postavené věci ve Workspace se nemažou. Zdrojem kódu je repozitář přes Rojo, skripty se ve Studiu přes MCP neupravují.
