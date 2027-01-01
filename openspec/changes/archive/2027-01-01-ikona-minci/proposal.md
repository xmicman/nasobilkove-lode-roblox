## Why

Na tabuli žebříčku je v zeleném řádku „Ty: 🏆 5 · ▯ 3 250“: místo mince je prázdný obdélník. Emoji mince 🪙 je z novější sady Unicode a písmo Robloxu ho neumí nakreslit. Stejné emoji je v názvu sloupce mincí v seznamu hráčů vpravo nahoře, takže dítě tam vidí stejný obdélník.

## What Changes

- **Mince jako 💰:** v zeleném řádku tabule i v názvu sloupce seznamu hráčů se 🪙 nahradí pytlem peněz 💰. Je to starší emoji, které Roblox kreslí spolehlivě, stejně jako pohár 🏆.
- **Řádek hráče bez „Ty:“:** zelený řádek je jen „🏆 5 · 💰 3 250“. Že jde o vlastní výsledek, je jasné z barvy a místa.
- **Zarovnaná čísla:** ve sloupcích Výhry a Mince jsou pořadí a jméno vlevo a čísla ve zvláštním sloupci zarovnaná doprava pod sebou.
- **Test:** žádný text pro hráče ani název sloupce nesmí obsahovat 🪙.
- **Nepatří sem:** uložené mince, klíče v úložišti, rám a barvy tabule, nadpisy „Výhry“ a „Mince“.

## Capabilities

### New Capabilities

### Modified Capabilities
- `zebricek`: název sloupce mincí v seznamu hráčů, řádek hráče na tabuli bez „Ty:“ a s 💰, čísla ve sloupcích zarovnaná doprava.

## Impact

- `src/shared/Leaderboard.luau`: `Leaderboard.COINS = "💰"`.
- `src/client/lang/cs.luau`, `en.luau`: `boardMine` bez „Ty:“/„You:“ a s 💰, `boardRow` nahradí `boardName` (jen pořadí a jméno).
- `src/server/LeaderboardService.luau`: ke každému sloupci label `…Cisla` zarovnaný doprava.
- `src/client/WorldTexts.luau`: jména a čísla do dvou labelů.
- `tests/leaderboard.luau`, `tests/scenare.json`: nový název sloupce a řádek, kontrola, že 🪙 nikde není.
- Uložená data se nemění. Název sloupce v seznamu hráčů není klíč v úložišti, jen jméno hodnoty v `leaderstats`.
