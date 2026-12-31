# Tasks

## 1. Data odznaků (bez Roblox API)

- [x] 1.1 `src/shared/FindBadges.luau`: `ORDER`, `BADGES` (6 různých barev a značek), `LOCKED` a `list(finds)`.
- [x] 1.2 `tests/scenare.json`: sekce `odznaky` (seznam objevů → odznaky na konci partie, včetně opakování, neznámého id a prázdného seznamu). Test v Lune: 6 různých barev, každý objev z `Rewards` má odznak.
- [x] 1.3 `MatchMessages.banner` vrátí i seznam odznaků. Test v `tests/messages.luau`.

## 2. Klient

- [x] 2.1 `src/client/BadgeView.luau`: medaile a sedm značek z `Frame`ů, škálované podle velikosti.
- [x] 2.2 `AlbumView`: odznak vlevo v řádku objevu, pořadí z `FindBadges.ORDER`, šedý odznak pro nezískaný objev.
- [x] 2.3 `EndBanner`: řada odznaků pod odměnami, výška karty a `share` s ní počítají.
- [x] 2.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Počítač: album s žádným, jedním a všemi objevy. Barvy se liší, značky jsou čitelné a otazníky jsou šedé. Partie s novým objevem (např. vystřelit 36) ukáže na konci odznaky.
- [x] 3.2 Device Simulator 667 × 375 na šířku i na výšku: album i nápis na konci se vejdou, odznak má aspoň 28 bodů.
