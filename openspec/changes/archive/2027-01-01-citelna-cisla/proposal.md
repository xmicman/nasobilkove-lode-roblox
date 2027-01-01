## Why

Na lehkém stole se políčka s číslem, které trefí loď na víc místech, zesvětlí bílou. Bílé číslo na bílém zesvětlení se skoro ztratí: u barvy moře Bonbony má bílé písmo na nejsvětlejším stupni kontrast jen 1,4 (čitelné je od 4,5). Čísla navíc zabírají jen asi 40 % výšky políčka a deska nevyplňuje celou volnou část obrazovky, takže se dítě musí do čísel mžourat.

## What Changes

- **Čitelné číslo na zesvětleném políčku:** číslo na zesvětleném políčku má barvu, která je proti políčku dobře čitelná.
  - Na světlém zesvětlení je číslo tmavé se světlým obrysem, jako číslo na zlatém políčku cíle.
  - Platí pro všechny tři stupně zesvětlení a všechny barvy moře (Modré, Bonbony, Korál, Perleť) a stejně na 3D stole i na ploché mřížce na telefonu.
  - Zesvětlení dál odstupňuje dosah: čím víc míst, tím světlejší políčko a větší číslo.
- **Větší čísla:** číslo na políčku moře je asi o čtvrtinu větší (zabere až tři čtvrtiny výšky políčka místo 62 %).
- **Bližší kamera u stolu:** deska s mřížkou vyplní celou volnou část obrazovky (dnes 90 %). Čísla na okrajích mřížky zůstanou vidět celá.
- **Nepatří sem:** jiné barvy moře, velikost čísel na okraji mřížky, změna úhlu kamery, tlačítko pro přiblížení.

## Capabilities

### New Capabilities

### Modified Capabilities
- `hraci-stul`: nový požadavek na čitelnost čísel na moři (kontrast na zesvětlení, velikost, přiblížení desky).

## Impact

- `src/shared/SeaTheme.luau`: barvy písma na zesvětlení (`glowText`, `glowStroke`) a funkce, která pro stupeň zesvětlení vybere čitelnou barvu.
- `src/client/SeaSurface.luau` a `src/client/BoardFlat.luau`: barva a velikost čísla podle té funkce.
- `src/shared/Config.luau`: `CAMERA_FILL`, velikost čísla na políčku.
- `tests/seatheme.luau`, `tests/scenare.json`: kontrast čísla na všech stupních zesvětlení.
- Server se nemění.
