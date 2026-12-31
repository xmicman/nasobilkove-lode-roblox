## ADDED Requirements

### Requirement: Vlastní moře na telefonu před startem
V kompaktním pohledu na telefonu SHALL plochá mřížka před startem ukazovat vlastní moře hráče, aby mohl hned pokládat lodě. Moře soupeře se MUST ukázat až po startu souboje, jako dosud.

#### Scenario: Usednutí na telefonu
- **WHEN** hráč na telefonu 667 × 331 bodů v kompaktním pohledu usedne ke stolu
- **THEN** plochá mřížka ukazuje jeho moře a klepnutí na [2,3] tam položí loď

#### Scenario: Start souboje
- **WHEN** hráč má před startem tři lodě a stiskne Hrát s počítačem
- **THEN** po začátku souboje mřížka ukazuje moře soupeře

### Requirement: Ovládání před startem
Před startem SHALL panel ukázat tlačítka pro lodě (Otočit, Náhodně, Začít znovu, Vzít loď zpátky) menší a na stejném místě jako při rozmísťování a pod nimi řádek Odejít a Hrát. Hrát MUST zůstat nejvýraznější. Panel se MUST vejít na telefon 667 × 331 i na tablet bez překryvu s mřížkou.

#### Scenario: Telefon na šířku
- **WHEN** hráč na telefonu 667 × 331 bodů usedne ke stolu
- **THEN** zpráva, čtyři tlačítka pro lodě a řádek Odejít a Hrát s počítačem jsou vidět celé, tlačítka mají aspoň 44 bodů na výšku a Hrát s počítačem je vyšší a širší než tlačítka pro lodě

#### Scenario: Tablet
- **WHEN** hráč na tabletu 1024 × 768 bodů usedne ke stolu
- **THEN** tlačítka pro lodě, Odejít a Hrát s počítačem jsou vidět celé a nepřekrývají moře

#### Scenario: Stejné místo po startu
- **WHEN** hráč s jednou lodí stiskne Hrát s počítačem
- **THEN** tlačítka Otočit, Náhodně, Začít znovu a Vzít loď zpátky zůstanou na stejném místě a místo Odejít a Hrát se ukáže Hotovo a odpočet

### Requirement: Mezera mezi Odejít a hlavní akcí
V řádku s Odejít a hlavní akcí (Hrát s počítačem, Hrát spolu, Hrát znovu) SHALL být mezi tlačítky mezera aspoň 12 bodů na telefonu, tabletu i počítači.

#### Scenario: Před startem
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů sedí u stolu před startem
- **THEN** mezi pravým okrajem Odejít a levým okrajem Hrát s počítačem je aspoň 12 bodů

#### Scenario: Po konci partie
- **WHEN** partie skončí na telefonu 667 × 331 bodů
- **THEN** mezi Odejít a Hrát znovu je aspoň 12 bodů
