# Design

## Context
Server po výstřelu hned pošle `MatchState` s celým pohledem (`shots`, `foeShots`, každý výstřel má `number`, `hit`, `sunk` a `superBomb`) a s událostí `{ kind = "shot", by = "you" | "foe" }`. `Main.client` stav okamžitě vykreslí: `BoardModel.marks` udělá z čísla vodu na všech jeho políčkách, `Board3D` přepne políčka a vraky a panel ukáže zprávu. Počítač střílí `Config.BOT_DELAY` (1,5 s) po předání tahu. Modely `Assets.raketa` a `Assets.bomba` jsou v projektu, ale nikde se nepoužívají.

## Goals / Non-Goals
**Goals:** průběh výstřelu podle `docs/more-a-efekty.md` jen na klientovi, bez změny pravidel a toho, co server posílá.

**Non-Goals:** zrcadlo, mlha, zvuky a „Méně efektů“ (změna `zrcadlo-mlha-zvuky`), efekty na ploché mřížce.

## Decisions

**Server a klient.** Server mění jen `Config.BOT_DELAY` na 4 s: efekt 2,2 s, kamera zůstane 1 s (`CAMERA_HOLD`) a přesun trvá 0,6 s. Klient dostává stejný `MatchState` jako dnes a efekt skládá jen z výstřelu, který už má. Nic se tak neprozradí dřív, než to server poslal. Polohu nezasažených lodí soupeře efekt nepotřebuje: dopad do vody i zásah plynou z `shot.hit`.

**Časování v čistém modulu `src/shared/ShotTimeline.luau`:**
- `impacts(n)` vrátí políčka čísla s časem dopadu: dvojice a ≤ b v čase `SHOT_FLIGHT` (1,0 s) a každá další dvojice o `SHOT_PAIR_GAP` (0,2 s) později, zrcadlo b × a o `SHOT_MIRROR_GAP` (0,4 s) po své dvojici, úhlopříčka jen jednou.
- `revealed(n, t)` vrátí políčka, která už v čase t dopadla.
- `ends(n)` vrátí konec efektu, nejvýš `SHOT_END` (2,2 s).

Časy jsou v `Config.luau` a modul se testuje v Lune. Alternativa: časování přímo v efektech na klientovi. Zamítnuto, nešlo by ho otestovat bez Studia.

**Zobrazení stavu před dopadem.** `BoardModel.Shot` dostane nepovinné `shown: { [string]: boolean }`. `BoardModel.marks` pak u takového výstřelu označí jen ukázaná políčka (voda, zásah) a potopení až s posledním dopadem. `Main.client` během efektu skládá „zobrazený“ seznam výstřelů: všechny výstřely před tím posledním beze změny, poslední s `shown = ShotTimeline.revealed(n, t)`. Každý dopad znovu vykreslí stav. Stejný seznam dostane `Board3D` pro vraky a plameny, takže vrak vznikne až po posledním dopadu.

**Přehrávání v `Main.client`.** Událost `shot` spustí efekt `{ by, shot, started }`. Do jeho konce platí:
- zpráva z `describe(event)` se odloží,
- `canFire` a klávesy jsou neaktivní (`myTurn() and not playing`),
- kamera míří na moře cíle: soupeřovo u `by = "you"`, vlastní u `by = "foe"`,
- na telefonu v kompaktním pohledu má mřížka režim `hidden`.

Po přirozeném konci efektu kamera zůstane na moři cíle ještě `CAMERA_HOLD` (1 s), teprve pak se přesune podle toho, kdo je na tahu. Ovládání je v té chvíli už aktivní. Přeskočený efekt kameru nedrží. Po konci partie zůstane kamera na moři posledního výstřelu: po prohře na vlastním, po výhře na moři soupeře.

Když přijde další stav, běžící efekt se ukončí: střely zmizí, ukáže se jeho výsledek a případný nový výstřel spustí vlastní efekt. Stav bez události `shot` (`sync`, návrat ke stolu) efekt nespustí, plameny a vraky se jen vykreslí.

**`ShotFx` (nový modul na klientovi)** dělá jen vzhled, o ničem nerozhoduje:
- **Střely:** klon `raketa` nebo `bomba` podle `#cellsFor(n) >= 3`, zmenšený na políčko (`Model:ScaleTo`). Letí po Bézierově oblouku z kraje stolu u střílejícího (strana hráče nebo soupeře) a za sebou má `Trail`.
- **Voda:** sloupec vody a dva kruhy z `Part`, na které běží tween.
- **Zásah:** jednorázový `ParticleEmitter:Emit` (úlomky a jiskry) a `CameraController.shake(0.2)`.
- **Super-bomba:** `BillboardGui` nad středem stolu s `Texts.SUPER_BOMB` na `SUPER_BOMB_SECONDS`.
- **Úklid:** `cancel()` při přeskočení efektu i při odchodu od stolu.

Pozice políček dodá `Board3D.cellPosition(desk, row, col)` (stejný přepočet stran jako `physical`).

**Plameny a potopení v `Board3D`.** Plameny se odvozují ze stavu, ne z efektu. Každé zasažené a nepotopené políčko na obou deskách má malý `ParticleEmitter` s ohněm. Proto hoří i po návratu ke stolu a zhasnou s potopením. Nový vrak, který vznikne během efektu (`render(..., animate = true)`), se za `SINK_SECONDS` nakloní a klesne tweenem pivotu do polohy vraku a chvíli kouří. Bez efektu se položí rovnou.

**Kamera.** `CameraController.shake(seconds)` přidá krátký náhodný posun k poslednímu pohledu. `sit` během otřesu dál funguje.

## Risks / Trade-offs
- [Částice zatíží slabý telefon.] → Málo částic, krátké `Emit` a plameny jen na zasažených políčkách (nejvýš 7). Ověří se na skutečném telefonu.
- [Modely raketa a bomba mají jinou velikost než políčko.] → Zmenší se podle poměru délky modelu a `CELL_STEP`, poměr je v `Config`.
- [Hráč u stolu čeká déle, partie se prodlouží asi o 2,5 s na tah.] → Je to záměr kvůli čitelnosti. Kratší průběh přinese „Méně efektů“ ve změně 7.
- [Výstřel se pošle a server odpoví chybou.] → Efekt startuje jen na událost `shot`, chyba žádný efekt nespustí.
