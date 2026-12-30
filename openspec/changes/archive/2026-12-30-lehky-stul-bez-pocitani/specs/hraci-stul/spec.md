# Spec Delta

## MODIFIED Requirements

### Requirement: Nápověda podle obtížnosti
Lehký stůl SHALL ukázat hodnotu na každém nezasaženém políčku moře soupeře. Při míření MUST rozsvítit všechna políčka se stejným číslem, obtáhnout obdélník od rohu k zamířenému políčku a vysvětlit číslo opakovaným součtem s výsledkem. Střední stůl MUST výsledek a hodnoty políček skrýt, ale ukázat opakovaný součet, mezisoučty a souseda. Těžký stůl MUST ukázat jen příklad.

#### Scenario: Lehký stůl
- **WHEN** hráč na lehkém stole zamíří na [4,6]
- **THEN** svítí [3,8], [4,6], [6,4] a [8,3], obtažený je obdélník 4 × 6 a nápověda ukáže „Proč je tu 24?“, „4 řady po 6“ a „6 + 6 + 6 + 6 = 24“

#### Scenario: Číslo, které je v tabulce jednou
- **WHEN** hráč na lehkém stole zamíří na [7,7]
- **THEN** svítí jen [7,7]

#### Scenario: Střední stůl
- **WHEN** hráč na středním stole zamíří na [6,5]
- **THEN** ukáže se 6 × 5 = ?, nápověda 6 řad po 5 a 5 + 5 + 5 + 5 + 5 + 5 a v pruhu mezisoučty 5, 10, 15, 20, 25

#### Scenario: Soused
- **WHEN** hráč na středním stole už zasáhl [4,6] a zamíří na [4,7]
- **THEN** nápověda ukáže „od souseda 24: 24 + 4“

#### Scenario: Těžký stůl
- **WHEN** hráč na těžkém stole zamíří na [6,5]
- **THEN** ukáže se jen 6 × 5 = ? a 5 × 6 = ? bez součtu, mezisoučtů a hodnot políček

## ADDED Requirements

### Requirement: Dosah čísla na lehkém stole
Lehký stůl SHALL během souboje rozlišit políčka moře soupeře podle toho, na kolika místech může jejich číslo ještě trefit loď: čím víc, tím světlejší voda a větší číslo. Už zakrytá políčka a okolí potopených lodí se MUST NOT započítat.

#### Scenario: Začátek souboje
- **WHEN** začne souboj a nikdo ještě nevystřelil
- **THEN** políčka s 24 jsou nejsvětlejší, s 36 o stupeň tmavší, s 48 ještě tmavší a [7,7] nemá zesvětlení

#### Scenario: Okolí potopené lodě
- **WHEN** je potopená loď na [9,7] a [10,7]
- **THEN** políčka [8,6], [8,7], [8,8], [9,6], [9,8], [10,6] a [10,8] nemají zesvětlení

### Requirement: Kam střílet po zásahu
Když hráč na lehkém stole zasáhl loď, která ještě není potopená, hra SHALL místo zesvětlení zvýraznit políčka, kde může loď pokračovat. Pro každou takovou loď zvlášť MUST zvýraznit sousedy zásahu, při dvou zásazích v řadě jen její konce. Po potopení poslední zasažené lodi MUST zesvětlení vrátit.

#### Scenario: Jeden zásah
- **WHEN** hráč číslem 24 zasáhl jen [6,4]
- **THEN** zvýrazněná jsou [5,4], [7,4], [6,3] a [6,5]

#### Scenario: Dva zásahy v řadě
- **WHEN** hráč zasáhl [6,4] a [6,5] a loď není potopená
- **THEN** zvýrazněná jsou jen [6,3] a [6,6]

#### Scenario: Dvě zasažené lodě
- **WHEN** hráč zasáhl [6,4] a [6,5] jedné lodi a [9,9] jiné lodi a žádná z nich není potopená
- **THEN** zvýrazněná jsou [6,3] a [6,6] a k tomu [8,9], [10,9], [9,8] a [9,10]

#### Scenario: Po potopení
- **WHEN** hráč loď potopí a žádná jiná zasažená loď nezbývá
- **THEN** zvýraznění zmizí a vrátí se zesvětlení podle dosahu
