# Proposal

## Why
Hra je podle zadání pro dva hráče u jednoho stolu, zatím jde hrát jen proti počítači. Když si dnes ke stolu sedne druhý hráč, uvidí jen „U stolu sedí ještě někdo. Hra ve dvou přijde brzy.“

## What Changes
- **Začátek:** když si ke stolu, kde někdo sedí a nehraje, sedne druhý hráč, partie dvou hráčů začne sama. Oba rozmisťují lodě současně, souboj začne, až jsou hotoví oba nebo po 90 sekundách.
- **Souboj:** hráči se střídají podle losu. Výstřel soupeře letí stejně jako výstřel počítače. Ve zprávách a textech je „soupeř“ místo „počítač“, třeba „Začíná soupeř.“ nebo „Tentokrát vyhrál soupeř.“
- **Odchod soupeře:**
  - během rozmísťování se partie zruší, kdo zůstal, sedí dál a vidí Hrát s počítačem;
  - během souboje za odešlého dohraje počítač a zbylý hráč uvidí „Soupeř odešel. Dohraje za něj počítač.“;
  - po konci partie se zbylému hráči nabídne Hrát s počítačem.
- **Odveta:** po konci partie musí Hrát znovu klepnout oba. Kdo klepne první, vidí „Čekáme na soupeře.“
- **Přisednutí k rozehrané partii s počítačem:** druhý hráč počká a vidí „Tady se zrovna hraje. Počkej na konec partie.“ Partie s počítačem se nepřeruší. Po jejím konci mohou oba klepnout na Hrát spolu.
- **Limit na tah (jen dva hráči):**
  - po 60 sekundách bez výstřelu dostane hráč na tahu laskavé upozornění;
  - po dalších 60 sekundách tah propadne a přejde na soupeře;
  - po třetím propadnutí za něj dohraje počítač.
  
  Odpočet se neukazuje.

Do změny nepatří:
- víc stolů a čekání v lobby (změna `lobby`);
- ukládání mincí a výher (`ukladani-a-odmeny`);
- jména hráčů na obrazovce;
- sledování cizí partie.

Pravidla střelby, nápověda podle stolu ani efekty se nemění.

## Capabilities

### New Capabilities
- (žádné)

### Modified Capabilities
- `prubeh-partie`: začátek hry s počítačem jen pro toho, kdo sedí sám; zrušení partie podle fáze a soupeře; odveta po dohodě obou. Nové požadavky na partii dvou hráčů, přisednutí k rozehrané partii, odchod soupeře, limit na tah a soupeře ve zprávách.
- `pravidla-partie`: propadnutí tahu.

## Impact
- **Sdílené:**
  - `GameLogic.pass` (propadnutí tahu);
  - nový čistý modul `TableRules`: co se stane, když soupeř odejde, a stav limitu na tah;
  - `MatchView` (`foe` je `computer` nebo `player`, nové údaje o čekání, upozornění a nahrazení soupeře počítačem);
  - čísla v `Config.luau`.
  
  Vše s testy v Lune a ve `tests/scenare.json`.
- **Server:** `MatchService` přepsaný na partii se dvěma stranami, kde každou hraje člověk nebo počítač. `TableService` se nemění.
- **Klient:** `Main.client`, `MatchPanel` a `Texts`: texty podle soupeře, čekání na odvetu, upozornění na tah a tlačítko Hrát spolu.
- **Zkouška:** ve Studiu přes Test → 2 Players na lokálním serveru, jde stihnout za jedno odpoledne.
