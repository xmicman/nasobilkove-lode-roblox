# Design

## Context
`Board3D` dnes najde na stole 200 koulí (`findBalls`), schovává je a na jejich místo klade klony modelů `voda`, `zasah`, `potopena`, `mireni`, `mezisoucet` a `zakaz`. `BoardFlat` kreslí stejné stavy vlastními barvami a tvary (`BALL_COLORS`, `paint`, `markLook`). Co má které políčko ukázat, rozhoduje `BoardModel`, a to zůstává.

## Goals / Non-Goals

**Goals:**
- Jeden zdroj barev pro 3D i telefon.
- Méně dílů ve scéně: místo 200 koulí a klonů modelů dvě hladiny.
- Připravit vrstvu, nad kterou půjdou přidat střely a dopady.

**Non-Goals:**
- Změna `BoardModel`, pravidel, serveru, ovládání a rozvržení obrazovky.
- Střely, výbuchy, zrcadlo, mlha a zvuky.

## Decisions

**Server a klient.** Server se nemění a klient dostává stejný `MatchState`. Podoba moře se určí z `tableLevel`, vraky z `shots[].sunk` a `foeShots[].sunk`.

**`src/shared/SeaTheme.luau`.** Čistá data bez Roblox API. Barvy jsou text (`"07405c"`), klient je převede přes `Color3.fromHex`. `SeaTheme.forLevel(level)` vrátí `more` pro 1 a 2, `radar` pro 3 a pro cokoliv jiného `more`.

| Klíč | Živé moře | Radar |
|---|---|---|
| `water` (střed, okraj) | `1fc3d2`, `0a7fa6` | `06303c`, `04222c` |
| `line` (průhlednost) | `ffffff` (0,5) | `46f0e6` (0,45) |
| `edge`, `edgeText` | `06384f`, `ffffff` | `02141b`, `6ff7ec` |
| `text`, `textStroke` | `ffffff`, `06384f` | `b8fff8`, `02141b` |
| `miss`, `missRing` | `07405c`, `ffffff` | `0a2f3b`, `46f0e6` |
| `hit`, `sunk` | `e02a2a`, `6d1024` | `e02a2a`, `6d1024` |
| `goal`, `goalText` | `ffd23f`, `0b2f3f` | `ffd23f`, `0b2f3f` |
| `run`, `runText` | `fff6e6`, `0b2f3f` | `fff6e6`, `0b2f3f` |
| `blockText`, `blockStroke` (obrys křížku) | `b3261e`, `ffffff` | `ff8a7a`, `06303c` |
| `shipOutline` | žádný | `d64bff` |

**`src/client/SeaSurface.luau`.** Pro každou desku jeden tenký díl těsně nad `PLATE_TOP` a na něm jeden `SurfaceGui` s mřížkou 11 × 11. Používají se jen `Frame`, `UICorner`, `UIStroke`, `UIGradient` a `TextLabel`, žádné nahrané obrázky. Kruhy na vodě jsou dva `UIStroke` v kulatém rámečku. Pohyb hladiny dělá pomalý posun `UIGradient.Offset`.

Rozhraní: `new(pivot, board, turn, theme)`, `setCell(row, col, look)`, `setBands(row?, col?)`, `setFresh(cells, color)` a `destroy()`. `look` je `{ state, text, dim }`, kde `state` je `water`, `miss`, `hit`, `sunk`, `goal`, `run`, `ship` nebo `block`. `setCell` změní jen to, co se liší od posledního stavu.

Alternativa: 200 plochých dílů se zapuštěným textem. Zamítnuto, je pomalejší a s ničím nepomůže.

**`Board3D` zůstává vstupním bodem** se stejnými funkcemi (`render`, `renderOwn`, `renderFoeShips`, `setFresh`, `pick`, `destroy`). Vevnitř předává políčka do `SeaSurface` a sám kreslí jen lodě. Zmizí `placeMarker`, `placeLabel`, šablony značek a svatozáře jako díly. Svatozář posledního výstřelu bude obrys políčka na hladině, se stejnými barvami a blikáním.

**Vraky.** `syncShips` umí potopenou loď ztmavit. Nově ji i nakloní (`WRECK_TILT`) a klesne s ní (`WRECK_SINK`). Moře soupeře ji dostane hned ze `shot.sunk`. Směr lodě se pozná z jejích políček. `renderFoeShips` po konci partie doplní zbylé lodě poloprůhledně jako dnes.

**Hodnoty na lodích** musí být čitelné nad 3D lodí. Hladina leží pod lodí, proto pro ně zůstává malý popisek nad palubou jako dnes.

**`BoardFlat`** vezme barvy ze `SeaTheme`. `paint` a `markLook` se nahradí jednou funkcí se stejnými stavy jako `SeaSurface`. Políčko je zaoblený čtverec, ne kruh.

**Model stolu.** Nový `assets/models/stul.model.json` je stejný jako dřív, jen bez 200 koulí. Popisky v něm zůstávají, protože z nich `Board3D` bere vzor. `findBalls` zmizí. Starý stůl s koulemi se nepodporuje, ve hře ho nikdo nemá a model zůstává v historii repozitáře.

**Laditelná čísla** do `Config.luau`: `SEA_LIFT`, `SEA_PIXELS` (body na stud), `WRECK_TILT`, `WRECK_SINK`, `SEA_DRIFT_SECONDS`.

`MARKER_LIFT`, `VALUE_LIFT` a `HALO_SIZE` zůstávají:
- `MARKER_LIFT` a `SHIP_DECK` dál určují výšku popisku s hodnotou nad palubou lodě, protože hladina leží pod lodí.
- `VALUE_LIFT` dnes zvedá hodnotu nad kouli. Hodnoty na vodě se přesunou do `SurfaceGui`, takže ho nejspíš přestane něco používat. V `Config.luau` přesto zůstane, smaže se až v samostatném úklidu. Tahle změna tak nemění nic, co se týká popisků na lodích.
- `HALO_SIZE` dál používá `BoardFlat` pro obrys posledního výstřelu na telefonu a `SeaSurface` pro stejný obrys na hladině.

## Risks / Trade-offs
- **Natočení `SurfaceGui`** na horní straně je zrádné a strana 2 vidí stůl otočeně. Zmírnění: použít stejné `turn` jako dnešní popisky a hned po úkolu 2.1 zkontrolovat obě strany.
- **Ostrost čísel** v dálce závisí na `SEA_PIXELS`. Začít na 100, na telefonu případně snížit.
- **Dva `SurfaceGui` po 121 políčkách** se při změně překreslují celé. Zmírnění: `setCell` nemění, co se nezměnilo, a pohyb hladiny má jen podklad, ne políčka.
- **`Highlight` pro obrys lodí** na radaru má v Robloxu omezený počet naráz. Lodí je u stolu nejvýš šest, to stačí. V lobby s více stoly ho má jen stůl, u kterého hráč sedí.
