## MODIFIED Requirements

### Requirement: Tlačítko a okno Nastavení
Vpravo nahoře u pravého okraje SHALL být čtvercové šedé tlačítko s ozubeným kolem bez nápisu, u stolu i mimo stůl na stejném místě, aspoň 44 × 44 bodů. Otevře okno „Nastavení“ s volbami Jazyk, Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned. Okno zavře křížek i klepnutí mimo ně a MUST NOT propustit klepnutí ani klávesy do hry, zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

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
- **THEN** tlačítko s ozubeným kolem zůstane na stejném místě v pravém horním rohu, 44 × 44 bodů, bez nápisu, a seznam hráčů je skrytý

#### Scenario: Mimo stůl bez seznamu hráčů
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na ostrůvku a seznam hráčů je zavřený
- **THEN** tlačítko s ozubeným kolem je u pravého okraje, ne uprostřed horního okraje

#### Scenario: Mimo stůl se seznamem hráčů
- **WHEN** hráč na počítači stojí na ostrůvku a seznam hráčů je otevřený
- **THEN** seznam hráčů tlačítko nepřekrývá a tlačítko nepřekrývá seznam

#### Scenario: Počítač
- **WHEN** hráč otevře Nastavení na počítači s oknem 1280 × 720 bodů
- **THEN** okno má Jazyk a Efekty, bez Zobrazení

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů otevře Nastavení
- **THEN** celé okno je vidět i s křížkem a všechna tlačítka mají aspoň 44 × 44 bodů

#### Scenario: Telefon na šířku se všemi volbami
- **WHEN** hráč na telefonu 667 × 331 bodů při rozmísťování otevře Nastavení
- **THEN** celé okno je vidět i s křížkem, řádky Jazyk, Efekty, Zobrazení a odpočtem, a všechna tlačítka mají aspoň 44 × 44 bodů

### Requirement: Umístění Odejít a Nastavení
Odejít SHALL být červené s ikonou dveří se šipkou ven a nápisem. Během rozmísťování a souboje MUST být vlevo nahoře, na telefonu vlevo v řádku nad panelem nebo nad mřížkou. Mezi Odejít a Nastavením MUST být aspoň 88 bodů. Obě mají aspoň 44 × 44 bodů, MUST NOT být v dolní třetině obrazovky u levého ani pravého kraje a MUST NOT překrývat tlačítka Robloxu, seznam hráčů, mřížku ani panel. Na počítači a tabletu je Nastavení vpravo v řádku lišty Robloxu.

#### Scenario: Počítač při souboji
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů střílí
- **THEN** Odejít je vlevo nahoře s ikonou a nápisem, Nastavení vpravo nahoře a mezi nimi je přes 1000 bodů

#### Scenario: Tablet
- **WHEN** hráč na tabletu 1024 × 768 nebo 768 × 1024 bodů rozmísťuje lodě
- **THEN** Odejít je vlevo nahoře, Nastavení vpravo nahoře a žádné není v dolní třetině obrazovky

#### Scenario: Telefon na šířku
- **WHEN** hráč na telefonu 667 × 331 bodů rozmísťuje lodě
- **THEN** Odejít je vlevo a Nastavení vpravo v řádku nad panelem, mezi nimi je aspoň 88 bodů a mřížka má stejnou velikost jako před změnou

#### Scenario: Telefon na výšku
- **WHEN** hráč na telefonu 331 × 667 bodů střílí
- **THEN** řádek s Odejít a Nastavením je nad mřížkou, dole pod panelem žádné z nich není

#### Scenario: Otázka na odchod
- **WHEN** hráč při souboji klepne na Odejít vlevo nahoře
- **THEN** zeptá se „Opravdu odejít? Partie skončí.“ jako dosud
