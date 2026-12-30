# Spec Delta

## ADDED Requirements

### Requirement: Moře jako vodní mřížka
Obě desky SHALL ukazovat vodní mřížku 10 × 10 s tenkými linkami a čísly na okrajích. Barva políčka MUST označovat jen jeho stav nebo nápovědu podle obtížnosti stolu, nikdy řádek nebo sloupec. Každý stav se MUST lišit i tvarem nebo obsahem, nejen barvou.

#### Scenario: Nová partie
- **WHEN** hráč na středním nebo těžkém stole začne partii a ještě nikdo nevystřelil
- **THEN** všechna políčka moře soupeře mají stejný vzhled hladiny, liší se jen případnou hodnotou

#### Scenario: Voda a zásah
- **WHEN** hráč vystřelí 24 a trefí jen [4,6]
- **THEN** [4,6] je vyplněné červeně s číslem 24 a [3,8], [6,4] a [8,3] jsou tmavá se dvěma kruhy a bez čísla

#### Scenario: Míření
- **WHEN** hráč na středním stole zamíří na [6,5]
- **THEN** cíl je žlutý s otazníkem, mezisoučty světlé s číslem a políčka mimo obdélník ztlumená

#### Scenario: Křížky při rozmísťování
- **WHEN** leží loď na [5,5] a [5,6] a hráč má ještě co položit
- **THEN** políčka [4,4] až [6,7] kromě lodě jsou ztlumená a mají křížek

### Requirement: Podoba moře podle stolu
Lehký a střední stůl SHALL mít živé moře, těžký stůl radar. Oba hráči u stolu MUST vidět stejnou podobu. Na radaru MUST být lodě obtažené svítivou linkou, aby na tmavém pozadí nezanikly.

#### Scenario: Těžký stůl
- **WHEN** se hráč posadí ke stolu s obtížností těžký
- **THEN** obě desky jsou tmavé se svítivou mřížkou a jeho lodě mají svítivý obrys

#### Scenario: Změna stolu
- **WHEN** hráč odejde od těžkého stolu a posadí se k lehkému
- **THEN** vidí živé moře

### Requirement: Vrak potopené lodě
Potopená loď SHALL zůstat na mřížce jako nakloněný vrak na tmavě červených políčkách, a to na mořích obou hráčů. Klient ji MUST vykreslit jen z údajů o potopení, které mu server poslal.

#### Scenario: Potopení soupeřovy lodě
- **WHEN** hráč zasáhne [9,7] a pak [10,7] a tím potopí loď délky 2
- **THEN** na [9,7] a [10,7] leží vrak a ostatní lodě soupeře dál vidět nejsou

### Requirement: Stejné moře na telefonu
Plochá mřížka SHALL používat stejné barvy a stejná označení stavů jako 3D stůl.

#### Scenario: Přepnutí pohledu
- **WHEN** hráč na telefonu vystřelí a obrazovka přejde z ploché mřížky na 3D stůl
- **THEN** voda, zásah a potopená loď vypadají na obou stejně

### Requirement: Ručně postavený stůl s bublinami
Stůl postavený ze staršího modelu SHALL fungovat dál. Klient koule na deskách jen místně skryje a po odchodu hráče je MUST vrátit.

#### Scenario: Starý stůl
- **WHEN** ve `Workspace` stojí `GameTable` s koulemi a hráč si k němu sedne
- **THEN** vidí vodní mřížku bez koulí a po odchodu jsou koule zase vidět
