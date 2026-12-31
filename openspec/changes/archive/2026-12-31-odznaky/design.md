# Design

## Context

- Objevy pozná `Rewards` (src/shared), ukládá je `Progress` a `ProfileCore`. Klient je dostane v souhrnu postupu (album) a v `payload.rewards.finds` na konci partie.
- `AlbumView` má pro objev řádek s názvem a popisem (`FIND_ORDER`, `FindRow`). `EndBanner` má jeden textový řádek odměn, ten skládá `Texts.rewards`.
- Rozhodnutí z 31. 12. 2026: žádné odznaky Robloxu ani nahrané obrázky. Nic se nemá zakládat natrvalo.

## Goals / Non-Goals

**Goals:**
- Šest rozlišitelných odznaků, stejných na všech zařízeních, bez nahraných obrázků.
- Pořadí, barvy a výběr odznaků na konci partie se testují v Lune.

**Non-Goals:**
- BadgeService, zvuky a animace odznaku, nové objevy.

## Decisions

1. **Data odznaků v `src/shared/FindBadges.luau`:**
   - `ORDER = { "zrcadlo", "ctverec", "trojice", "prouzek", "soused", "dvojity_zasah" }`;
   - `BADGES[id] = { color = {r, g, b}, mark = "mirror" | "square" | "three" | "stripe" | "neighbour" | "double" }`;
   - `LOCKED = { color = šedá, mark = "unknown" }`.
   - `FindBadges.list(finds)` vrátí získané objevy v pořadí `ORDER`, bez opakování a neznámých id, nejvýš 6.
   - `AlbumView` převezme pořadí z `FindBadges.ORDER` místo vlastního `FIND_ORDER`.
2. **Kreslení v `src/client/BadgeView.luau`:** `BadgeView.draw(parent, badge, size)` vytvoří kulatý `Frame` (`UICorner` 0,5, `UIStroke` světlejší barvy) a značku z `Frame`ů. Žádné `ImageLabel`.
   - **mirror:** dva malé čtverce souměrně podle šikmé čáry (`Rotation` 45°);
   - **square:** čtverec uprostřed šikmé čáry;
   - **three:** tři tečky v řadě;
   - **stripe:** jeden svislý pruh;
   - **neighbour:** dva čtverce těsně vedle sebe;
   - **double:** dva kroužky zásahu;
   - **unknown:** text „?“.

   Značka se škáluje s velikostí, aby šel stejný odznak použít v albu i v nápisu.
3. **Album:** řádek objevu má vlevo odznak ve čtverci o výšce řádku (aspoň 28 bodů) a název a popis se posunou doprava. Nezískaný objev dostane `LOCKED`.
4. **Konec partie:**
   - `MatchMessages.banner` vrátí navíc seznam `FindBadges.list(payload.rewards.finds)`.
   - `EndBanner.show` dostane seznam a pod řádkem odměn ukáže řadu odznaků (výška 36 bodů, na telefonu 28) se stejným rámečkem jako text.
   - Bez nových objevů řada není a výška karty se nemění.
5. **Server se nemění.** Klient dostává jen svá `finds`, jako dosud.

## Risks / Trade-offs

- **Značky z obdélníků jsou jednoduché.** Rozlišení nese hlavně barva a hned vedle je název. Ve Studiu se ověří, že jsou značky v 28 bodech čitelné.
- **Vyšší karta na konci partie** může na telefonu zakrýt víc moře. `EndBanner.share` zahrne i řadu odznaků, takže kamera moře posune.
