## ADDED Requirements

### Requirement: Tlačítko a okno Nastavení
U stolu hned vedle Odejít (na telefonu dole pod panelem) a mimo stůl vedle mincí SHALL být tlačítko s ozubeným kolem a popiskem „Nastavení“ s dotykovou plochou aspoň 44 × 44 bodů. Otevře okno s volbou Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned, bez potvrzování. Okno zavře křížek i klepnutí mimo ně. Okno MUST NOT propustit klepnutí ani klávesy do hry a zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

#### Scenario: Otevření u stolu
- **WHEN** hráč s namířeným [6,5] a rozepsaným číslem 3 klepne na Nastavení
- **THEN** otevře se okno s Efekty a na telefonu Zobrazení, panel dál ukazuje 6 × 5 = 3

#### Scenario: Klepnutí mimo okno
- **WHEN** hráč s otevřeným oknem klepne mimo okno na políčko [2,2] moře soupeře
- **THEN** okno se zavře, zamířené zůstane [6,5] a číslo 3

#### Scenario: Změna bez potvrzení
- **WHEN** hráč v okně zvolí Efekty „méně“ a zavře okno křížkem
- **THEN** méně efektů platí hned po klepnutí a volba ukazuje „méně“

#### Scenario: Klávesa s otevřeným oknem
- **WHEN** hráč na počítači s otevřeným oknem stiskne 7
- **THEN** rozepsané číslo se nezmění

#### Scenario: Mimo stůl
- **WHEN** hráč stojí na ostrůvku a nesedí u stolu
- **THEN** vlevo nahoře vidí Album, mince a Nastavení

#### Scenario: Počítač
- **WHEN** hráč otevře Nastavení na počítači s oknem 1280 × 720 bodů
- **THEN** okno má jen Efekty, bez Zobrazení

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů otevře Nastavení
- **THEN** celé okno je vidět i s křížkem a všechna tlačítka mají aspoň 44 × 44 bodů

### Requirement: Limity s otevřeným nastavením
S otevřeným oknem Nastavení SHALL běžet odpočet rozmísťování i limit na tah dál. Okno MUST samo ukazovat zbývající čas rozmísťování a upozornění na tah, když je hráč na tahu a upozornění dostal. Odpočet tahu při souboji se MUST NOT ukazovat ani v okně.

#### Scenario: Rozmísťování
- **WHEN** hráč při rozmísťování se 40 sekundami do konce otevře Nastavení
- **THEN** okno ukazuje „Zbývá 40 s“ a čas dál ubíhá

#### Scenario: Upozornění na tah
- **WHEN** hráč v partii dvou hráčů má otevřené Nastavení a je na tahu 60 sekund
- **THEN** okno ukazuje „Jsi na tahu. Vyber políčko a vystřel.“ a po dalších 60 sekundách tah propadne

### Requirement: Volba Efekty
Volba Efekty (vše/méně) SHALL být jen v okně Nastavení a MUST ukazovat, co platí teď. Efekty „méně“ MUST vynechat let střel, otřes kamery, záblesky a mlhu a nechat jen změnu políček, zvuky dál hrají. Volba se MUST uložit a platit i po odchodu od stolu a příště. Hra MUST NOT mít vlastní přepínač zvuku, hlasitost řídí nabídka Robloxu.

#### Scenario: Méně efektů
- **WHEN** hráč v Nastavení přepne Efekty na „méně“ a vystřelí 24 do moře s lodí na [4,6]
- **THEN** nevyletí žádné střely, kamera se neotřese, [4,6] hned ukazuje zásah a ostatní tři políčka vodu a ozve se výbuch a šplouchnutí

#### Scenario: Volba zůstane
- **WHEN** hráč nastaví Efekty na „méně“, odejde ze hry a připojí se znovu na jiný server
- **THEN** Efekty jsou dál „méně“

#### Scenario: Telefon na šířku
- **WHEN** hráč sedí u stolu na telefonu 667 × 375 bodů
- **THEN** na hrací ploše nejsou přepínače Zvuk, Efekty ani 3D stůl/Mřížka, jen Odejít a Nastavení

## MODIFIED Requirements

### Requirement: Obtížnost stolu
Každý stůl SHALL mít obtížnost lehký, střední nebo těžký, která platí pro oba hráče u stolu. Bez nastavení MUST být stůl lehký. Obtížnost hráč pozná podle ostrůvku, na kterém stůl stojí, a podle nápovědy. Nápis s obtížností se u stolu MUST NOT ukazovat, aby na telefonu zbylo víc místa na moře.

#### Scenario: Výchozí stůl
- **WHEN** se hráč posadí ke stolu bez nastavené obtížnosti
- **THEN** vidí nápovědu lehkého stolu a vedle Odejít jen tlačítko Nastavení, bez nápisu Lehký stůl

#### Scenario: Mřížka na telefonu na výšku
- **WHEN** hráč na telefonu 375 × 667 bodů rozmisťuje lodě
- **THEN** plochá mřížka je široká skoro jako obrazovka a mezi ní a zprávou není prázdné místo


### Requirement: Přepínač pohledu na telefonu
Na dotykovém zařízení SHALL volba Zobrazení v okně Nastavení přepínat mezi Mřížka (kompaktní pohled) a 3D stůl (standardní pohled). Ve standardním pohledu se plochá mřížka neukazuje a hráč míří i rozmisťuje lodě klepnutím na 3D stůl, panel MUST zůstat rozvržený pro telefon. Zvolený pohled se MUST uložit a platit i po odchodu od stolu a příště. Na počítači se volba MUST NOT ukazovat.

#### Scenario: Přepnutí na 3D stůl
- **WHEN** hráč na telefonu s namířeným políčkem [6,5] otevře Nastavení a zvolí 3D stůl
- **THEN** plochá mřížka zmizí, na 3D stole zůstane zamířené [6,5], panel ukazuje 6 × 5 = ? a 5 × 6 = ? a volba ukazuje 3D stůl

#### Scenario: Míření na 3D stole
- **WHEN** hráč ve standardním pohledu klepne na 3D stole na políčko ve 4. řádku a 7. sloupci moře soupeře
- **THEN** zamíří na [4,7] a ukáže se 4 × 7 = ?

#### Scenario: Rozmísťování na 3D stole
- **WHEN** hráč ve standardním pohledu při rozmísťování klepne na 3D stole na políčko [2,3] svého moře
- **THEN** položí tam loď stejně jako na ploché mřížce

#### Scenario: Pohled zůstane
- **WHEN** hráč zvolí 3D stůl, odejde ze hry a druhý den se vrátí a sedne si
- **THEN** hra je hned ve standardním pohledu bez ploché mřížky

#### Scenario: Počítač
- **WHEN** hráč sedí u stolu na počítači s oknem 1280 × 720 bodů
- **THEN** na hrací ploše ani v Nastavení není volba pohledu

## REMOVED Requirements

### Requirement: Přepínače Zvuk a Efekty
**Reason**: Přepínače zabíraly místo na hrací ploše. Efekty jsou v okně Nastavení (Volba Efekty) a zvuk si hráč řídí v nabídce Robloxu.
**Migration**: Volba Efekty v okně Nastavení, ukládá se k postupu hráče.
