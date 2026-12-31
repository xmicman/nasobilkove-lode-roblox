## ADDED Requirements

### Requirement: Moře na prázdném stole
Stůl, u kterého hráč nesedí, SHALL mít na obou deskách prázdné moře v podobě toho stolu: živé moře na lehkém a středním, radar na těžkém. Na prázdném moři MUST NOT být lodě, značky výstřelů ani čísla na políčkách, ani když u stolu hrají jiní hráči. Okraj s čísly 1 až 10 SHALL zůstat.

#### Scenario: Nikdo nesedí
- **WHEN** hráč přijde k lehkému stolu, u kterého nikdo nesedí
- **THEN** obě desky ukazují vodní mřížku 10 × 10 s čísly 1 až 10 na okrajích a žádná bílá plocha není vidět

#### Scenario: U stolu hrají jiní
- **WHEN** u stolu hrají dva jiní hráči a jeden už trefil [4,6]
- **THEN** hráč stojící vedle vidí na obou deskách jen prázdné moře bez zásahu a bez lodí

#### Scenario: Usednutí a odchod
- **WHEN** hráč usedne na `Seat1`, zahraje si a pak odejde
- **THEN** při sezení vidí svou partii a po odchodu zase prázdné moře

### Requirement: Efekty a zvuky na všech zařízeních
Výbuch, plameny, kouř a zvuky SHALL vypadat a znít stejně v aplikaci na počítači, na telefonu i ve webové verzi Robloxu. Hra MUST brát jejich textury a zvuky jen z obsahu nahraného na Roblox, ne ze souborů nainstalované aplikace.

#### Scenario: Zásah ve webové verzi
- **WHEN** hráč ve webové verzi vystřelí 24 a trefí loď na [4,6]
- **THEN** na [4,6] je vidět výbuch s jiskrami a pak tam hoří plameny jako v aplikaci

#### Scenario: Potopení ve webové verzi
- **WHEN** hráč ve webové verzi potopí loď na [9,7] a [10,7]
- **THEN** vrak kouří a ozve se zvuk výbuchu
