## ADDED Requirements

### Requirement: Teplé barvy zátoky
Dřevo palub a lávek, písek, kmen a koruna stromu a voda kolem ostrůvků SHALL mít teplejší a sytější barvy z jedné palety v `Config.WORLD_COLORS`, laděné k `UiTheme`. Paleta platí jen pro zátoku, kterou staví server. Barvy moře na stole (`SeaTheme`), rozložení, materiály a chování MUST zůstat beze změny. Změna MUST NOT přidat díly, světla, částice ani textury.

#### Scenario: Prázdná šablona
- **WHEN** se hra spustí v prázdném Baseplate
- **THEN** paluby, lávky, písek, strom a voda kolem ostrůvků mají barvy z `Config.WORLD_COLORS` a počet dílů zátoky je stejný jako před změnou

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je model `Zatoka`
- **THEN** server jeho barvy nezmění

#### Scenario: Moře na stole beze změny
- **WHEN** hráč usedne ke stolu s mořem Perleť
- **THEN** moře na stole má stejné barvy jako před změnou

## MODIFIED Requirements

### Requirement: Klid kolem mřížky
Sedící hráč SHALL mít kolem desky klidné barvy. Barvy okolí MUST mít sytost nanejvýš `WORLD_MAX_SATURATION` (0,65), aby moře na stole zůstalo nejvýraznější. V záběru za soupeřem MUST NOT nic blikat ani se hýbat. Prostředí MUST NOT zakrýt mřížku ani zachytit klepnutí na políčko.

#### Scenario: Pohled z obou stran
- **WHEN** hráč sedí na `Seat1` nebo na `Seat2` a míří na moře soupeře
- **THEN** na obou stranách vidí celou desku, strom ani jeho stín na ni nezasahují a klepnutí na [6,5] zamíří na [6,5]

#### Scenario: Moře na stole nejvýraznější
- **WHEN** hráč sedí u lehkého stolu s modrým mořem ve dne a pak v noci
- **THEN** moře na stole je sytější než voda kolem ostrůvků, písek, dřevo i koruna stromu a jasnější než voda kolem ostrůvků
