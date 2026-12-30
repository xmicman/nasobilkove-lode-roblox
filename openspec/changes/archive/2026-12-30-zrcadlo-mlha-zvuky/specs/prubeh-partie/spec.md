## MODIFIED Requirements

### Requirement: Výsledek až po dopadu
Během letu SHALL hra ukazovat moře ve stavu před výstřelem. Každé políčko MUST změnit vzhled až při svém dopadu a zpráva s výsledkem se MUST ukázat nejpozději 2,2 sekundy po výstřelu. Když během efektu přijde další stav ze serveru, efekt se MUST přeskočit a ukázat nejnovější stav. Na telefonu v kompaktním pohledu se během letu SHALL ukázat 3D stůl a po dopadu vrátit plochá mřížka. Když má hráč Efekty nastavené na „méně“, MUST se políčka i zpráva změnit hned po výstřelu.

#### Scenario: Políčka se mění postupně
- **WHEN** hráč vystřelí 24 a 1,1 sekundy po výstřelu se podívá na moře soupeře
- **THEN** [3,8] už ukazuje vodu, [4,6], [6,4] a [8,3] ještě vypadají jako před výstřelem a zpráva s výsledkem ještě není vidět

#### Scenario: Zpráva po dopadu
- **WHEN** hráč vystřelí 24
- **THEN** nejpozději za 2,2 sekundy uvidí „Vystřelil jsi 24 = 3 × 8 = 4 × 6.“ s výsledkem

#### Scenario: Přeskočení efektu
- **WHEN** střely hráče ještě letí a ze serveru už přijde stav s dalším výstřelem počítače
- **THEN** střely hráče zmizí, moře hned ukáže výsledek hráčova výstřelu a efekt pokračuje výstřelem počítače

#### Scenario: Telefon v kompaktním pohledu
- **WHEN** hráč na telefonu s plochou mřížkou vystřelí 24
- **THEN** během letu je vidět 3D stůl a nejpozději za 2,2 sekundy se vrátí plochá mřížka

#### Scenario: Méně efektů
- **WHEN** hráč má Efekty na „méně“ a vystřelí 24
- **THEN** všechna čtyři políčka ukážou výsledek hned a hned je vidět i zpráva „Vystřelil jsi 24 = 3 × 8 = 4 × 6.“ s výsledkem

### Requirement: Konec partie a odveta
Po konci partie hráč SHALL vidět, kdo vyhrál, zbylé lodě soupeře a počet výstřelů obou hráčů. Tlačítko Hrát znovu MUST začít nové rozmístění u stejného stolu, Odejít hráče zvedne od stolu.

#### Scenario: Výhra hráče
- **WHEN** hráč zasáhne sedmé políčko počítačových lodí
- **THEN** uvidí velký nápis „Vyhrál jsi!“, počet výstřelů obou a tlačítka Hrát znovu a Odejít

#### Scenario: Prohra
- **WHEN** počítač zasáhne sedmé políčko hráčových lodí
- **THEN** hráč uvidí velký nápis „Tentokrát vyhrál počítač.“, nezasažené lodě počítače a tlačítka Hrát znovu a Odejít

## ADDED Requirements

### Requirement: Výrazný konec partie
Po dopadu posledního výstřelu partie SHALL nahoře uprostřed obrazovky vyskočit velký nápis s výsledkem a počtem výstřelů obou hráčů. Nápis MUST zůstat, dokud hráč neklepne na Hrát znovu nebo Odejít, a MUST NOT zakrýt moře soupeře. Při výhře SHALL z horního okraje 3 sekundy padat konfety. Nápis prohry MUST být klidný, bez konfet a nehodnotí hráče.

#### Scenario: Nápis až po dopadu
- **WHEN** hráč vystřelí 24 a tím potopí poslední loď počítače
- **THEN** během letu střel žádný nápis není, po konci efektu vyskočí „Vyhrál jsi!“ s počtem výstřelů a 3 sekundy padají konfety

#### Scenario: Prohra bez konfet
- **WHEN** počítač potopí poslední loď hráče
- **THEN** vyskočí „Tentokrát vyhrál počítač.“ s počtem výstřelů, konfety nepadají a zbylé lodě počítače jsou vidět

#### Scenario: Hrát znovu
- **WHEN** hráč po výhře klepne na Hrát znovu
- **THEN** nápis zmizí a začne nové rozmístění u stejného stolu

#### Scenario: Méně efektů
- **WHEN** hráč má Efekty na „méně“ a vyhraje
- **THEN** nápis „Vyhrál jsi!“ se ukáže hned bez vyskočení a konfety nepadají
