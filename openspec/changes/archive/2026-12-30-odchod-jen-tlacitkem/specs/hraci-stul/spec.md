## MODIFIED Requirements

### Requirement: Usednutí a odchod
Hráč SHALL po usednutí vidět stůl shora a šikmo ze své strany, moře soupeře dál od sebe. Dokud sedí, MUST NOT ho skok zvednout, ať už z mezerníku, nebo z tlačítka skoku na telefonu. Od stolu SHALL odejít tlačítkem Odejít. Během rozmísťování a souboje se Odejít MUST nejdřív zeptat „Opravdu odejít? Partie skončí.“, jindy odejde hned. Po odchodu od stolu se MUST vrátit běžná kamera, pohyb i skok.

#### Scenario: Oba konce stolu
- **WHEN** si hráč sedne na `Seat1` nebo na `Seat2`
- **THEN** kamera do jedné sekundy najede na jeho stranu a čísla na okrajích mřížky vidí správně otočená

#### Scenario: Skok u stolu
- **WHEN** hráč sedí u stolu a stiskne mezerník nebo klepne na tlačítko skoku
- **THEN** zůstane sedět, partie pokračuje a na telefonu se tlačítko skoku neukazuje

#### Scenario: Odchod
- **WHEN** hráč před začátkem partie nebo po jejím konci klepne na Odejít
- **THEN** sedadlo se uvolní a hráč má zase běžnou kameru, pohyb i skok

#### Scenario: Odchod během partie
- **WHEN** hráč během rozmísťování nebo souboje klepne na Odejít
- **THEN** uvidí „Opravdu odejít? Partie skončí.“ s volbami Odejít a Zůstat, a od stolu vstane až po potvrzení

#### Scenario: Rozmyslel si to
- **WHEN** hráč v otázce „Opravdu odejít? Partie skončí.“ zvolí Zůstat
- **THEN** otázka zmizí, hráč sedí dál a partie pokračuje beze změny

#### Scenario: Obnovení postavy a odpojení
- **WHEN** se hráči u stolu obnoví postava nebo se odpojí a znovu připojí
- **THEN** sedadlo je volné a nová postava může normálně skákat
