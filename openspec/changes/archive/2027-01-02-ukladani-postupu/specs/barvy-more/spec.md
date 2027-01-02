## MODIFIED Requirements

### Requirement: Volba barvy
Hráč SHALL moct kdykoli zvolit kteroukoli koupenou barvu tlačítkem Použít. U zvolené barvy je místo tlačítka „Používáš“. Server MUST odmítnout volbu barvy, kterou hráč nemá. Zvolená barva MUST přežít odpojení i nový server. Volba se uloží průběžně jako nastavení (nejpozději do 60 sekund a vždy při odchodu ze hry). Volba barvy, která už je zvolená, MUST NOT nic uložit ani změnit.

#### Scenario: Opakovaná volba
- **WHEN** hráč má zvolené Bonbony a klient během 10 sekund pošle volbu Bonbonů 50krát
- **THEN** zvolené zůstanou Bonbony a do úložiště se kvůli tomu nezapíše nic

#### Scenario: Zpět k modré
- **WHEN** hráč s koupenými Bonbony zvolí Modré moře
- **THEN** u Modrého moře vidí „Používáš“ a u Bonbonů tlačítko Použít

#### Scenario: Nekoupená barva
- **WHEN** klient pošle volbu Perleti, kterou hráč nemá
- **THEN** server ji zahodí a zvolená barva se nezmění

#### Scenario: Po odpojení
- **WHEN** hráč zvolí Korálový útes, odpojí se a znovu připojí
- **THEN** má zvolený Korálový útes

