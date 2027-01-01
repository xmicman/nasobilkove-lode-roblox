## Context

Zesvětlení podle dosahu (`Dosah čísla na lehkém stole`) kreslí přes vodu bílý rámeček s průhledností 0,82 / 0,68 / 0,52 (`SeaTheme.glowTransparency`). Číslo je všude bílé (`theme.text`) s tmavým obrysem. Změřený kontrast bílého čísla proti výsledné barvě políčka:

| moře | bez zesvětlení | stupeň 1 | 2 | 3 |
| --- | --- | --- | --- | --- |
| Modré | 2,1 | 1,9 | 1,7 | 1,5 |
| Bonbony | 2,0 | 1,8 | 1,6 | 1,4 |
| Korál | 1,8 | 1,6 | 1,5 | 1,4 |
| Perleť (tmavé písmo) | 8,3 | 9,2 | 10,0 | 10,9 |

Bez zesvětlení drží čitelnost tmavý obrys (kontrast obrysu proti vodě 6 až 8). Na zesvětlení splývá bílá výplň čísla s bílým podkladem.

Velikost čísla: `SeaSurface` a `BoardFlat` dávají popisku 62 % výšky políčka (+8 % za stupeň) a `MaxTextSize` 30 (+5 za stupeň). Kamera: `CameraController.framed` hledá vzdálenost, ve které deska zabere `Config.CAMERA_FILL` = 0,9 volné části obrazovky.

## Goals / Non-Goals

**Goals:** čitelné číslo na každém stupni zesvětlení ve všech barvách moře, větší čísla, deska přes celou volnou plochu.

**Non-Goals:** měnit barvy vody, úhel kamery, velikost okrajových čísel, přidávat ovládání přiblížení.

## Decisions

- **Barva čísla vybraná výpočtem, ne ručně pro každý stupeň:**
  - Každé moře dostane `glowText` a `glowStroke` (tmavé písmo, světlý obrys; u Perleti naopak).
  - `SeaTheme.label(theme, level)` smíchá vodu se zesvětlením podle průhlednosti stupně a vrátí tu dvojici písmo a obrys (`text`/`textStroke` nebo `glowText`/`glowStroke`), která má proti políčku vyšší kontrast.
  - Pro stupeň 0 vrací vždy `text`/`textStroke`, takže políčka bez zesvětlení vypadají jako dnes.
  - Alternativa „tmavší zesvětlení“ by porušila požadavek, že víc míst znamená světlejší políčko. Alternativa „silnější obrys“ nepomůže, protože splývá výplň písmen.
- **Stejná funkce na obou pohledech:** `SeaSurface.look` i `BoardFlat.look` berou barvy z `SeaTheme.label`. Tím platí požadavek `Stejné moře na telefonu`.
- **Velikost:** `Config.CELL_TEXT` = { height = 0.74, grow = 0.06, surfaceMax = 38, surfaceGrow = 5, flatMax = 22, flatGrow = 3 } (3D stůl dřív 30 + 5, plochá mřížka 18 + 3). Na stupni 3 je to 0,92 výšky políčka, číslo 100 se díky `TextScaled` vejde na šířku 0,86.
- **Kamera:** `Config.CAMERA_FILL` 0,9 → 1,0. `framed` už počítá rohy desky včetně okrajových čísel (deska `PLATE_SIZE` je i s okrajem), takže nic neuřízne. Volnou část obrazovky (`BoardFlat.freeRect`) určují panely, ty se nemění.

- **Úzký zorný úhel u stolu (ze zkoušky na telefonu):** na šířku je deska vlevo vedle panelu. Kamera se kvůli tomu posouvá do strany a se zorným úhlem 70° kouká na desku asi 30° zboku, deska vypadá natočená. U stolu proto `Config.CAMERA_FOV` = 30. Perspektiva desku mimo střed obrazovky zkosí vždycky (zmizet by to mohlo jen s pravoúhlou projekcí, ta je v Robloxu zatím beta a publikovaná hra ji nemůže použít). Zkosení roste se zorným úhlem: při 30° je levá hrana o 16° šikmější než pravá, při 12° asi o 7°, tedy zhruba 3° proti souměrnému pohledu. Když je střed volné plochy víc než 5 % šířky mimo střed obrazovky, má kamera proto `CAMERA_FOV_SIDE` = 12 a stojí asi 32 studů od desky. Původní úhel se vrátí při vstání (`CameraController.stand` a `release`).
- **Pozadí panelu k okraji displeje (ze zkoušky na telefonu):** `BoardFlat` má `ScreenInsets = DeviceSafeInsets` a pozadí panelu přesahuje o `BACKDROP_BLEED`. ScreenGui ale obsah ořezával na bezpečnou oblast, takže vpravo a nahoře prosvítal svět. `ClipToDeviceSafeArea = false` přesah povolí.

- **Znovu zarámovat po otočení telefonu (ze zkoušky na telefonu):** při otočení přijde nejdřív nová velikost okna kamery a `render` zarámuje desku. Panel se ale přerovná až po změně velikosti ScreenGui, takže kamera vzala volnou plochu z minulé polohy (na výšku levou polovinu z polohy na šířku) a deska byla uříznutá. `BoardFlat` po každém přerovnání porovná volnou plochu s minulou a při změně zavolá `onFreeChanged`, Main pak zavolá `render` znovu.

## Server a klient

Vše běží na klientovi. Server se nemění a klient nedostává nic nového, dosah čísla už dnes počítá `BoardModel` z veřejného pohledu `GameLogic.view`.

## Invarianty

- Změna se týká jen vzhledu. Čísla, dosah ani pravidla střelby se nemění, takže invarianty matematiky a férovosti zůstávají.
- Učení: dosah dál ukazuje jen veřejnou informaci, nic o polohách lodí soupeře neprozradí.

## Risks / Trade-offs

- Tmavé číslo vedle bílých může působit jako jiný druh políčka. Zmírnění: tmavé je jen na zesvětlení, které už dnes vypadá jinak, a cíl (zlaté políčko) má tmavé číslo také.
- Deska na 100 % volné části může na některých poměrech stran dosednout k panelu. `freeRect` už nechává mezeru, ruční zkouška to ověří na telefonu i počítači.
