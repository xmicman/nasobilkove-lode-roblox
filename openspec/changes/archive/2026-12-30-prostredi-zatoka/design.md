# Design

## Context
`TableService.buildTable` staví stůl na `Config.TABLE_SPOT` ve výšce, kterou zjistí paprskem shora (`floorHeight`). Ve `Workspace` je z šablony Baseplate, jeho povrch může být kdekoliv. `SeaSurface` má `SEA_LIGHT = 0`, takže osvětlení scény barvy mřížky nemění.

Model `zatoka` má počátek uprostřed paluby v úrovni podlahy stolu. Strana 1 je na +Z, strom vzadu vlevo z pohledu strany 1. Skupiny v modelu: `More`, `Ostrov`, `Paluba`, `Strom`, `Koruna`, `Lampiony` (`Lampion1` až `Lampion4`), `Drobnosti`, `Obzor`, `Majak`, `Mraky` (`Mrak1` až `Mrak5`), `Hranice` a díl `Start` (`SpawnLocation`). Díly, které v noci svítí, se jmenují `Lampa`. Dvě z nich mají `PointLight` `Svetlo`, ve dne vypnuté.

## Goals / Non-Goals

**Goals:**
- Klidné okolí, které nepřidá telefonu znatelnou zátěž.
- Základ, na který naváže `lobby`.

**Non-Goals:**
- Terén a voda z Roblox Terrain, nahrané meshe a textury, počasí, střídání dne podle času.

## Decisions

**Server.** `EnvironmentService.start()` běží před `TableService.start()`. Když ve `Workspace` není `Zatoka` ani `GameTable`, naklonuje `Assets.zatoka`, nastaví `WorldPivot = CFrame.new()` stejně jako u stolu a postaví ji na `TABLE_SPOT` do výšky podlahy plus `ENV_LIFT`. `TableService` pak svým paprskem najde palubu a postaví stůl na ni, jeho kód se nemění.

`ENV_LIFT` je 3 study: spodek hladiny leží 2,7 studu pod palubou, takže moře Baseplate zakryje a nic se nemusí mazat ani skrývat.

**Začátek hráče.** Cizí `SpawnLocation` by zůstal pod hladinou. Server mu proto za běhu nastaví `Enabled = false`, ale jen když zátoku sám postavil. V uloženém místě se nic nemění.

**Klient dostane** jen to, co už má: atributy `TableId` a `Side` a `payload.tableLevel` v pohledu ze serveru. Server o dni a noci neví a nic nového neposílá. Atribut `Level` na modelu stolu klient nečte: stůl postavený serverem ho nemá a nastavuje se až během hry, kdežto `tableLevel` je stejné číslo, podle kterého server řídí pravidla.

**`EnvironmentController`** nastavuje `Lighting` a `Atmosphere` jen místně, proto noc vidí jen sedící hráč:
- `day()` při startu klienta a vždy po odchodu od stolu nebo obnovení postavy (ze stejného místa jako `CameraController.stand`).
- U stolu `Main.client.apply` volá `setNight(tableLevel == 3)`. Dokud pohled nepřišel, je den. Ve fázi `placing` a `battle` se den a noc nepřepne, takže změna `Level` během souboje se projeví až s novou partií.
- Přechod přes `TweenService` za `ENV_FADE_SECONDS`. Nový přechod zruší rozjetý, stejně jako v `CameraController`. S „Efekty: méně“ se hodnoty nastaví hned.
- `ClockTime` se nepřelévá, přepne se v půlce přechodu, kdy je scéna nejtmavší. Jinak by přes stůl přejely stíny celého dne.
- `Lampa` v noci dostane materiál `Neon`, `Svetlo` se zapne. Paprsek majáku jsou dva objekty `Beam`, které klient vytvoří a otáčí.
- Na model se čeká přes `WaitForChild` s časovým limitem. Když není (ručně postavený stůl), přepíná se jen osvětlení.

**Výchozí hodnoty** v `Config.luau`, doladí se ve Studiu:

| | `DAY` | `NIGHT` |
|---|---|---|
| `ClockTime` | 14 | 0 |
| `Brightness` | 2,5 | 1,5 |
| `Ambient` | `8c96a0` | `4a5a86` |
| `OutdoorAmbient` | `a0aab4` | `5a6ea0` |
| `Atmosphere.Density` | 0,28 | 0,25 |
| `Atmosphere.Color` | `d3f0f7` | `2c5488` |

Další čísla: `ENV_LIFT = 3`, `ENV_FADE_SECONDS = 1.5`, `CLOUD_DRIFT = 6` a `CLOUD_SECONDS = 40`, `LANTERN_SWAY = 3` stupně, `BEACON_SECONDS = 12` na otočku.

**Méně efektů.** `EnvironmentController.setFewerEffects(on)` volá `Main.client` při startu a při přepnutí. Mraky, houpání lampionů a otáčení paprsku majáku se zastaví, lampiony a maják v noci dál svítí. Volba je v klientské proměnné `fewerEffects`, takže platí i po odchodu od stolu.

**Stůl v noci.** Hladina světlo ignoruje (`SEA_LIGHT = 0`). Lodě, vraky a mlha jsou obyčejné díly, v noci ztmavnou. Když budou moc tmavé, zvedne se `NIGHT.Ambient` a `OutdoorAmbient`, k lodím se žádná světla nepřidávají. Mlha je `SmoothPlastic` bez `Neon`, v noci proto ztmavne spolu se scénou a neoslňuje. Plameny jsou `ParticleEmitter` s `LightEmission` a svítí samy.

**Výkon.** Stín vrhá jen strom, sloupky, kameny, člun a sud. Dekorace nemají `CanTouch`. `CanQuery` mají jen díly ostrova a paluby, na které míří paprsek hledající podlahu pro stůl. Ve skupinách `Drobnosti` a `Strom` je vypnuté přímo v modelu, kolize kamenů, člunu a kmene zůstává. Mraky se posouvají se přes `PivotTo` nejvýš desetkrát za sekundu. Sedícímu hráči se mraky a lampiony nehýbou, protože je stejně nevidí.

**Klepnutí.** `Board3D.pick` počítá průsečík s rovinou desky, okolí mu nevadí.

**Výška.** Zátoka zvedne podlahu o `ENV_LIFT`. Kamera, střely, plameny i mlha se počítají od pivotu stolu, takže by měly sedět beze změny. Ověří se ve zkoušce 3.2.

## Risks / Trade-offs
- **Tmavá noc na telefonu.** Displeje se liší. Zmírnění: soupeř i hrana stolu musí být při polovičním jasu displeje vidět, jinak zvednout `Ambient`.
- **`StreamingEnabled`** může maják poslat pozdě. Klient proto nesmí spadnout, když `Majak` chybí, a doplní ho, až přijde.
- **Písek a dřevo** mají v Robloxu vlastní texturu a vypadají jinak než na obrázku. Když budou rušit, přepnout `Material` na `SmoothPlastic`.
- **`lobby`** bude chtít větší ostrov. Model je po skupinách, takže se vymění jen `Ostrov`, `Paluba` a `Hranice`.
