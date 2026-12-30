# Proposal

## Why
Pravidla partie i počítačový soupeř jsou hotová a otestovaná, stůl s mířením funguje na počítači i telefonu. Chybí ale samotná hra: dítě si zatím jen sedne a míří. Partie proti počítači je nejmenší celek, který jde opravdu hrát, a nepotřebuje druhého hráče.

## What Changes
- Hráč, který sedí u stolu sám, uvidí tlačítko Hrát s počítačem.
- **Rozmístění:** hráč klepne na políčko a položí další loď, přepínačem mění směr, klepnutím na loď ji zvedne. Políčka, kam už loď nesmí, mají křížek, pod lodí jsou vidět čísla. Tlačítko Náhodně rozmístí všechno, Hotovo spustí souboj. Po 90 sekundách se chybějící lodě doplní samy.
- **Souboj:** začínajícího losuje server. Hráč zamíří, zadá číslo na klávesnici na obrazovce (na počítači i fyzickou klávesnicí) a vystřelí. Počítač po krátké pauze vystřelí zpátky. Zásah a voda se ukážou na obou mořích různým tvarem, potopená loď ztmavne.
- **Nápověda podle stolu:**
  - lehký ukáže hodnoty všech políček,
  - střední ukáže opakovaný součet a souseda,
  - těžký jen příklad.

  Obtížnost je vlastnost stolu, výchozí je lehký.
- **Kontrola a zprávy:** když číslo nesedí se zamířeným políčkem, hra nechá počítat znovu. Neplatný výstřel vysvětlí krátkou větou a tah zůstane hráči. Poslední výstřely obou hráčů jsou vidět v obou pořadích.
- **Konec:** výsledek, zbylé lodě soupeře, počet výstřelů a tlačítka Hrát znovu a Odejít. Odchod od stolu nebo odpojení partii zruší.
- Do změny nepatří: hra dvou hráčů, mlha, rakety, zrcadlo a zvuky, mince, karty, objevy, denní úkol a ukládání, lobby a víc stolů, limit na tah.

## Capabilities

### New Capabilities
- `prubeh-partie`: partie u stolu řízená serverem: začátek proti počítači, rozmístění, střídání tahů, výstřel a jeho kontrola, zobrazení výsledků, konec, odveta a zrušení partie

### Modified Capabilities
- `hraci-stul`: míření na políčko ukazuje nápovědu podle obtížnosti stolu (mezisoučty jen na lehkém a středním stole, opakovaný součet a soused na středním)

## Impact
- **Server:** nová služba partie u stolu, vzdálené události pro rozmístění, výstřel, start a odvetu. Vstupy se ověřují včetně typů a četnosti.
- **Klient:** rozmístění lodí, klávesnice a výstřel, zobrazení zásahů na 3D stole i na ploché mřížce, konec partie. Navazuje na `BoardModel`, `Board3D` a `BoardFlat`.
- **Pravidla:** `src/shared/GameLogic` se použije beze změny. Přibudou čisté moduly pro skládání lodí a nápovědu, otestované v Lune. Do `Config.luau` přibudou laditelná čísla, například pauza počítače.
- **Modely:** `lod2`, `lod3`, `zasah`, `voda`, `potopena` a `zakaz` z `ReplicatedStorage.Assets`.
