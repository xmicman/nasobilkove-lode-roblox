# Design

## Context
- `Rewards.luau` už počítá mince (`coins`), objevy (`finds`), řadu denního úkolu (`dailyRow`, `countsForDaily`) a odměnu za den (`dailyCoins`). Vzácnost dává `MathUtils.rarity`, čísla tabulky `MathUtils.tableNumbers` (42).
- Nikdo je zatím nevolá a nic se neukládá.
- `MatchService` po výstřelu ví číslo, zasažená políčka a stranu. Ví i to, jestli stranu hraje člověk, nebo počítač (`sides[side].bot`).
- `EndBanner` ukazuje výsledek a počet výstřelů.
- Mimo stůl nemá klient žádné vlastní rozhraní.
- Názvy a popisy objevů jsou v `docs/publikovani.md`.

## Goals / Non-Goals

**Goals:**
- Všechna pravidla postupu (započtení výstřelu, výhry, dne a spojení s uloženým stavem) jako čistý modul s testy.
- Ukládání, které při výpadku nic neztratí a nikdy nepřepíše dobrý stav horším.
- Souhrn na konci partie a album mimo stůl.

**Non-Goals:**
- Barvy moře a žebříček (`barvy-a-zebricek`), odznaky (`publikovani`).
- Uzamčení relace proti hraní na dvou serverech zároveň. Sloučení v `UpdateAsync` stačí, protože se jen přičítá a sjednocuje.

## Decisions

### Stav hráče a čistý modul `src/shared/Progress.luau`
```
Progress = {
  version: 1,
  coins: number, wins: number,
  cards: { number },          -- čísla s kartou, seřazená
  finds: { string },          -- "zrcadlo", "ctverec", …
  day: number,                -- den v UTC (os.time() // 86400), ke kterému patří dailyShots
  dailyShots: { number },     -- různá čísla dnešní řady, nejvýš 3
  dailyDone: boolean,
  completedDays: number,
}
```

Funkce bez hodin a bez Roblox API:
- `Progress.new()`
- `Progress.shot(p, n, hit, hitsBefore, tableLevel, day)` započte jeden výstřel hráče. Vrátí `Gain = { coins, cards = {n?}, finds = {…}, daily = coins? }` a stav upraví na místě.
  - **Mince:** `Rewards.coins(#hit, false, level)`.
  - **Karta:** jen když `#hit > 0` a karta ještě není.
  - **Objevy:** z `Rewards.finds`, jen nové.
  - **Denní úkol:** když `day ~= p.day`, nový den: vymaže se `dailyShots` a `dailyDone`.
- `Progress.win(p, tableLevel)` vrátí mince za výhru a zvýší `wins`.
- `Progress.addGain(a, b)` sečte dva souhrny (pro souhrn partie).
- `Progress.merge(saved, delta)` spojí uložený stav se vším, co se získalo, než se ho podařilo načíst:
  - mince, výhry a splněné dny se sečtou;
  - karty a objevy se sjednotí;
  - denní úkol vezme novější den, při stejném dni sjednotí čísla a `dailyDone` dá `or`.
- `Progress.sanitize(raw)` z načtených dat udělá platný stav: neznámé klíče zahodí a čísla ohraničí. Poškozený záznam nesmí shodit server.

Testy jdou do `tests/scenare.json` (nová část `postup`):
- výstřely se zásahy a bez zásahů;
- opakovaná karta a opakovaný objev;
- denní úkol přes půlnoc UTC;
- sloučení po výpadku (500 + 40 = 540);
- sanitizace.

### Server: `src/server/ProfileService.luau`
- **DataStore:** `Progress_v1`, klíč `u<UserId>`. Data jsou jen ta z `Progress`, žádná jména.
- **Stav na hráče:** `{ saved: Progress?, delta: Progress, dirty, loading }`.
  - Dokud se nepodaří načíst, odměny se sčítají do `delta`.
  - Po úspěšném načtení je stav `merge(saved, delta)` a `delta` se vynuluje.
  - Klientovi se posílá vždy aktuální součet.
- **Načtení:** při `PlayerAdded`. Při chybě opakuje s prodlevou `PROFILE_RETRY` (10 s), dokud hráč nezmizí.
- **Uložení:** vždy přes `UpdateAsync(key, function(old) return merge(sanitize(old), delta) end)`. Uložený stav se tak nikdy nepřepíše starším a souběžný server o nic nepřijde. Po úspěchu se `delta` vynuluje.
  - Ukládá se po konci partie a při `PlayerRemoving`.
  - V `BindToClose` se ukládají všichni hráči, s časovým limitem.
  - Průběžně: `PROFILE_SAVE_SECONDS` (60) po první neuložené změně.
- **Bez přístupu k API** (Studio) nebo při chybě: jedno upozornění do výstupu (`warn`), hra jede dál. Dítě nic nevidí.
- **Volání z `MatchService`:**
  - Po každém platném výstřelu člověka: `ProfileService.shot(player, n, hit, hitsBefore, level)`, které vrátí `Gain`. Den bere `os.time() // 86400`.
  - Při výhře strany s člověkem, která nebyla nahrazena počítačem: `ProfileService.win(player, level)`.
  - `MatchService` sčítá `Gain` po stranách do `match.gains[side]`.
  - Výstřely počítače se nezapočítávají vůbec.
- **Postup pro klienta:** po každé změně postupu se klientovi pošle přes `Remotes.Progress` (RemoteEvent) jeho stav:
  ```
  { coins, wins, cards, finds, completedDays, dailyRow, dailyCount, dailyDone }
  ```
  - `dailyRow` dopočítá server z dnešního dne.
  - Klient si stav může vyžádat akcí `progress` na `Remotes.ProgressRequest`. Ta nemá žádná data a má limit `ACTION_COOLDOWN`. Nic jiného klient poslat nemůže.

### Co dostane klient v pohledu partie
`MatchView.build` dostane v `extras.rewards` souhrn strany a ve fázi `finished` ho pošle jako `payload.rewards = { coins, cards = { { number, rarity } }, finds = { "ctverec" }, daily = coins? }`. Souhrn soupeře se neposílá. Během partie se `rewards` neposílá, objevy se tak pojmenují až na konci.

### Klient
- **`EndBanner.show`:** dostane třetí řádek s odměnami, třeba „+220 mincí · Nová karta: 49 (legendární) · Objev: Čtverec · Denní úkol splněn“. Mince za denní úkol jsou v součtu, při víc kartách se ukáže jen jejich počet („7 nových karet“).
  - Na telefonu se řádek zalomí.
  - `MAX_HEIGHT` se zvětší a v `Config` zůstane jen to, co se ladí.
- **Nové `src/client/AlbumView.luau`:**
  - **Tlačítko:** vlevo nahoře tlačítko Album a vedle něj „350 mincí“. Ukazuje se jen, když hráč nesedí (řídí `Main.client` podle `TableId`).
  - **Okno:** mřížka 42 karet (7 × 6), získané karty mají barvu vzácnosti, ostatní jsou šedé. Pod mřížkou 6 objevů a pak dnešní úkol, splněné dny a výhry.
  - **Telefon:** na šířku jsou karty vlevo a zbytek vpravo, takže se nic neposouvá.
  - **Zavírání:** tlačítkem Zavřít (aspoň 44 bodů). Zavře se i samo při usednutí.
- **`Texts`:**
  - názvy a popisy objevů z `docs/publikovani.md`;
  - názvy vzácností („běžná“, „neobvyklá“, „epická“, „legendární“);
  - „Album“, „Zavřít“, „{n} mincí“ se skloňováním;
  - „Dnes: vystřel 3 různá čísla z násobilky 5. Máš 2 ze 3.“, „Dnešní úkol je splněný.“;
  - „Splněné dny: 4“, „Výhry: 12“.

### Ověření vstupů
Nový vstup od klienta je jen `ProgressRequest` bez dat, s limitem četnosti. Všechny odměny vznikají na serveru z výstřelů, které už ověřil `GameLogic.fire`.

## Risks / Trade-offs
- **DataStore ve Studiu:** ve Studiu se zapisuje do opravdového úložiště soukromé hry. Pro zkoušku je potřeba zapnout přístup k API. Vlastní postup se dá vynulovat jen ručně, nástroj na to nepřidáváme.
- **Limity DataStore:** ukládání po partii a nejvýš jednou za 60 s je hluboko pod limity i při mnoha hráčích.
- **Dva servery naráz:** postup se sčítá v `UpdateAsync`, takže se neztratí. Teoreticky se může započítat dvakrát stejný denní úkol, pokud ho hráč splní na dvou serverech v jednu chvíli. Bereme to.
- **Hraní proti počítači pro mince:** zadání to dovoluje, výhra nad počítačem se odměňuje stejně. Žebříček to řeší až v další změně.
