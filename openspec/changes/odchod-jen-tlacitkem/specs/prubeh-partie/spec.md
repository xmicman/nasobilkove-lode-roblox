## MODIFIED Requirements

### Requirement: Zrušení partie
Když hráč potvrdí odchod od stolu, jeho postava se obnoví nebo se odpojí, server SHALL partii zrušit a stůl uvolnit. Zrušená partie MUST NOT pokračovat ani dát nikomu výhru.

#### Scenario: Odchod uprostřed souboje
- **WHEN** hráč během souboje klepne na Odejít a odchod potvrdí
- **THEN** partie skončí bez vítěze a po novém usednutí hráč znovu vidí Hrát s počítačem

#### Scenario: Obnovení postavy uprostřed rozmísťování
- **WHEN** se hráči během rozmísťování obnoví postava
- **THEN** partie skončí bez vítěze a stůl je volný
