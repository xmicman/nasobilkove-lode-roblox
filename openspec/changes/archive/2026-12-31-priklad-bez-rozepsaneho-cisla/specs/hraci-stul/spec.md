## ADDED Requirements

### Requirement: Příklad bez rozepsaného čísla
Příklad u zamířeného políčka SHALL ukazovat „?“, dokud výsledek není známý z dřívějšího výstřelu. Napsané číslo MUST NOT být součástí příkladu, ukazuje se jen na tlačítku výstřelu („Vystřelit 35“). Hra tak nikdy neukáže nepravdivý příklad (invariant U1). Známý výsledek se dál ukáže v příkladu.

#### Scenario: Rozepsané číslo
- **WHEN** hráč na středním stole zamíří na [6,5] a napíše 3
- **THEN** příklady jsou 6 × 5 = ? a 5 × 6 = ? a tlačítko ukazuje „Vystřelit 3“

#### Scenario: Celé špatné číslo
- **WHEN** hráč zamíří na [6,5] a napíše 35
- **THEN** příklady jsou dál 6 × 5 = ? a 5 × 6 = ? a tlačítko ukazuje „Vystřelit 35“

#### Scenario: Správné číslo
- **WHEN** hráč zamíří na [6,5] a napíše 30
- **THEN** příklady jsou dál 6 × 5 = ? a 5 × 6 = ?, po výstřelu je zápis 6 × 5 = 30 ve výpisu výstřelů

#### Scenario: Známý výsledek
- **WHEN** hráč už vystřelil 30 a znovu zamíří na [6,5]
- **THEN** příklady jsou 6 × 5 = 30 a 5 × 6 = 30

## MODIFIED Requirements

### Requirement: Tlačítko a okno Nastavení
Vpravo nahoře SHALL být čtvercové šedé tlačítko s ozubeným kolem bez nápisu, u stolu v rohu, mimo stůl ve stejné výšce vedle seznamu hráčů, aspoň 44 × 44 bodů. Otevře okno „Nastavení“ s volbami Jazyk, Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned. Okno zavře křížek i klepnutí mimo ně a MUST NOT propustit klepnutí ani klávesy do hry, zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

#### Scenario: Otevření u stolu
- **WHEN** hráč s namířeným [6,5] a rozepsaným číslem 3 klepne na tlačítko s ozubeným kolem
- **THEN** otevře se okno „Nastavení“ s Jazyk, Efekty a na telefonu Zobrazení, panel dál ukazuje 6 × 5 = ? a tlačítko „Vystřelit 3“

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
- **THEN** vlevo nahoře vidí Album a mince, vpravo nahoře šedé tlačítko s ozubeným kolem

#### Scenario: U stolu v rohu
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů usedne ke stolu
- **THEN** tlačítko s ozubeným kolem je v pravém horním rohu, 56 × 56 bodů, bez nápisu, a seznam hráčů je skrytý

#### Scenario: Počítač
- **WHEN** hráč otevře Nastavení na počítači s oknem 1280 × 720 bodů
- **THEN** okno má Jazyk a Efekty, bez Zobrazení

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů otevře Nastavení
- **THEN** celé okno je vidět i s křížkem a všechna tlačítka mají aspoň 44 × 44 bodů

#### Scenario: Telefon na šířku se všemi volbami
- **WHEN** hráč na telefonu 667 × 331 bodů při rozmísťování otevře Nastavení
- **THEN** celé okno je vidět i s křížkem, řádky Jazyk, Efekty, Zobrazení a odpočtem, a všechna tlačítka mají aspoň 44 × 44 bodů
