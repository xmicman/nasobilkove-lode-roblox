# Proposal

## Why

- **Test na tabletu 31. 12. 2026:** dítě si nevšimlo tlačítka Odejít.
- **Dnešní stav:** u stolu jsou Odejít (150 × 50) a Nastavení (160 × 50) těsně vedle sebe vlevo nahoře, na telefonu v řádku dole pod panelem. Vypadají stejně důležitě a snadno se klepne vedle.
- **Roblox** doporučuje zavedené ikony místo textu, pokud jim hráč rozumí. Ozubené kolo je pro nastavení zavedené.

## What Changes

- **Nastavení:** čtvercové šedé tlačítko (727a8c → 4a5164, stejné barvy jako nevybraná volba) jen s ozubeným kolem, bez nápisu. Je vpravo nahoře: u stolu v rohu (seznam hráčů je skrytý), mimo stůl ve stejné výšce vlevo od seznamu hráčů. Název „Nastavení“ zůstává v nadpisu okna.
- **Odejít:** červené, s ikonou dveří se šipkou ven a nápisem.
  - Během rozmísťování a souboje je vlevo nahoře a odchod se potvrzuje jako dosud.
  - Před startem a po konci partie je u hlavních akcí, v řádku s „Hrát s počítačem“, „Hrát spolu“ nebo „Hrát znovu“. Hlavní akce je širší. Tlačítko v rohu se v té době neukazuje.
- **Společné:**
  - Odejít a Nastavení nejsou nikdy vedle sebe: mezi nimi je aspoň 88 bodů.
  - Dotyková plocha obou je aspoň 44 × 44 bodů.
  - Nejsou v dolních rozích, kde má Roblox na dotyku ovládání pohybu a skoku, a nepřekrývají horní lištu Robloxu.
  - Na telefonu se řádek s Odejít a Nastavením přesune zpod panelu nad něj (na šířku) nebo nad mřížku (na výšku). Mřížka ani panel se nezmenší.
- **Seznam hráčů:** u stolu se skryje, po odchodu od stolu se vrátí. Mimo stůl je Nastavení vlevo od něj.
- **Mimo stůl:** Album a mince zůstávají vlevo nahoře, Nastavení se přesune doprava.
- **Ostatní vzhled tlačítek se nemění.**

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `hraci-stul`:
  - „Tlačítko a okno Nastavení“ dostane nové místo a podobu;
  - nové požadavky „Umístění Odejít a Nastavení“, „Odejít u hlavních akcí“ a „Seznam hráčů u stolu“.
- `rozhrani`: „Vzhled ve stylu Robloxu“ uvede šedé Nastavení.

## Impact

- **Klient:**
  - nový `src/client/HudLayout.luau` (čistý výpočet míst pro Odejít a Nastavení podle plochy, testovatelný v Lune);
  - `BoardFlat` (rozložení, řádek nahoře místo dole, ikona Odejít);
  - `SettingsView` (čtverec bez nápisu, šedý), `AlbumView` (horní řada bez Nastavení);
  - `MatchPanel` a `MatchMessages` (Odejít u hlavních akcí), `UiTheme` (ikona dveří);
  - `Main.client` (seznam hráčů, viditelnost Odejít podle fáze).
- **Testy:** sekce `hud` v `tests/scenare.json` (rozměry obrazovek a pravidla), nový `tests/hud.luau`, tlačítka v `tests/simulace.luau`.
- **Server** se nemění.
