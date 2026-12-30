# Proposal

## Why
Na lehkém stole děti ještě nepočítají. Přesto dnes musí číslo opsat na klávesnici a nic jim neukáže, čím je hra jiná než obyčejné lodě: jedno číslo zasáhne víc míst najednou. Právě to je má u hry udržet. Hra jim má jen vysvětlit, proč na políčku to číslo je.

## What Changes
- Klepnutí na políčko rozsvítí všechna políčka se stejným číslem a tlačítko řekne „24 zasáhne 4 pole“.
- Dítě vystřelí jedním tlačítkem. Klávesnice se na lehkém stole neukazuje.
- Vedle je vysvětlení s výsledkem: „Proč je tu 24? 4 řady po 6: 6 + 6 + 6 + 6 = 24“.
- Čím víc políček číslo zasáhne, tím je voda pod ním světlejší. Po zásahu se místo toho zvýrazní sousední políčka, kde může loď pokračovat.
- Zprávy po výstřelu na všech stolech přestanou začínat nápisem „Super-bomba!“. Objevoval se skoro u každého čísla a nic nevysvětloval. Vrátí se ve změně `strely-a-dopady` jako krátký nápis při dopadu bomby.
- Na lehkém stole se číslice z fyzické klávesnice ignorují, střílí se jen tlačítkem nebo Enterem.
- Do změny nepatří: nápověda a ovládání středního a těžkého stolu, pravidla, mince a server.

## Capabilities

### New Capabilities
Žádné.

### Modified Capabilities
- `hraci-stul`: nápověda lehkého stolu ukazuje dosah čísla a kam střílet dál
- `prubeh-partie`: na lehkém stole se střílí bez klávesnice, zpráva o výstřelu je na všech stolech bez nápisu „Super-bomba!“

## Impact
- Navazuje na `more-misto-bublin` a na archivovanou `partie-s-pocitacem`.
- **Sdílené:** nový čistý modul `Targets`, otestovaný v Lune. `Config.TABLES` dostane `tapToFire`.
- **Klient:** `BoardModel`, `MatchPanel`, `Main.client`, `Texts`, `SeaSurface` a `BoardFlat`.
- **Server:** beze změny. Výstřel přijde stejnou událostí `fire`.
