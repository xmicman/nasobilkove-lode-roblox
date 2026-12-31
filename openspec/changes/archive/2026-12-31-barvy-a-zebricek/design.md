# Design

## Context
- **Postup:** drží ho `ProfileCore` (čistý modul s `Env`) a `ProfileService` ho napojuje na DataStore. Ukládá se přes `UpdateAsync` a `Progress.merge`, které uložený stav se změnami (delta) jen spojí. Proto zatím všechno jen přibývá: mince, výhry, karty.
- **Mince:** `Progress.State.coins` dnes znamená mince získané celkem. Nic se neutrácí, takže zůstatek a získané mince jsou totéž.
- **Podoba moře:** `SeaTheme` má podoby `more` a `radar`, `SeaTheme.forLevel` vybírá podle stolu. Používají je `Board3D`, `SeaSurface` a `BoardFlat` (okraj desky má natvrdo `SeaTheme.more`).
- **Album:** `AlbumView` má jedno okno s kartami, objevy a dnem.
- **Simulace:** `tests/sim` umí spustit `ProfileCore` s úložištěm, které selhává.

## Goals / Non-Goals
**Goals:**
- Nákup a volba barvy bezpečně na serveru, beze ztráty při výpadku nebo odpojení.
- Barva jen na obrazovce kupujícího, stavy políček dál čitelné.
- Žebříček ze všech serverů bez zátěže DataStore a bez soukromých údajů.

**Non-Goals:**
- Vlastní pořadí hráče mimo desítku.
- Denní nebo týdenní žebříčky.
- Ochrana proti nákupu stejné barvy na dvou serverech v tutéž vteřinu. Spojení to vyřeší (barva jednou, mince dvakrát), riziko je zanedbatelné a nic se neztratí.

## Decisions

**Utracené mince jako další rostoucí číslo.** `coins` zůstane „získané celkem“. Nově přibude `spent` (utracené celkem), `colors` (koupené barvy) a `color` (zvolená barva). Zůstatek je `coins - spent`.
- Spojení: `spent` se sčítá stejně jako `coins`, `colors` se sjednocují.
- `color` v deltě znamená „hráč zvolil“ a v uloženém stavu přepíše starší volbu.
- Starý uložený stav nemá `spent` ani `colors`, takže `sanitize` dá 0 a prázdný seznam. Hráč má zůstatek rovný dosavadním mincím a Modré moře. Migrace ani nový klíč DataStore nejsou potřeba.
- *Alternativa:* odečítat z `coins`. Rozbilo by to spojení (záporná delta proti `math.max(0, …)` v `sanitize`) i žebříček získaných mincí.

**Pravidla nákupu v `Progress`.**
- `Progress.buy(state, id)` vrátí kód: `ok`, `owned`, `unknown`, `too_poor`.
- `Progress.choose(state, id)` vrátí `ok`, `not_owned`, `unknown`.
- Ceny a pořadí barev jsou v `Config.SEA_COLORS`: `{ id, price }` pro `modre` 0, `bonbony` 200, `koral` 600, `perlet` 1500.
- Pravidla jsou čistá a pokryje je `tests/scenare.json`.

**Server: `ProfileCore.buy` a `ProfileCore.choose`.**
- Přijde požadavek přes `ProgressRequest`. Server ověří, že `action` je řetězec `"buy"` nebo `"choose"` a `id` je řetězec z `Config.SEA_COLORS`.
- Limit četnosti je `ACTION_COOLDOWN` (0,1 s) a k tomu `PURCHASE_COOLDOWN` (0,5 s) mezi nákupy.
- Před načtením (`loaded == false`) se nákup odmítne. Zůstatek ještě není známý.
- Po úspěchu se změna zapíše do delty, klient hned dostane souhrn a uloží se hned (`saveSoon`).
- Neplatný požadavek server zahodí bez odpovědi. Klient tlačítko stejně zablokuje sám podle souhrnu.

**Souhrn pro klienta** (`Progress.Summary`, posílá se jen vlastníkovi):
- `coins` je nově zůstatek, takže pilulka u Albumu i album ukazují, co jde utratit;
- nově `earned` (získané celkem), `colors` (koupené) a `color` (zvolená).

Klient nedostane nic o jiných hráčích kromě tabule a `leaderstats`.

**Barvy moře v `SeaTheme`.**
- Tři nové podoby živého moře: `bonbony` (růžovofialová voda), `koral` (tyrkysově zelená s korálovým okrajem) a `perlet` (světle šedomodrá perleťová, tmavá čísla).
- Mění se `water`, `waterEdge`, `line`, `edge`, `edgeText`, `text`, `textStroke`, `miss`, `missRing` a `glow`. Zásah, potopená loď, cíl a mezisoučty zůstávají stejné jako u Modrého moře, aby se stav četl všude stejně.
- `SeaTheme.forLevel(level, color)`: těžký stůl vrátí radar, jinak podobu zvolené barvy (neznámá barva dá `more`).
- Test v Lune ověří kontrasty u každé podoby:
  - stejné dvojice jako u Modrého moře (čísla proti obrysu, okraj, cíl, mezisoučty, křížek, kruhy vody) aspoň 4,5 : 1;
  - zásah, voda (`miss`) a potopená loď proti vodě aspoň takový kontrast jako na Modrém moři.

  Pevná hranice 3 : 1 proti vodě nejde: ani Modré moře ji u červeného zásahu nesplňuje (2,2 : 1). Stav se tam čte tvarem. Žlutý cíl a mezisoučty mají i na Modrém moři nízký kontrast proti vodě, poznají se podle otazníku a čísla.

**Klient.**
- `Main.client` si pamatuje poslední souhrn. Při výběru podoby moře volá `SeaTheme.forLevel(payload.tableLevel, summary.color)`.
- `BoardFlat` bere barvu okraje z aktuální podoby místo natvrdo `SeaTheme.more`.
- Barva se nemění uprostřed partie: hráč u stolu album nevidí, takže změnit ji nemůže.

**Album se záložkami.**
- `AlbumView` dostane nahoře dvě záložky (Album, Barvy moře), každou aspoň 44 bodů vysokou.
- Záložka barev je mřížka 4 karet: na šířku 4 × 1, na výšku 2 × 2. Každá karta má:
  - název;
  - náhled 3 × 3 políček (voda, voda se dvěma kruhy, zásah, potopená loď) v barvách podoby;
  - cenu nebo „Zdarma“;
  - tlačítko Koupit, Použít, nebo nápis „Používáš“;
  - pod neaktivním Koupit text „Ještě N mincí.“.
- Potvrzení je malý panel přes okno alba: „Koupit Bonbony za 200 mincí?“ s tlačítky Koupit a Zpět.
- Výpočet stavu karet (co je koupené, co chybí, jaký text) dělá čistá funkce `ColorShop.cards(summary)` v `src/client`, testovaná v Lune.

**Žebříček: `LeaderboardService` na serveru a čistý `Leaderboard` ve shared.**
- **Zápis:** `ProfileCore` po úspěšném uložení zavolá `env.onSaved(player, state)`. `ProfileService` ho předá `LeaderboardService`, který zapíše `SetAsync(key, wins)` do OrderedDataStore `Wins_v1` a `SetAsync(key, coins)` do `Coins_v1`.
  - Zapisuje se jen při změně hodnoty a jen pro `UserId > 0`.
  - Ukládání postupu běží nejvýš jednou za 60 s, takže limit zápisů DataStore je daleko.
- **Čtení:** každých `LEADERBOARD_REFRESH` sekund (60) `GetSortedAsync(false, 10)` pro oba obchody.
  - Jména přes `UserService:GetUserInfosByUserIdsAsync` (`DisplayName`), s mezipamětí.
  - Při chybě zůstane poslední pořadí a vypíše se jedno upozornění.
- **`Leaderboard.rows(entries, names)`** (čisté): seřadí, vyhodí nuly a záporná id, ořízne na 10 a připraví texty „1. Jméno 15“ s mezerami v tisících („1 240“). Testuje se v Lune.
- **Tabule:** model `Zebricek` ve `Workspace`, deska se `SurfaceGui` (dva sloupce, 10 řádků, nadpis „Žebříček“).
  - Server ji postaví vedle startu hráče na straně `Seat1`, čelem k místu startu a zády ke stolu, takže od stolu není vidět. Poloha je v `Config` (`LEADERBOARD_OFFSET`).
  - Když `Zebricek` už existuje, server jen hledá jeho `SurfaceGui` a píše do něj.
  - Texty jsou statické, žádná animace.
- **`leaderstats`:** složka u každého hráče s `IntValue` „Výhry“ a „Mince“ (získané celkem). Server je přepíše při každém `push` souhrnu.

**Co klient dostane navíc:** jen souhrn vlastního postupu (s `earned`, `colors`, `color`), replikovaný text tabule a `leaderstats` (jméno, výhry, získané mince všech hráčů na serveru). Uložený stav jiných hráčů nedostane nikdy.

## Risks / Trade-offs
- [Záporný zůstatek po souběžném nákupu na dvou serverech] → Zůstatek se zobrazuje jako `max(0, coins - spent)` a nákup ho kontroluje. Prakticky to nenastane.
- [OrderedDataStore nejde ve Studiu bez přístupu k API] → Tabule ukáže „Žebříček se načítá.“ a jedno upozornění. `leaderstats` funguje.
- [Hráči ve Studiu mají záporné `UserId`] → Do žebříčku se nezapisují, v `leaderstats` jsou.
- [Perleť je světlá a čísla na ní by zanikla] → Má tmavá čísla a test kontrastu to hlídá.
- [Tabule může překážet v pohybu] → Stojí na kraji písku a má kolizi jen v desce. Ověří se ve Studiu.

## Migration Plan
Beze změny klíče DataStore. Starý stav projde přes `sanitize`: `spent = 0`, `colors = {}`, `color = "modre"`. Pozor na opačný směr: starší verze hry neznámá pole při `sanitize` zahodí a při uložení by koupené barvy a utracené mince smazala. Po publikaci proto nesmí běžet staré servery. Hra je zatím soukromá a bez veřejných serverů, takže stačí publikovat a zavřít otevřené testy. Později to řeší „Restart servers“ v Creator Hubu, což se zapíše do změny `publikovani`.

## Open Questions
- Přesné odstíny tří barev se doladí ve Studiu. Test kontrastu je hranice, ne výběr.
