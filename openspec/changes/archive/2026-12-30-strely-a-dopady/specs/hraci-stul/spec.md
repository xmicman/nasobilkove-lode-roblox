# Spec Delta

## ADDED Requirements

### Requirement: Let střel
Po každém výstřelu hráče i soupeře SHALL z kraje stolu u střílejícího vyletět jedna střela na každé políčko čísla a obloukem doletět za 1 sekundu, za sebou se stopou kouře. Číslo s jedním nebo dvěma políčky MUST střílet raketou, číslo se třemi a více políčky super-bombou. Kamera MUST během letu i dopadu ukazovat moře, kam se střílí, a zůstat na něm ještě 1 sekundu po konci efektu. Po konci partie MUST kamera zůstat na moři, kam padl poslední výstřel.

#### Scenario: Raketa
- **WHEN** hráč vystřelí 49
- **THEN** z jeho kraje stolu vyletí jedna raketa a za 1 sekundu dopadne na [7,7] v moři soupeře

#### Scenario: Super-bomba
- **WHEN** hráč vystřelí 24
- **THEN** vyletí čtyři super-bomby, na [3,8], [4,6], [6,4] a [8,3]

#### Scenario: Výstřel soupeře
- **WHEN** počítač vystřelí 12 a tah přejde na hráče
- **THEN** střely letí z kraje stolu u počítače na vlastní moře hráče a kamera ukazuje vlastní moře ještě 1 sekundu po konci efektu, teprve pak se přesune na moře soupeře

#### Scenario: Prohra
- **WHEN** počítač vystřelí 72 a potopí hráči poslední loď
- **THEN** kamera po konci efektu zůstane na vlastním moři hráče s potopenou lodí a nepřesune se na moře soupeře

### Requirement: Pořadí dopadů
Políčka a × b, kde a je nejvýš b, SHALL dopadnout 1 sekundu po výstřelu, zrcadlová políčka b × a o 0,4 sekundy později. U čísla se dvěma dvojicemi MUST druhá dvojice dopadnout o 0,2 sekundy později než první. Políčko na úhlopříčce, třeba [6,6], MUST mít jen jeden dopad.

#### Scenario: Číslo se dvěma dvojicemi
- **WHEN** hráč vystřelí 24
- **THEN** [3,8] dopadne v čase 1,0 s, [4,6] v 1,2 s, [8,3] v 1,4 s a [6,4] v 1,6 s

#### Scenario: Druhá mocnina
- **WHEN** hráč vystřelí 36
- **THEN** [4,9] dopadne v 1,0 s, [6,6] v 1,2 s a [9,4] v 1,4 s

### Requirement: Podoba dopadu
Dopad do vody SHALL ukázat sloupec vody a dva rozbíhající se kruhy, pak políčko ztmavne. Zásah SHALL ukázat výbuch z úlomků a jisker a otřást kamerou na 0,2 sekundy. Na zasaženém políčku MUST hořet malé plameny, dokud se loď nepotopí. Potopená loď se MUST naklonit, kouřit a klesnout do polohy vraku. Při dopadu super-bomby SHALL se nad stolem na chvíli ukázat nápis „Super-bomba!“.

#### Scenario: Zásah a plameny
- **WHEN** hráč vystřelí 24 a soupeř má loď na [4,6] a [4,7]
- **THEN** na [4,6] je v 1,2 s výbuch a otřes kamery, pak tam hoří plameny, a [3,8], [6,4] a [8,3] ukážou vodu

#### Scenario: Potopení
- **WHEN** hráč potom vystřelí 28 a trefí [4,7]
- **THEN** plameny na [4,6] zhasnou a loď se nakloní, kouří a klesne do polohy vraku

#### Scenario: Nápis Super-bomba
- **WHEN** počítač vystřelí 12
- **THEN** při dopadu se nad stolem ukáže „Super-bomba!“ a ve zprávě s výsledkem není

#### Scenario: Plameny po návratu ke stolu
- **WHEN** hráč s nepotopenou zasaženou lodí soupeře na [4,6] odejde a znovu si sedne
- **THEN** na [4,6] hoří plameny bez nového letu a výbuchu
