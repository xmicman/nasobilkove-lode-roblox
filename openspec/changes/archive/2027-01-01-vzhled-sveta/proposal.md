## Why

Zátoka má bledé, šedavé barvy: šedohnědé paluby (8d8576), světlý písek (ecd9ae) a tlumenou korunu stromu. Vedle syté `UiTheme` a připravených tabulí z `tabule-v-zatoce` působí vybledle. Teplejší a sytější svět bude ladit s rozhraním. Moře na stole přitom musí zůstat nejvýraznější věcí na obrazovce.

## What Changes

- **Paleta:** jedna paleta `Config.WORLD_COLORS` pro dřevo palub a lávek, písek, kmen a korunu stromu a vodu kolem ostrůvků. Barvy jsou teplejší a sytější než dnes.
- **Kde se použije:** server ji použije, když staví zátoku. Lávky už barvu berou z paluby, takže se změní s ní. Ručně postavená zátoka se nemění.
- **Pojistka pro moře na stole:** sytost barev okolí má strop `WORLD_MAX_SATURATION` (0,65). Voda kolem ostrůvků musí být méně sytá a tmavší než modré moře na stole.
- **Beze změny:** barvy moře na stole (`SeaTheme`), rozložení, materiály a chování.
- **Výkon:** žádné nové díly, světla, částice ani textury, mění se jen barva stávajících dílů. Telefon to nezpomalí.
- **Mimo tento návrh:** tabule a žebříček, ty řeší `tabule-v-zatoce`.

**Rozpor se stávající specifikací:** požadavek „Klid kolem mřížky“ dnes říká „jen klidné, málo syté barvy“. Návrh ho mění na „klidné barvy se sytostí nanejvýš 0,65“. Barvy budou sytější než dnes, ale pořád méně syté než moře na stole.

## Capabilities

### New Capabilities

### Modified Capabilities
- `prostredi`: nový požadavek „Teplé barvy zátoky“. Upravený „Klid kolem mřížky“ dostane strop sytosti a scénář „Moře na stole nejvýraznější“.

## Impact

- **`src/shared/Config.luau`:** `WORLD_COLORS` a `WORLD_MAX_SATURATION`.
- **`src/shared/WorldPalette.luau`:** nový čistý modul, který přiřadí barvu podle skupiny modelu. Je testovatelný v Lune.
- **`src/server/EnvironmentService.luau`:** obarví postavenou zátoku před umístěním do `Workspace`.
- **Testy:** nový test palety (sytost, kontrast vůči `SeaTheme`, teplý odstín) a kontrola, že počet dílů se nemění.
- **Beze změny:** `SeaTheme`, `UiTheme`, `EnvironmentController` (den a noc) a assety.
