# Design

## Context

- **Dnes:**
  - `MatchPanel` má tlačítko `Direction` s textem `Texts.HORIZONTAL`/`Texts.VERTICAL`;
  - `Main.client` drží `vertical` a `onDirection` ho přepne;
  - `MatchMessages.buttons` vrací pro simulaci text tlačítka;
  - příští loď určuje `Placement.nextLength(ships)`: první chybějící délka v pořadí `Config.SHIP_LENGTHS = {3, 2, 2}`.
- **Orientace na obrazovce:**
  - „vodorovná“ loď má stejný řádek, takže sloupce jdou zleva doprava na ploché mřížce;
  - na 3D stole leží sloupce podél osy X (`Board3D.spot`) a kamera se dívá podél osy Z;
  - strana 2 má desku i kameru otočené o 180° (`physical`, `CameraController`), takže sloupce jdou zleva doprava od obou židlí;
  - vodorovná loď je tedy na obrazovce vždy naležato a svislá nastojato, obrázek nepotřebuje znát pohled ani židli.

## Goals / Non-Goals

**Goals:** srozumitelné tlačítko bez čtení, obrázek, který se shoduje s tím, co se položí, a náhled lodě na moři před položením.

**Non-Goals:**
- otáčení položené lodě;
- změna pravidel nebo serveru;
- otočení gestem.

## Decisions

1. **`src/client/ShipIcon.luau`:**
   - kreslí loď z prvků rozhraní (N dílků v řadě ve stejných barvách jako loď na ploché mřížce) a vedle ní kruhovou šipku „↻“;
   - API: `new(parent)`, `set(length, vertical, animate)`, `setEnabled(on)`;
   - loď je v `CanvasGroup`, který se otáčí vlastností `Rotation` o 90° (tween `Config.ROTATE_SECONDS = 0.25`);
   - `CanvasGroup` je uvnitř vlastního rámečku, protože `UIListLayout` ignoruje `Rotation` svých přímých dětí (zjištěno ve Studiu);
   - bez animace se `Rotation` nastaví hned;
   - při změně délky se dílky přestaví beze změny otočení.
2. **Délka na obrázku je `Placement.nextLength(ships)`,** tedy loď, kterou opravdu položí příští klepnutí. Po zvednutí jediné lodě je to její délka. Když hráč zvedne víc lodí, ukáže se ta, která přijde na řadu jako první, jinak by obrázek lhal o tom, co se položí. Pravidla se nemění. Uživatel tuto variantu potvrdil 31. 12. 2026.
3. **Neaktivní:** `nextLength == nil` nebo `placingDone`, tedy šedý obrázek s poslední délkou.
4. **Název „Otočit“ (`Texts.ROTATE`):**
   - je to text tlačítka pro simulaci;
   - je vidět vpravo od obrázku, jen když je tlačítko aspoň 150 bodů široké, jinak jen obrázek;
   - `HORIZONTAL` a `VERTICAL` zmizí z `Texts`.
5. **`MatchMessages.buttons`:** tlačítko `direction` dostane `text = Texts.ROTATE` a pole `ship = { length, vertical }`. Pomocná funkce testů vypíše „Otočit (3 nastojato)“, aby šel směr ověřit v simulaci.
6. **Animace:** jen při klepnutí na tlačítko, a jen když `fewerEffects` je false. Změna délky po položení se neanimuje.

7. **`Placement.preview(ships, row, col, vertical)`** ve sdíleném modulu (testuje se v Lune):
   - vrací `{ cells, ok }`, kde `cells` jsou políčka z `GameLogic.shipCells` (i s posunem u kraje) a `ok` je `GameLogic.fits`;
   - vrací `nil`, když je na políčku položená loď (klepnutí ji zvedne) nebo jsou všechny lodě položené;
   - je to stejný výpočet jako v `Placement.tap`, takže náhled nemůže ukázat jiné místo, než kam se loď položí.
8. **Vstup při rozmísťování na vlastním moři:**
   - `Main` ho řeší přes `UserInputService` a ne přes `Activated` políček, protože `Activated` se při posunu prstu na jiné políčko nespustí;
   - políčko pod bodem dá `BoardFlat.pickOwn(screenPos)` (z `AbsolutePosition` a `AbsoluteSize` mřížky vlastního moře) nebo `Board3D.pick`;
   - **myš:** `InputChanged` (pohyb) obnoví náhled, puštění levého tlačítka položí;
   - **dotyk:** `InputBegan` začne držení a ukáže náhled, `InputChanged` ho posouvá a `InputEnded` položí na posledním políčku, nebo nic, když prst skončil mimo vlastní moře;
   - krátké klepnutí je jen stisk a puštění na stejném políčku, proto se chová jako dnes;
   - `processed` se pro vlastní moře při rozmísťování nekontroluje, protože políčka ploché mřížky jsou tlačítka a jejich vstup je vždy „processed“;
   - `onTap` z `BoardFlat` při rozmísťování loď nepokládá, aby se nepoložila dvakrát;
   - otevřené Nastavení vstup dál blokuje.
9. **Vzhled náhledu:**
   - **plochá mřížka:** políčka náhledu dostanou v `SeaSurface` překryv v barvě lodi s průhledností 0,5, na zakázaném místě červený (`SeaTheme.hit`), bez textu;
   - **3D stůl:** průhledná kopie modelu `lod2` nebo `lod3` (průhlednost 0,55, bez kolizí a stínu) na políčkách náhledu, na zakázaném místě červeně zbarvená;
   - náhled zmizí při puštění, odjetí myši z moře, změně fáze a po Hotovo;
   - je vidět jen na vlastním moři a jen při rozmísťování;
   - se změnou směru tlačítkem Otočit se hned otočí i náhled pod myší.

## Risks / Trade-offs

- **Rotace rámečku v GUI otáčí i ohraničení a stín;** loď je proto čtverec s průhledným pozadím a dílky uvnitř.
- **Na úzkém telefonu na výšku** je tlačítko polovinou šířky panelu, asi 170 bodů. Obrázek 3 dílků se šipkou se vejde, název může zmizet.
- **Na 3D stole se loď položí až po puštění, ne po stisku.** Zpoždění je jen délka klepnutí a sjednotí se s plochou mřížkou.
- **Prst zakrývá náhled.** Loď je delší než prst, takže je vidět aspoň její část. Posun náhledu nad prst by neodpovídal políčku, na které hráč ukazuje, proto se nedělá.
- **Obrázek při víc zvednutých lodích** ukazuje pořadí podle pravidel, ne poslední zvednutou. To je vědomé rozhodnutí 2.
