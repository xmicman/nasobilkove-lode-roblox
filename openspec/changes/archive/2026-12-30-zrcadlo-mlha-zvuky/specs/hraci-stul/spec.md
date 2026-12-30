## ADDED Requirements

### Requirement: Záblesk na úhlopříčce
Políčko na úhlopříčce SHALL se při svém dopadu krátce zablesknout. Přes mřížku MUST NOT běžet žádná čára zrcadla, výstřel ukazují jen střely a jejich dopady.

#### Scenario: Druhá mocnina
- **WHEN** hráč vystřelí 36
- **THEN** políčko [6,6] se při dopadu v 1,2 s zableskne a [4,9] a [9,4] ukážou jen svůj dopad

#### Scenario: Číslo mimo úhlopříčku
- **WHEN** hráč vystřelí 24
- **THEN** žádné políčko se nezableskne a přes mřížku neběží žádná čára

### Requirement: Mlha nad mořem soupeře
Při rozmísťování SHALL moře soupeře zakrývat mlha. Na začátku souboje se MUST rozestoupit do stran a za 1,2 sekundy zmizet. Když si hráč sedne ke stolu s partií, která už je v souboji, mlha MUST NOT být vidět.

#### Scenario: Rozmísťování
- **WHEN** hráč klepne na Začít a rozmísťuje lodě
- **THEN** nad mořem soupeře je mlha a jeho moře není vidět

#### Scenario: Začátek souboje
- **WHEN** hráč klepne na Hotovo a začne souboj
- **THEN** mlha se rozestoupí do stran a 1,2 sekundy po začátku souboje už není vidět

#### Scenario: Návrat během souboje
- **WHEN** hráč během souboje odejde a znovu si sedne
- **THEN** moře soupeře je vidět bez mlhy

### Requirement: Zvuky výstřelu
Výstřel SHALL mít zvuk odpalu, každý dopad do vody šplouchnutí a každý zásah výbuch, vždy v okamžiku dopadu svého políčka. Super-bomba MUST mít hlubší šplouchnutí a silnější výbuch než raketa a při nápisu „Super-bomba!“ krátkou fanfáru. Potopení lodi MUST zaznít s posledním dopadem výstřelu.

#### Scenario: Zvuky čísla 24
- **WHEN** hráč vystřelí 24 a soupeř má loď jen na [4,6]
- **THEN** v 0 s zazní odpal super-bomby, v 1,0 s velké šplouchnutí a fanfára, v 1,2 s silný výbuch a v 1,4 a 1,6 s velké šplouchnutí

#### Scenario: Potopení
- **WHEN** hráč vystřelí 28 a potopí loď na [4,6] a [4,7]
- **THEN** výbuch na [4,7] zazní v 1,0 s a zvuk potopení v čase posledního dopadu 28, tedy 1,4 s

### Requirement: Zvuky mimo výstřel
Hra SHALL přehrát jemné ťuknutí při klepnutí na políčko při míření i rozmísťování, neutrální tón u neplatného výstřelu, houkačku na začátku souboje a znělku při výhře i prohře. Tón neplatného výstřelu MUST NOT znít jako chyba a znělka prohry MUST být klidná, ne smutná.

#### Scenario: Neplatný výstřel
- **WHEN** hráč na lehkém stole zamíří na 24, které už vystřelil, a klepne na Vystřelit
- **THEN** zazní neutrální tón a ukáže se „24 už jsi zkusil, vyber jiné číslo.“

#### Scenario: Konec partie
- **WHEN** hráč potopí poslední loď počítače
- **THEN** po zvuku potopení zazní veselá znělka, při prohře místo ní klidná znělka

### Requirement: Přehrávání zvuků
Stejný zvuk SHALL hrát najednou nejvýš dvakrát. Zvuky MUST slyšet jen hráč u stolu. Zvuk bez nastaveného souboru se MUST přeskočit bez chyby.

#### Scenario: Nejvýš dva stejné
- **WHEN** při čísle se čtyřmi dopady do vody hrají ještě dvě šplouchnutí a přijde čas třetího
- **THEN** třetí šplouchnutí se přeskočí

#### Scenario: Chybějící zvuk
- **WHEN** zvuk houkačky ještě nemá nastavený soubor a začne souboj
- **THEN** houkačka se nepřehraje, nic nespadne a ostatní zvuky hrají

### Requirement: Přepínače Zvuk a Efekty
Na počítači vedle tlačítka Odejít a na telefonu nahoře v panelu vedle přepínače pohledu SHALL být přepínače „Zvuk“ a „Efekty“. Popisek MUST říkat, co platí teď. Vypnutý zvuk MUST ztišit všechny zvuky hry. Efekty nastavené na „méně“ MUST vynechat let střel, otřes kamery, záblesky a mlhu a nechat jen změnu políček. Zvuky přitom dál hrají. Volba obou přepínačů MUST platit, dokud hráč hru nezavře, i po odchodu od stolu.

#### Scenario: Vypnutý zvuk
- **WHEN** hráč klepne na „Zvuk“ a vystřelí 24
- **THEN** neuslyší žádný zvuk a přepínač ukazuje „Zvuk: ne“

#### Scenario: Méně efektů
- **WHEN** hráč přepne Efekty na „méně“ a vystřelí 24 do moře s lodí na [4,6]
- **THEN** nevyletí žádné střely, kamera se neotřese, [4,6] hned ukazuje zásah a ostatní tři políčka vodu a ozve se výbuch a šplouchnutí

#### Scenario: Volba zůstane
- **WHEN** hráč vypne zvuk, klepne na Odejít a znovu si sedne
- **THEN** zvuk je dál vypnutý

#### Scenario: Telefon na šířku
- **WHEN** hráč sedí u stolu na telefonu 667 × 375 bodů
- **THEN** oba přepínače jsou vidět nahoře v panelu vedle přepínače pohledu a nic nepřekrývají
