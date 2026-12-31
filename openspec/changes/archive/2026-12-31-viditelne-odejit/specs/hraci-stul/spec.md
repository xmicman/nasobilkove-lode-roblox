## MODIFIED Requirements

### Requirement: Tlačítko a okno Nastavení
Vpravo nahoře SHALL být čtvercové šedé tlačítko s ozubeným kolem bez nápisu, u stolu v rohu, mimo stůl ve stejné výšce vedle seznamu hráčů, aspoň 44 × 44 bodů. Otevře okno „Nastavení“ s volbami Jazyk, Efekty a na dotykovém zařízení Zobrazení. Změna MUST platit hned. Okno zavře křížek i klepnutí mimo ně a MUST NOT propustit klepnutí ani klávesy do hry, zamířené políčko i rozepsané číslo zůstanou. Okno se MUST vejít na telefon 667 × 331 bodů na šířku i na výšku.

#### Scenario: Otevření u stolu
- **WHEN** hráč s namířeným [6,5] a rozepsaným číslem 3 klepne na tlačítko s ozubeným kolem
- **THEN** otevře se okno „Nastavení“ s Jazyk, Efekty a na telefonu Zobrazení, panel dál ukazuje 6 × 5 = 3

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

## ADDED Requirements

### Requirement: Umístění Odejít a Nastavení
Odejít SHALL být červené s ikonou dveří se šipkou ven a nápisem. Během rozmísťování a souboje MUST být vlevo nahoře, na telefonu vlevo v řádku nad panelem nebo nad mřížkou. Mezi Odejít a Nastavením MUST být aspoň 88 bodů. Obě tlačítka mají aspoň 44 × 44 bodů, MUST NOT být v dolní třetině obrazovky u levého ani pravého kraje a MUST NOT překrývat lištu Robloxu, mřížku ani panel.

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

### Requirement: Odejít u hlavních akcí
Před startem partie a po jejím konci SHALL být Odejít v řádku s hlavní akcí („Hrát s počítačem“, „Hrát spolu“ nebo „Hrát znovu“) a odejít hned, bez otázky. Hlavní akce MUST být širší než Odejít. Tlačítko Odejít vlevo nahoře se v té době MUST NOT ukazovat. Odejít MUST NOT zakrýt nápis s výsledkem ani odznaky.

#### Scenario: Před startem
- **WHEN** hráč usedne sám ke stolu
- **THEN** vidí v jednom řádku „Hrát s počítačem“ na dvou třetinách šířky a Odejít na třetině, vlevo nahoře Odejít není

#### Scenario: Po konci partie
- **WHEN** partie skončí a ukáže se nápis s výsledkem a odznak
- **THEN** pod nimi je řádek „Hrát znovu“ a Odejít a nápis ani odznak nejsou zakryté

#### Scenario: Odchod po konci
- **WHEN** hráč po konci partie klepne na Odejít vedle „Hrát znovu“
- **THEN** zvedne se od stolu bez otázky

### Requirement: Seznam hráčů u stolu
Seznam hráčů Robloxu SHALL být u stolu skrytý a po odchodu od stolu MUST zase být vidět. Mimo stůl MUST Nastavení ležet vedle seznamu, ne přes něj.

#### Scenario: Usednutí a odchod
- **WHEN** hráč na počítači usedne ke stolu a pak odejde
- **THEN** u stolu seznam hráčů není vidět, po odchodu je zase vpravo nahoře

#### Scenario: Mimo stůl
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů stojí na ostrůvku se zapnutým seznamem hráčů
- **THEN** Nastavení je vlevo od seznamu a nepřekrývá ho
