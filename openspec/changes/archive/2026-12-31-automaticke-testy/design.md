# Design

## Context
`MatchService` (636 řádků) a `ProfileService` (276) mají celou logiku partie a postupu přímo u Roblox API. Z Robloxu potřebují jen tohle:
- **`MatchService`:**
  - `task.delay` (rozmístění, prodleva počítače, limit na tah);
  - `os.clock` (odpočet, četnost úkonů, délka tahu);
  - `Random.new()`;
  - `TableService.occupant`, `level`, `leave` a `onChange`;
  - atributy hráče `TableId` a `Side` (`seatOf`);
  - `RemoteEvent:FireClient`, `Players.PlayerRemoving` a `player.Parent == Players`.
- **`ProfileService`:**
  - `DataStoreService` (`GetAsync`, `UpdateAsync`), `task.delay`, `os.time`, `warn`;
  - `RemoteEvent` a `Players`, včetně událostí `PlayerAdded` a `PlayerRemoving`.

Hráč se v logice používá jen jako klíč a k porovnání. Na klientovi `Main.client` (939 řádků) počítá výzvy, zprávy k událostem, řádky infa a popisky tlačítek uvnitř relace, takže se to nedá otestovat. Tam byly poslední chyby. Testy v Lune (`tests/run.luau`) dnes načítají čisté moduly přes `require("../src/...")`.

## Goals / Non-Goals

**Goals:**
- Skutečný kód partie a postupu poběží v Lune s náhražkami, bez kopií logiky.
- Deterministický virtuální čas a náhoda, běh do 10 sekund.
- Co hráč vidí (info a tlačítka) jde ověřit bez vykreslování, stejným kódem jako ve hře.
- Chování hry ve Studiu se nezmění.

**Non-Goals:**
- Klikání ve Studiu a snímky obrazovky, to přijde až se Studio MCP.
- 3D stůl, kamera, efekty a rozložení na obrazovce.
- `TableService` (sedadla, skok, svar s postavou) zůstává jen pro ruční zkoušku. Simulace sedadla nahradí.

## Decisions

### Logika do čistých modulů s prostředím `Env`
`src/shared/TableMatch.luau` převezme celý obsah `MatchService`, místo Roblox API ale použije `Env`:

```
Env = {
  now: () -> number,                         -- os.clock
  delay: (seconds, fn) -> (),                -- task.delay
  newRandom: () -> (a, b) -> number,         -- Random.new():NextInteger
  seatOf: (player) -> (tableId?, side),      -- atributy TableId/Side ověřené proti occupant
  occupant: (tableId, side) -> Player?,
  level: (tableId) -> number,
  leave: (player) -> (),                     -- TableService.leave
  connected: (player) -> boolean,            -- player.Parent == Players
  send: (player, payload?) -> (),            -- MatchState:FireClient
  profile: { shot, win, saveSoon },          -- ProfileCore pro tohoto hráče
}
```

API pro adaptér:
- `TableMatch.new(env)` vrátí objekt s metodami `action(player, name, data)`, `seatChanged(tableId, side, player?)` a `playerRemoving(player)`;
- pro testy navíc `match(tableId)` (jen čtení stavu).

`src/server/MatchService.luau` už jen sestaví `Env` z Robloxu a připojí `RemoteEvent`, `TableService.onChange` a `PlayerRemoving`.

Stejně `src/shared/ProfileCore.luau` převezme `ProfileService`, se stejnou ochranou před ztrátou dat, s `Env`:
```
{ store: { get(key), update(key, fn) } (smí vyhodit chybu), delay, today, warn, send, connected }
```
`ProfileService` sestaví `store` z `DataStoreService`.

Alternativa byla mockovat Roblox globály (`game`, `task`, `Instance`) a spouštět serverové skripty beze změny. Zavrhnuto: mocků by bylo hodně, byly by křehké a `script.Parent` a `WaitForChild` v Lune nefungují. `Env` je malý a čitelný.

### Klient: `src/client/MatchMessages.luau`
Čistý modul bez Roblox API, závislý jen na `Texts`, `MathUtils` a `Placement`. Převezme z `Main.client`:
- `prompt(payload, ctx)` (výzva bez zprávy);
- `describe(payload, event, ctx)` (zpráva k události);
- `infoLines(payload, ctx)` (upozornění na tah, zpráva, čekání, připomínka počítače, nápověda);
- `buttons(payload, ctx)`: viditelnost, popisky a aktivita tlačítek startu, Hotovo, Vodorovně, Náhodně, Hrát znovu a výstřelu na lehkém stole;
- `fireTitle(payload, ctx)`.

`ctx` drží jen věci z klienta: `tapToFire`, `touch`, běžící efekt (`by`), aktuální zprávu, zamířené číslo a nápovědné řádky. `Main.client` volá tyto funkce a výsledek předá `MatchPanel.render`, který se nemění. Tvar `MatchPanel.View` zůstane stejný.

### Simulace: `tests/sim/`
- **`Clock.luau`:** virtuální čas a fronta odložených úloh.
  - `delay(s, fn)` naplánuje úlohu;
  - `advance(s)` spouští úlohy podle času, včetně těch, které se během běhu nově naplánují;
  - `now()`, `today()` (pevně 30. 12. 2026, lze změnit).
- **`Store.luau`:** úložiště v paměti s přepínači `failGet` a `failUpdate` (počet selhání) a čtením uloženého stavu pro kontrolu.
- **`World.luau`:** sestaví `TableMatch` a `ProfileCore` s náhražkami.
  - **Hráči:** tabulky `{ name = "Seat1-hráč" }`.
  - **Sedadla:** `sit(player, side)` a `stand(player)` volají `seatChanged` jako `TableService`. `join` a `quit` volají `PlayerAdded` a `PlayerRemoving`.
  - **Náhoda:** deterministická (lineární kongruenční generátor se semínkem).
  - **`send`:** uloží payload do simulovaného klienta.
- **`Client.luau`:** simulovaný hráč.
  - Pamatuje si poslední payload, zprávu (jako `Main.client`) a souhrn postupu.
  - Metody `info()` a `buttons()` přes `MatchMessages`.
  - Úkony `start`, `place(row, col, vertical)`, `random`, `ready`, `fire(n)`, `again` a `leave` jdou přes `TableMatch.action`. Mezi úkony posune čas o 0,2 s, aby neplatil limit četnosti, pokud test výslovně nechce opak.
  - Efekty letu střel se v simulaci nepřehrávají: zpráva se ukáže hned, jako při „Efekty: méně“.
- **Pomocníci:**
  - `fleet` rozmístí známé lodě, aby šlo střílet přesně;
  - `sinkAll(client, foeShips)` vystřelí čísla, která potopí všechny lodě soupeře.

### Průchody: `tests/simulace.luau`
Každý průchod je funkce s názvem. Volá `expect(„{průchod}: {krok}“, dostal, čekám)` z `tests/run.luau`. Data jsou přímo v kódu, ne v `scenare.json`: jde o průběh, ne o tabulku pravidel. Seznam odpovídá specifikaci:
- dva průchody s počítačem;
- partie ve dvou;
- odveta;
- přisednutí;
- tři odchody;
- limit na tah (čtyři kroky);
- odměny a ukládání (odpojení, výpadek načtení, výpadek uložení);
- ochrana před klientem.

### Postup refaktoru
Aby se ve hře nic nerozbilo:
1. Nejdřív `MatchMessages` a `Main.client` na něm. Ruční kontrola Hotovo a konce partie.
2. Pak `ProfileCore` a `TableMatch`. Kód se přesune, v adaptérech zůstane jen napojení.
3. Nakonec simulace. Když simulace najde rozdíl proti specifikaci, opraví se kód a do souhrnu se to napíše jako nalezená chyba.

## Risks / Trade-offs
- **Velký přesun kódu:** server se znovu přepisuje. Chybu by měly najít právě nové simulace a zbytek krátká ruční zkouška ve Studiu (partie s počítačem a ve dvou, album).
- **Náhražky se můžou lišit od Robloxu:** například `TableService` volá posluchače přes `task.spawn`, simulace synchronně. Pořadí událostí při současném odchodu a usednutí se proto může lišit, ruční zkouška zůstává.
- **Zprávy na klientovi:** závisí i na efektech a nápovědě, simulace pokrývá jen cestu bez efektů. Míření a nápověda na středním a těžkém stole zůstávají v dnešních testech `board` a `placement`.
- **Rozsah:** je to víc než jedno odpoledne programování. Ruční zkouška je ale krátká a po změně se ruční dohrávání partií skoro nebude opakovat.
