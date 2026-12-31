## MODIFIED Requirements

### Requirement: Tlačítko a okno Nastavení
U stolu hned vedle Odejít (na telefonu dole pod panelem) a mimo stůl vedle mincí SHALL být tlačítko s ozubeným kolem a popiskem „Nastavení“ s dotykovou plochou aspoň 44 × 44 bodů. Otevře okno s volbami Jazyk, Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned, bez potvrzování. Okno zavře křížek i klepnutí mimo ně. Okno MUST NOT propustit klepnutí ani klávesy do hry a zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

#### Scenario: Otevření u stolu
- **WHEN** hráč s namířeným [6,5] a rozepsaným číslem 3 klepne na Nastavení
- **THEN** otevře se okno s Jazyk, Efekty a na telefonu Zobrazení, panel dál ukazuje 6 × 5 = 3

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
- **THEN** okno má Jazyk a Efekty, bez Zobrazení

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů otevře Nastavení
- **THEN** celé okno je vidět i s křížkem a všechna tlačítka mají aspoň 44 × 44 bodů

#### Scenario: Telefon na šířku se všemi volbami
- **WHEN** hráč na telefonu 667 × 331 bodů při rozmísťování otevře Nastavení
- **THEN** celé okno je vidět i s křížkem, řádky Jazyk, Efekty, Zobrazení a odpočtem, a všechna tlačítka mají aspoň 44 × 44 bodů
