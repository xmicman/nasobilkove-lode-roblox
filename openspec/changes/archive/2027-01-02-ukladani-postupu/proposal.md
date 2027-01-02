## Why

Kontrola kódu (`/roblox-dev:review`, 2. 1. 2027) našla v ukládání postupu pět míst, kde se při výpadku úložiště Robloxu nebo při souběhu může postup ztratit, zdvojit nebo ukázat špatně. Nejvážnější: když se uložení při vypínání serveru nepovede, server už nepočká na další pokus a dítě přijde o mince a karty z poslední partie. Před publikováním (`publikovani`) to chceme mít spolehlivé.

## What Changes

- **Vypínání serveru:** nepovedené uložení se při vypínání zkouší znovu hned (ne až za 10 s) a server čeká, dokud není uložený postup všech hráčů, i těch, kteří už odešli, nejdéle do limitu Robloxu. Limit čekání přejde do `Config`.
- **Neznámá pole:** uložený postup si ponechá pole, kterým server nerozumí (zapsal je novější server při postupné aktualizaci). Dnes je starší server při zápisu smaže.
- **Volba barvy:** volba barvy, která už je zvolená, nic neukládá. Volba jiné koupené barvy se uloží průběžně (do 60 s a vždy při odchodu), ne hned. Nákup se dál ukládá hned.
- **Načtení a ukládání se nepotkají:** načtení postupu nepoběží současně s ukládáním téhož hráče a naopak. Postup v paměti tak nikdy neukáže méně, než je uloženo.
- **Před načtením postupu:** dokud se postup hráče nenačetl, denní úkol se nevyhodnotí (čísla se jen zapamatují a úkol se dokončí a odmění po načtení, nejvýš jednou za den) a karty ani objevy se na konci partie neohlásí jako nové, protože server neví, jestli je hráč už nemá. Získané karty a objevy se i tak uloží.

Co hráč uvidí: při běžném provozu nic nového. Při výpadku úložiště nepřijde o postup z poslední partie, nedostane denní odměnu dvakrát a neuvidí „Nová karta“ u karty, kterou už má.

Do změny nepatří: zamykání relace (session locking), přechod na ProfileStore nebo jinou knihovnu, změna klíče úložiště (`Progress_v1`) a výkonové nálezy 6 až 17 z téže kontroly.

## Capabilities

### New Capabilities

Žádné.

### Modified Capabilities

- `postup-hrace`: upravený požadavek „Uložení postupu“ (server nic nepřidává, ale cizí pole neubírá) a nové požadavky „Uložení při vypínání serveru“, „Pole od novějšího serveru“, „Postup před načtením“ a „Načtení a uložení se nepotkají“.
- `barvy-more`: požadavek „Volba barvy“ (kdy se volba uloží a že opakovaná volba nic neukládá).

## Impact

- Kód: `src/shared/ProfileCore.luau`, `src/shared/Progress.luau`, `src/server/ProfileService.luau` (čekání při vypínání), `src/shared/Config.luau` (limit čekání a krátký pokus při vypínání).
- Testy: `tests/simulace.luau` (nové scénáře výpadku a vypínání), `tests/sim/Store.luau` (úložiště, které umí souběh), `tests/scenare.json`.
- Dokumentace: `docs/plan.md` (nový řádek změny).
- Uložená data: tvar zůstává (`version = 1`), starší uložení se načtou beze změny. Klient ani zprávy mezi klientem a serverem se nemění.
