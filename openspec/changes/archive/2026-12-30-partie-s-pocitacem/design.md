# Design

## Context
Pravidla jsou v `src/shared`:
- `GameLogic` umí rozmístění, výstřel, konec partie, pohled hráče i tahy počítače.
- `Config.TABLES` popisuje tři obtížnosti, včetně `showNumbers` a `showSum`.

Ze změny `stul-a-mrizka` je hotové:
- usednutí přes atributy `TableId` a `Side`,
- míření v `BoardModel`, které kreslí `Board3D` a `BoardFlat`,
- plochá mřížka na telefonu.

Chybí vzdálené události, stav partie na serveru, vlastní moře, lodě a klávesnice. Současný `BoardModel` ukazuje mezisoučty na každém stole a nezná opakovaný součet, souseda ani výsledek.

## Goals / Non-Goals

**Goals:**
- Celá partie proti počítači, kterou řídí server, na počítači i telefonu.
- Klient dostane jen to, co smí vidět.
- Logiku obrazovek, kterou jde testovat v Lune, držet v čistých modulech.

**Non-Goals:**
- Druhý hráč, mlha, rakety, zrcadlo, zvuky a odměny (viz proposal).
- Víc stolů. Server ale drží partie podle `TableId`, aby lobby nebylo potřeba přepisovat.

## Decisions

### Co běží na serveru
- **`MatchService`** drží pro každý stůl nejvýš jednu partii: `GameLogic.State`, stranu hráče, časovač rozmístění a pořadové číslo partie (generaci). Hráč je v `GameLogic` hráčem s číslem své strany, počítač tím druhým.
- **Úkony hráče** se dějí jen na serveru: založení partie, položení a zvednutí lodě, Náhodně, Hotovo, výstřel a Hrát znovu.
- **Počítač:**
  - Rozmístí lodě přes `GameLogic.fillShips` hned při založení partie.
  - Střílí po `Config.BOT_DELAY` sekundách náhodnou volbou z `GameLogic.botOptions`.
  - Každý odložený úkol nejdřív porovná generaci partie, takže po zrušení nebo odvetě nic nedoběhne.
- **Kdo začíná** se losuje přes `Random.new()` až po skončení rozmístění.
- **Časovač rozmístění** (`Config.PLACING_SECONDS`) doplní lodě přes `GameLogic.fillShips` a spustí souboj.
- **Zrušení partie:** `TableService` dostane signál `seatChanged(tableId, side, player?)`. `MatchService` na něj partii zruší, když hráč vstane, a stejně tak při `PlayerRemoving`. Obnova postavy už dnes vede přes uvolnění sedadla.

### Vzdálené události
Server vytvoří v `ReplicatedStorage` složku `Remotes` se dvěma `RemoteEvent`:
- **`MatchAction`** (klient → server): `(action: string, data: any)`. Povolené akce jsou `start`, `place {row, col, vertical}`, `random`, `ready`, `fire {number}` a `again`. Neznámá akce nebo špatné typy se tiše zahodí.
- **`MatchState`** (server → klient): po každé změně pošle hráči `GameLogic.view(state, side)` a k tomu:
  - `secondsLeft`: zbývající čas rozmístění,
  - `foe`: `"computer"`,
  - `first`: kdo začínal,
  - `event`: co se právě stalo: `start`, `shot` (kdo a jaké číslo), `placed`, nebo `error` s kódem odmítnutí.

  Obtížnost je v poli `tableLevel` z pohledu. Pohled zakrývá polohu nezasažených lodí počítače, viz specifikace `pravidla-partie`. Hráč, který u stolu sedí bez partie, dostane `{phase = "idle", tableLevel, canStart}`. Hráč, který vstal, dostane `nil`. Payload skládá čistý modul `MatchView`, otestovaný v Lune.

**Proč rozmisťuje server po klepnutích a ne klient celou flotilou:** server musí při vypršení času znát rozpracované lodě, aby je nechal na místě, a nemusí věřit žádné flotile od klienta. Prodleva jednoho klepnutí (asi 0,1 s) je při rozmísťování v pořádku.

**Četnost:** server pro každého hráče hlídá čas posledního úkonu. Výstřel smí přijít nejdřív `Config.FIRE_COOLDOWN` (0,5 s) po předchozím, ostatní akce po `Config.ACTION_COOLDOWN` (0,1 s). Co přijde dřív, se zahodí.

### Čisté moduly ve `src/shared` (testy v Lune)
- **`Placement`:**
  - `tap(ships, row, col, vertical)` vrátí nové lodě. Klepnutí na loď ji zvedne, jinak položí další chybějící délku přes `GameLogic.shipCells` a `fits`.
  - `blocked(ships)` vrátí políčka s křížkem.

  Používá ho server, klient jen kreslí, co dostal. `GameLogic` zůstává beze změny.
- **`Hints`:**
  - `sum(row, col, flip)` vrátí třeba „6 řad po 5“ a „5 + 5 + 5 + 5 + 5 + 5“.
  - `neighbour(row, col, hits)` vrátí třeba `{n = 24, d = 4}`.

  Čte se podle `Config.TABLES[level]`.

### Klient
- **`BoardModel`** dostane obtížnost a znalost výstřelů:
  - `cell` vrací text podle stolu: hodnota všude na lehkém, mezisoučty jen tam, kde je `showSum`, a výsledek v cíli na lehkém nebo u už vystřeleného čísla.
  - Zásah a voda mají přednost před mířením.
  - Testy se rozšíří v `tests/board.luau`.
- **`Board3D`** nově kreslí:
  - na obou deskách klony `zasah`, `voda` a `potopena`,
  - na vlastní desce lodě (`lod2`, `lod3`, stejně jako značky zmenšené a natočené podle strany) a při rozmístění `zakaz`.

  `pick` vrací i desku, aby šlo klepnout na vlastní moře.
- **`BoardFlat`** ukazuje vlastní moře při rozmístění a moře soupeře, když je hráč na tahu. Když hraje počítač, plochá mřížka se schová a telefon ukáže 3D stůl, kde je vidět vlastní moře. Odpovídá to zadání: 3D pohled pro start, let raket a konec.
- **`MatchPanel`** (nový) obsahuje obrazovku partie pro počítač i telefon:
  - tlačítko Hrát s počítačem,
  - ovládání rozmístění: Směr, Náhodně, Hotovo a odpočet,
  - klávesnici 0–9 se Smazat a Vystřelit, na počítači i fyzickou,
  - zprávu, poslední výstřely, nápovědu a konec partie.

  Dotykové plochy mají aspoň 44 bodů. Na telefonu sdílí místo s ovládáním ploché mřížky.
- **Kontrola zamířeného čísla** běží jen na klientovi. Nic netají, jen ušetří tah, a server výstřel stejně ověří pravidly.
- **Texty** jsou všechny v `Texts.luau`, včetně překladu chybových kódů. U `not_in_table` se použije `MathUtils.whyMissing`.

### Obtížnost stolu
Atribut `Level` (1 až 3) na modelu `GameTable`. Server ho jen čte, ručně postavený stůl nemění. Když chybí nebo je mimo rozsah, platí 1. Ve Studiu jde přepnout ručně, aby šly vyzkoušet všechny tři stoly.

## Risks / Trade-offs
- **Odezva serveru při rozmístění** je asi 0,1 s. Zmírnění: tlačítko reaguje hned zvukem nebo zvýrazněním, loď se ukáže po odpovědi. Na reálném telefonu to vyzkouší člověk.
- **Nová podoba stavu z `MatchState`** nesmí nic prozradit. Zmírnění: posílá se jen výsledek `GameLogic.view` doplněný o čísla bez poloh. Na serveru se přidá test (úkol), že pohled během souboje neobsahuje `foeShips`.
- **Na telefonu je málo místa pro klávesnici vedle mřížky.** Zmírnění: na šířku je klávesnice 3 × 4 vpravo, na výšku pod mřížkou a příklad se zkrátí. Rozvržení se ověří v Device Simulatoru i na skutečném telefonu.
- **Odložený výstřel počítače po zrušení partie.** Zmírnění: kontrola generace partie.

## Migration Plan
Nic se nepřevádí. Stůl bez atributu `Level` se chová jako lehký.
