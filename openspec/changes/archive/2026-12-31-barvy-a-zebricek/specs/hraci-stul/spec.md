## MODIFIED Requirements

### Requirement: Podoba moře podle stolu
Lehký a střední stůl SHALL mít živé moře v barvě, kterou si hráč zvolil, bez koupené barvy modré. Těžký stůl SHALL mít radar. Oba hráči u stolu MUST vidět stejnou podobu, živé moře, nebo radar, barvu živého moře ale každý svou. Na radaru MUST být lodě obtažené svítivou linkou, aby na tmavém pozadí nezanikly.

#### Scenario: Těžký stůl
- **WHEN** se hráč posadí ke stolu s obtížností těžký
- **THEN** obě desky jsou tmavé se svítivou mřížkou a jeho lodě mají svítivý obrys

#### Scenario: Změna stolu
- **WHEN** hráč odejde od těžkého stolu a posadí se k lehkému
- **THEN** vidí živé moře

#### Scenario: Zvolená barva
- **WHEN** hráč se zvoleným Korálovým útesem sedne k lehkému stolu
- **THEN** obě jeho desky na 3D stole i na ploché mřížce mají vodu Korálového útesu
