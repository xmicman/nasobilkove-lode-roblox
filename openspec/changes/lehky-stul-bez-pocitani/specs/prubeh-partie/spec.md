# Spec Delta

## MODIFIED Requirements

### Requirement: Střídání tahů
Server SHALL po rozmístění vylosovat, kdo začíná, a hráči oznámit, kdo je na tahu. Počítač MUST vystřelit nejdřív 1,5 sekundy po předání tahu, aby hráč stihl vidět výsledek.

#### Scenario: Začíná počítač
- **WHEN** los určí jako prvního počítač
- **THEN** hráč uvidí „Začíná počítač.“ a počítač vystřelí nejdřív za 1,5 sekundy

#### Scenario: Hráč na tahu
- **WHEN** je hráč na středním nebo těžkém stole na tahu
- **THEN** klávesnice a tlačítko Vystřelit jsou aktivní, jinak jsou neaktivní

#### Scenario: Hráč na tahu na lehkém stole
- **WHEN** je hráč na lehkém stole na tahu
- **THEN** klávesnice není vidět a tlačítko Vystřelit je aktivní, jakmile zamíří na číslo, které ještě nepoužil

### Requirement: Výstřel číslem
Na středním a těžkém stole SHALL hráč zadat číslo na klávesnici na obrazovce nebo na fyzické klávesnici a stisknout Vystřelit. Na lehkém stole střílí číslem zamířeného políčka. Kontrolu výstřelu MUST provést server. Hráč smí poslat nejvýš jeden výstřel za 0,5 sekundy, další se zahodí.

#### Scenario: Platný výstřel
- **WHEN** je hráč na tahu, zadá 24 a stiskne Vystřelit
- **THEN** server výstřel provede, hráč uvidí výsledek a tah přejde na počítač

#### Scenario: Zahlcení serveru
- **WHEN** klient pošle deset výstřelů během 0,2 sekundy
- **THEN** server zpracuje nejvýš první z nich

## ADDED Requirements

### Requirement: Výstřel klepnutím na lehkém stole
Na lehkém stole SHALL hra po zamíření ukázat, kolik políček číslo zasáhne, a tlačítko s tím číslem. Jeho stisknutí nebo klávesa Enter MUST vystřelit bez zadávání. Číslice z fyzické klávesnice MUST NOT nic zapsat.

#### Scenario: Výstřel na 24
- **WHEN** hráč na lehkém stole zamíří na [4,6]
- **THEN** uvidí „24 zasáhne 4 pole“ a tlačítko „Vystřelit 24“, které vystřelí 24

#### Scenario: Číslo s jedním výskytem
- **WHEN** hráč na lehkém stole zamíří na [7,7]
- **THEN** uvidí „49 zasáhne 1 pole“

#### Scenario: Fyzická klávesnice na lehkém stole
- **WHEN** hráč na lehkém stole zamíří na [4,6] a na klávesnici napíše 3 a 5
- **THEN** číslice se nikam nezapíšou a Enter vystřelí 24

#### Scenario: Už použité číslo
- **WHEN** hráč na lehkém stole zamíří na políčko s číslem, které už vystřelil
- **THEN** tlačítko je neaktivní a hra napíše „24 už jsi zkusil, vyber jiné číslo.“

### Requirement: Zpráva o výstřelu bez nápisu Super-bomba
Zpráva o výsledku výstřelu MUST NOT na žádném stole obsahovat nápis „Super-bomba!“. Kolik políček číslo zasáhlo, ukazuje výpis výstřelů a na lehkém stole dosah čísla.

#### Scenario: Počítač vystřelí 40
- **WHEN** počítač na kterémkoli stole vystřelí 40 a trefí jen vodu
- **THEN** zpráva zní „Počítač vystřelil 40 = 4 × 10 = 5 × 8. Jen voda. Jsi na tahu!“ bez „Super-bomba!“
