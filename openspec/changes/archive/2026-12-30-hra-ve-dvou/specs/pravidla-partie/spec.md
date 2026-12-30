## ADDED Requirements

### Requirement: Propadnutí tahu
Systém SHALL umět nechat tah hráče propadnout: tah přejde na soupeře bez výstřelu a hráči se započítá propadnutí. Propadnout MUST jen tah hráče, který je ve fázi souboje na tahu. Propadnutí MUST NOT změnit lodě, výstřely ani vítěze.

#### Scenario: Propadnutí
- **WHEN** je ve fázi souboje na tahu hráč 1 a jeho tah propadne
- **THEN** na tahu je hráč 2, hráč 1 má 1 propadnutí a žádný nový výstřel

#### Scenario: Hráč není na tahu
- **WHEN** je na tahu hráč 2 a systém zkusí nechat propadnout tah hráče 1
- **THEN** odmítne to s kódem `not_your_turn` a nic se nezmění

#### Scenario: Mimo souboj
- **WHEN** partie je ve fázi rozmísťování nebo skončila
- **THEN** propadnutí se odmítne s kódem `wrong_phase`
