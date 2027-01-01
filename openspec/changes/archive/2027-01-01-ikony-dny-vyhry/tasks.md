## 1. Štítek a ikony

- [x] 1.1 `src/client/StatBadge.luau`: štítek s ikonou, velkým číslem a popiskem, druhy `days` (modrý, kalendář se zaškrtnutím) a `wins` (zlatý, pohár) z tvarů.
- [x] 1.2 Texty `STAT_DAYS` a `STAT_WINS` v `cs.luau` a `en.luau`. `Texts.days` a `Texts.wins` odstranit, pokud je nic jiného nepoužívá.

## 2. Album

- [x] 2.1 `AlbumView`: řádek `Statistika` jako dva štítky vedle sebe, výšky řádků sloupce upravit, číslo přes `Texts.formatNumber`.
- [x] 2.2 Testy v `tests/texts.luau` a `tests/scenare.json`: popisky v obou jazycích, 1250 česky „1 250“ a anglicky „1,250“, stejné klíče v `cs` a `en`.

## 2b. Úpravy po první zkoušce

- [x] 2b.1 `StatBadge`: písmo čísla a popisku pevně podle výšky štítku.
- [x] 2b.2 `AlbumView`: odstranit vysvětlivku vzácností, `rarityReason` z `cs`/`en`, její test a scénáře `album.vzacnosti`. Test, že album vysvětlivku nemá.
- [x] 2b.3 `AlbumView`: mezera nad úvodní větou a mezi větou a kartami.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Na počítači: album ukazuje oba štítky s ikonou, velkým číslem a popiskem v češtině i angličtině, bez vysvětlivky vzácností, úvodní věta s mezerou.
- [x] 3.2 V emulátoru telefonu 667 × 375: oba štítky celé vedle sebe pod denním úkolem, popisek čitelný.
