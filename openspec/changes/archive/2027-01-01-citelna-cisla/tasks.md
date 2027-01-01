## 1. Barva čísla na zesvětlení

- [x] 1.1 `SeaTheme`: `glowText` a `glowStroke` pro všechna moře, `SeaTheme.label(theme, level)` vrátí čitelnější dvojici písmo a obrys.
- [x] 1.2 `SeaSurface.look` a `BoardFlat.look` berou barvu čísla z `SeaTheme.label`.
- [x] 1.3 Testy v `tests/seatheme.luau` a `tests/scenare.json`: kontrast čísla aspoň 4,5 na stupních 0 až 3 ve všech mořích (stupeň 0 jen pro moře, kde to platí už dnes, jinak kontrast obrysu), stupeň 0 beze změny barvy.

## 2. Velikost čísla a kamera

- [x] 2.1 `Config.CELL_TEXT` a jeho použití v `SeaSurface` a `BoardFlat` místo místních konstant.
- [x] 2.2 `Config.CAMERA_FILL` 1,0.
- [x] 2.3 Test: číslo zabírá aspoň 70 % výšky políčka, `CAMERA_FILL` nejvýš 1.

- [x] 2.4 Kamera u stolu se zorným úhlem `Config.CAMERA_FOV` 30, u desky mimo střed obrazovky `CAMERA_FOV_SIDE` 12, po vstání zpět původní.
- [x] 2.5 Pozadí panelu na telefonu přesahuje až k okraji displeje (`ClipToDeviceSafeArea = false`).

- [x] 2.6 Po otočení telefonu kamera zarámuje desku podle nové volné plochy (`BoardFlat.onFreeChanged`).

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Na počítači u lehkého stolu v moři Bonbony i Modré: čísla na zesvětlených políčkách jsou dobře čitelná na všech třech stupních, deska vyplní volnou plochu a okrajová čísla jsou celá.
- [x] 3.2 V emulátoru telefonu 667 × 375: plochá mřížka i 3D stůl, stejné barvy čísel, deska nenaráží do panelu, není zkosená a pozadí panelu sahá až k okraji displeje. Po vstání má kamera zase běžný zorný úhel. Po otočení telefonu na výšku a zpět je deska celá a uprostřed volné plochy.
