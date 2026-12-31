## Context

- **Dnes:** hráč bez partie dostane `MatchView.idle` (fáze `idle`, jen `canStart` a `reason`). Úkony `place`, `random`, `clear`, `undo` a `move` v `TableMatch` projdou jen přes `placingMatch`, tedy jen v partii ve fázi `placing`. Klepnutí na vlastní moře před startem server zahodí.
- **Telefon:** `Main.client` v kompaktním pohledu ukazuje ve fázi `idle` moře soupeře (`"enemy"`).
- **Molo a cedulka:** `TableMatch.publish` posílá `TableSign.Status`, kde `placed` (délky položených lodí) se plní jen ve fázi `placing`. `TableSign.ships` podle něj ubírá lodě z mola.
- **Panel:** `MatchPanel` dává v `idle` řádek Odejít (1/3) a Hrát (2/3) s mezerou `GAP = 6`. Při rozmísťování je mřížka 3 × 2: Otočit, Náhodně, Začít znovu / Vzít loď zpátky, Hotovo, odpočet.
- **Četnost úkonů** hlídá už `TableMatch` (`Config.ACTION_COOLDOWN`), platí pro všechny úkony.

## Goals / Non-Goals

**Goals:**
- Klepnutí na desku po usednutí vždy něco udělá: na vlastním moři položí loď, na moři soupeře ukáže zprávu.
- Položené lodě přejdou do partie a s plnou flotilou se neklepe Hotovo.
- Soukromí jako dosud: lodě před startem zná jen server a jejich majitel.

**Non-Goals:**
- Změna automatického startu partie dvou hráčů po usednutí druhého.
- Ukládání lodí mezi stoly nebo mezi návštěvami.
- Pokládání lodí, když u stolu běží cizí partie (`reason = "busy"`).

## Decisions

1. **Lodě před startem drží `TableMatch` v tabulce `drafts[tableId][side] = { player, ships }`.**
   - Platí, když hráč sedí a u stolu není rozehraná partie: žádná, nebo skončená partie, ve které hráč nebyl (`reason` `alone` nebo `together`).
   - Hráč s vlastní skončenou partií vidí konec partie a lodě před startem nemá. Hrát znovu tak začíná s prázdným mořem jako dnes.
   - Alternativa: založit partii ve fázi `placing` bez odpočtu hned po usednutí. Zamítnuto, protože by se změnila cedulka, fáze pro molo, logika `tryTogether` a „Hrát s počítačem“ by nemělo co zakládat.
2. **Úkony sdílí kód s rozmísťováním.** Pomocná funkce vrátí cíl úkonu: lodě partie při `placing`, nebo koncept před startem. `place`, `random`, `clear`, `undo` a `move` pak pracují nad seznamem lodí stejně (`Placement.tap`, `Placement.move`, `GameLogic.fillShips`). `ready` před startem server odmítne bez odpovědi.
3. **Založení partie (`newMatch`) převezme koncepty** lidských stran: `ships = draft.ships`. Když `GameLogic.validFleet(ships)`, je strana hned `ready`. Když jsou po založení obě strany `ready` (počítač je vždy), zavolá se rovnou `beginBattle` a odpočet rozmístění se nezaloží. Koncepty se pak smažou.
4. **Smazání konceptu:** v `onSeatChange`, když se sedadlo uvolní nebo vymění, a v `playerRemoving`. Koncept patří hráči i straně, takže vyměněný hráč cizí lodě nikdy nedostane.
5. **Pohled:** `MatchView.idle` dostane volitelný seznam vlastních lodí (`ships`) a příznak `placing = true`, když hráč smí pokládat. Lodě jsou jen hráče, který pohled dostane. Soupeř dostane svůj `idle` nebo pohled partie, kde koncept druhé strany není.
6. **Molo:** `publish` plní `placed` i ve fázi `none` z konceptů. `TableSign.ships` ubírá lodě i ve fázi `none`. `TableSign.code` se nemění, cedulka zůstane „Čeká hráč. Přisedni si!“.
7. **Klient:**
   - `Main.client` v `idle` s `placing` zachází s vlastním mořem jako při rozmísťování (náhled, přetažení, Otočit, klávesa R). Kompaktní pohled ukazuje vlastní moře.
   - Klepnutí na moře soupeře v `idle` ukáže místní zprávu `FOE_SEA_LATER`.
   - `MatchMessages.prompt` v `idle` a `reason = "alone"`: `PLACE_PROMPT` nebo `PLACE_PROMPT_MOUSE`. S plnou flotilou: `SHIPS_READY_START` nebo `SHIPS_READY_START_MOUSE`. `busy` a `together` zůstávají.
   - `MatchMessages.buttons` v `idle` s `placing`: direction, random, clear, undo, a k tomu leave a start.
8. **Rozložení panelu:** tlačítka pro lodě jsou ve stejné mřížce 3 × 2 jako při rozmísťování, místa Hotovo a odpočtu zůstanou prázdná. Pod nimi je řádek Odejít a Hrát (`START_HEIGHT`). Po startu se řádek Odejít a Hrát schová a tlačítka pro lodě se neposunou. Mezera v řádku Odejít a hlavní akce je `Config.LEAVE_GAP = 12` (laditelné číslo patří do `Config`).
9. **Texty** (cs i en se stejnými klíči): `SHIPS_READY_START`, `SHIPS_READY_START_MOUSE`, `FOE_SEA_LATER`. Server posílá jen fázi, lodě a příznaky.

## Risks / Trade-offs

- **Výška panelu na telefonu 667 × 331:** dvě řady tlačítek pro lodě, řádek Odejít a Hrát (56) a zpráva (48). Při `keyH` 44 a mezerách 6 to dává asi 210 bodů z asi 260 dostupných. Na výšku se panel zvětší podle `need`, mřížka se může mírně zmenšit. Ověří test rozložení a zkouška ve Studiu.
- **Partie dvou hráčů začne sama, jakmile si přisedne druhý.** První hráč tak často klepne na „Hrát“ až po startu, nikdy. To je v pořádku, jeho lodě přejdou do partie.
- **Klepnutí v okamžiku startu:** úkon `place` může dorazit těsně po založení partie. Pak ho zpracuje rozmísťování (stejný kód), případně se zahodí, když je hráč už hotový. Lodě se nezdvojí, protože je drží jediný seznam.

## Závislosti a souběh

- **`viditelne-odejit`** přidává do `hraci-stul` požadavek „Odejít u hlavních akcí“ (řádek Odejít 1/3 a hlavní akce 2/3). Tahle změna k němu přidává samostatný požadavek o mezeře, aby nepřepisovala požadavek, který ještě není archivovaný. `viditelne-odejit` by se mělo archivovat dřív.
- **`presunuti-lodi`** přidává úkon `move`. Lodě před startem ho mají taky. Archivovat dřív.
- **`tabule-v-zatoce`** mění požadavek „Cedulka u stolu“ v `lobby`. Tahle změna ho proto nemění. To, že lodě před startem cedulku nezmění, hlídá scénář „Loď před startem“ u mola.

## Odchylky při implementaci

- **Oba hotoví už při startu ve dvou nenastane.** Lodě před startem smí mít jen hráč, který v partii u stolu nebyl. Dva takoví hráči u jednoho stolu bez partie spustí partii hned po usednutí druhého, takže druhý nestihne nic položit. Scénář „Oba hotoví před startem“ jsem proto nahradil dosažitelným případem „Hrát spolu s hotovými loděmi“. Kód rovnou souboj pro oba hotové umí (proti počítači se to děje vždy).
- **Výzva ve dvou:** při „Hrát spolu“ zůstává zpráva „Můžete hrát spolu. Klepněte oba na Hrát spolu.“, i když hráč smí pokládat lodě. Že musí klepnout oba, je důležitější.
- **`MatchMessages.describe`** dostal volitelný parametr `touch`, aby zpráva po položení lodě před startem říkala „Klepni“, nebo „Klikni“.
