# Proposal

## Why

Hru zatím umí jen česky. Plán (`docs/zadani.md`) počítá s angličtinou po české verzi a texty mají být na jednom místě. Teď před publikováním je vhodná chvíle: přibylo okno Nastavení, kam volba jazyka patří, a dítě ze Slovenska nebo odjinud dostane hru, které rozumí.

## What Changes

- **Volba v Nastavení:** nový řádek Jazyk s tlačítky „Čeština“ a „English“, každý název ve svém jazyce.
- **První spuštění:** jazyk se určí podle Robloxu a zařízení: čeština nebo slovenština → čeština, jinak angličtina. Ruční volba má vždy přednost a ukládá se k postupu jako ostatní nastavení.
- **Přepnutí** platí hned, bez nového připojení, i během partie. Každý hráč u stolu má svůj jazyk nezávisle na soupeři.
- **Přeložené je vše, co hráč čte:**
  - zprávy, tlačítka, nápověda a množná čísla;
  - názvy stolů, karet, objevů a barev;
  - chybové zprávy a vysvětlení čísla mimo tabulku;
  - nápis konce partie, album a Nastavení;
  - cedulky u stolů, stany na ostrůvcích, tabule se žebříčkem a jméno postavy počítače.
- **Server posílá jen kódy a čísla,** texty skládá klient. Texty ze sdílených modulů (`Config` názvy stolů, `MathUtils.whyMissing`, `Leaderboard`, `TableSign`, `ComputerCaptain`) se přesunou do jazykových balíčků klienta.
- **Příklady** (6 × 5 = 30) jsou ve všech jazycích stejné.
- **Anglické texty** jsou krátké a dítě nehodnotí, stejně jako české.
- **Test** ověří, že oba jazyky mají stejné klíče, žádný text nechybí a žádný není prázdný.
- **Seznam hráčů Robloxu:** sloupce Výhry a Mince jsou společné pro celý server, proto dostanou názvy bez jazyka, ikony „🏆“ a „🪙“.
- **Zásada v `CLAUDE.md`** „Texty pro děti jsou krátké, česky…“ se rozšíří na češtinu a angličtinu.
- **Mimo rozsah:** další jazyky (struktura je na ně připravená), překlad jmen hráčů z Robloxu, automatický překlad Robloxu (vypne se, aby nepřekládal po svém).

## Capabilities

### New Capabilities
- `jazyk`: volba jazyka, výchozí jazyk, okamžité přepnutí, jazyk každého hráče zvlášť, úplnost překladu a texty ve světě.

### Modified Capabilities
- `hraci-stul`: „Tlačítko a okno Nastavení“ s řádkem Jazyk.
- `postup-hrace`: „Uložení postupu“ a „Klient vidí jen svůj postup“, nastavení obsahuje jazyk.
- `zebricek`: „Tabule se žebříčkem“ s nadpisy v jazyce hráče a „Seznam hráčů“ s názvy sloupců bez jazyka.

## Impact

- **Klient:**
  - `src/client/Texts.luau` se rozdělí na `src/client/lang/cs.luau` a `src/client/lang/en.luau` a na přepínač jazyka;
  - všechny pohledy (`BoardFlat`, `MatchPanel`, `AlbumView`, `ColorShop`, `EndBanner`, `SettingsView`, `MatchMessages`) přepíšou texty po změně jazyka;
  - nový `src/client/WorldTexts.luau` pro cedulky, stany, tabuli a jméno počítače.
- **Sdílené moduly:** `Config` (bez názvů stolů), `MathUtils.whyMissing` → kód s čísly, `Leaderboard`, `TableSign` (kódy místo textů), `ComputerCaptain` (index jména), `Progress`/`SettingsSync` (pole `language`).
- **Server:**
  - `TableService` (kód cedulky a jméno počítače jako atributy);
  - `LeaderboardService` (stav tabule jako atribut, ikony ve `leaderstats`);
  - `ProfileCore` (ověření jazyka).
- **Testy:** nový `tests/lang.luau` a sekce `jazyk` v `tests/scenare.json`. Úprava `tests/texts.luau`, `tests/messages.luau` a `tests/lobby.luau`.
- **Dokumenty:** `CLAUDE.md`, `docs/zadani.md`.
