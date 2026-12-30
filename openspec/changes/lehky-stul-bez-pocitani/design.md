# Design

## Context
`Config.TABLES[1]` má `showNumbers` i `showSum`. `BoardModel.cell` vrací na lehkém stole hodnoty všech políček a v obdélníku mezisoučty (`run`). `Main.client` čeká číslo z klávesnice a porovná ho se zamířeným políčkem. Které políčko se po zásahu vyplatí, už umí `GameLogic.botOptions` pro počítač, vrací ale čísla, ne políčka.

## Goals / Non-Goals

**Goals:**
- Tah na dvě klepnutí: políčko a Vystřelit.
- Dítě vidí dosah čísla dřív, než vystřelí.

**Non-Goals:**
- Změna středního a těžkého stolu, pravidel, serveru a odměn.

## Decisions

**Vše běží na klientovi**, z vlastních výstřelů hráče, které mu server už posílá. Nápověda nic netají ani neprozrazuje: poloha lodí v ní nefiguruje. Server nepozná, jestli číslo přišlo z klávesnice, a ověří ho stejně jako dnes.

**`src/shared/Targets.luau`**, čistý modul:
- `reach(shots): { [string]: number }` vrátí pro každé nezakryté políčko mimo okolí potopených lodí počet takových políček se stejným číslem (1 až 4).
- `follow(shots): { string }` vrátí políčka, kde může pokračovat zasažená a nepotopená loď. Prázdný seznam znamená, že se má ukázat dosah.
- `twins(n): { string }` je `MathUtils.cellsFor(n)`.

`follow` počítá každou zasaženou a nepotopenou loď zvlášť: sousedy jejího zásahu, a má-li dva zásahy v řadě, jen konce. Dvě zasažené lodě tak ukážou konce první i sousedy druhé.

`GameLogic.botOptions` se nemění. Ten radí pro celé moře najednou: jakmile má některá loď dva zásahy v řadě, vrátí jen konce a sousedy ostatních lodí vynechá. Test proto porovná množiny čísel takto:
- když existuje zásah do nepotopené lodě, čísla políček z `follow` vždy obsahují všechna čísla z `botOptions`,
- když je zasažená jen jedna nepotopená loď, obě množiny se shodují přesně.

Hráč tak dostane aspoň tu radu, podle které hraje počítač, a u jedné lodi přesně tu samou.

**`Config.TABLES`** dostane `tapToFire`, `true` jen u lehkého. Klient se řídí tímhle příznakem, ne číslem stolu.

**`BoardModel`:** při `tapToFire` se místo druhu `run` vrací nový druh `twin` pro políčka se stejným číslem. Zásah a voda mají přednost. Políčko dostane `glow` (0 až 3, tedy `reach - 1`) a `follow`. Ztlumení mimo obdélník se na lehkém stole nepoužije, protože dvojčata leží i mimo něj. Obdélník se jen obtáhne.

**Vzhled:** `SeaTheme` dostane `glow` (barvu a tři průhlednosti) a `follow` (barvu obrysu). `goal` a `twin` vypadají stejně, žlutě s číslem. Velikost čísla roste s `glow`, aby rozdíl nebyl jen v barvě.

**`MatchPanel`:** při `tapToFire` se místo klávesnice ukáže řádek s dosahem a velké tlačítko. Místo, které dřív zabrala klávesnice, na telefonu připadne vysvětlení.

**Super-bomba.** `Texts.shot` přestane přidávat `Texts.SUPER_BOMB` na všech stolech. Parametr `superBomb` a pole `shot.superBomb` ze serveru zůstanou, použije je změna `strely-a-dopady` pro nápis při dopadu.

**Fyzická klávesnice.** Při `tapToFire` `Main.client` číslice a Backspace ignoruje, Enter vystřelí číslem zamířeného políčka.

**Texty** v `Texts.luau`: `reach(n, count)` („24 zasáhne 4 pole“), `why(n)` („Proč je tu 24?“) a `sumResult`. Tvary: 1 pole, 2 pole, 3 pole, 4 pole.

**Sčítání** na lehkém stole zůstává s náhodným směrem a přepnutím klepnutím na příklad jako dnes.

## Risks / Trade-offs
- **Dítě bude klepat jen na nejsvětlejší políčka.** Na začátku je to správná strategie a po zásahu ji nahradí zvýraznění sousedů. Sledovat při zkoušce.
- **Zesvětlení prozrazuje, která čísla jsou vzácná**, a tím dobré schovky. Na lehkém stole to nevadí.
- **Rychlejší tahy znamenají rychlejší mince.** Lehký stůl má násobek 1×, zatím neměnit.
