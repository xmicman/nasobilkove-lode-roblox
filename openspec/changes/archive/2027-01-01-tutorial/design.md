## Context

- **Hláška partie:** je jeden `TextLabel` `Message` v panelu (`MatchPanel`). Text skládá `MatchMessages.infoLines(payload, ctx)` bez Roblox API. Pořadí: varování limitu tahu, prohlížení vlastního moře, `ctx.message` (výsledek výstřelu, odmítnutí, „To není ono, zkus to znovu.“), výzva. Nápovědy lehkého stolu (`ctx.hints`) se připojují pod ně.
- **Tlačítka:** `Random`, `Start`, `Ready`, `TapToFire` (lehký stůl), `Keypad` s `Fire` (střední a těžký stůl). Všechna jsou v `MatchPanel`.
- **Moře:**
  - Plochá mřížka má políčka jako tlačítka (`flat.cells`).
  - 3D stůl dává polohu políčka `Board3D.cellPosition(desk, row, col)`, na obrazovku ji převede kamera.
  - Zvýraznění „kam pokračovat“ (`Targets.follow`, obrys `Follow`/`Pokracovani`) dnes kreslí jen lehký stůl.
- **Stoly v zátoce:**
  - Obtížnost je v atributu `Level` modelu stolu.
  - Volný stůl pozná klient podle cedulky: štítek se značkou `NasobilkoveCedulka` má atribut `SignCode`, a ten je u volného stolu `free`. `Seat.Occupant` se nehodí, protože na židli sedí i postava počítače.
  - Usednutí pozná klient podle atributů hráče `TableId` a `Side`.
- **Nový hráč:**
  - `ProfileCore` po načtení zjistí prázdný postup (`isEmpty(stored)`) a předá ho měření jako `fresh`.
  - Postup se ukládá jako změny (`delta`), které `Progress.merge` spojí s uloženým stavem.
  - Nastavení se posílají přes `ProgressRequest("settings", …)`.
- **Tok hry:** před startem hráč u stolu pokládá lodě bez odpočtu. Když jsou všechny lodě položené, zpráva říká „Lodě jsou připravené. Klepni na Hrát.“ Krok „stiskni Hrát“ v zadání chybí, bez něj by tutoriál mezi kroky 2 a 3 nic neukázal.

## Goals / Non-Goals

**Goals:**
- Nový hráč pochopí při prvním výstřelu, že střílí číslem a zasáhne všechna jeho místa.
- Tutoriál je součást běžné partie a nic neblokuje.
- Logika kroků je testovatelná v Lune a nemůže vidět lodě soupeře.

**Non-Goals:** průvodce, cvičná mapa, video, hlas, odměna, tutoriál alba a barev, změna pravidel nebo počítače.

## Decisions

### Kroky

Logika je v `src/shared/Tutorial.luau` bez Roblox API. `Tutorial.current(input)` vrátí aktuální krok, nebo nil: klíč textu, čísla do textu, cíl ukazatele a políčka ke svícení.

| Id | Bit | Kdy se ukáže | Cíl | Hotovo, když | cs | en |
|---|---|---|---|---|---|---|
| `sedni` | 1 | nesedí u stolu | `table` (šipka ve světě) | sedí u libovolného stolu | Sedni si ke stolu. | Sit down at a table. |
| `schovej` | 2 | sedí, flotila není celá, partie není v souboji | `random` | flotila je celá nebo začal souboj | Schovej svoje lodě. | Hide your ships. |
| `zacni` | 3 | flotila je celá a je vidět Hrát nebo Hotovo | `start` / `ready` | začalo rozmísťování nebo souboj / hráč je hotový | Lodě jsou schované. Klepni na Hrát. / … na Hotovo. | Your ships are hidden. Tap Play. / … Tap Done. |
| `vyber` | 4 | souboj, je na tahu, nemíří, ještě nestřílel | `foeSea` | zamířil nebo vystřelil | lehký: Vyber číslo. · střední/těžký: Klepni na políčko, ukáže příklad. | Pick a number. · Tap a square to see a problem. |
| `napis` | 5 | jen střední a těžký stůl: míří, nic nenapsal, ještě nestřílel | `keypad` | napsal číslici nebo vystřelil | Spočítej příklad a napiš číslo. | Work it out and type the number. |
| `vystrel` | 6 | je na tahu, míří (lehký) nebo má napsané číslo (střední, těžký), ještě nestřílel | `fire` | první vlastní výstřel odešel | Trefíš všechna místa s tímhle číslem. | You hit every spot with this number. |
| `mista` | 7 | dopadl první vlastní výstřel | svítí jeho políčka | uplynulo `Config.TUTORIAL.infoSeconds` (4 s), začal další výstřel, nebo hráč zamířil | Jeden výstřel, {n} místa! · n = 1: Tohle číslo je tu jen jednou. | One shot, {n} spots! · This number is here only once. |
| `trefa` | 8 | hráč je na tahu a jeho dřívější výstřel zasáhl nepotopenou loď | svítí `Targets.follow` | další vlastní výstřel odešel → tutoriál je dokončený | Trefa! Loď pokračuje hned vedle. | Hit! The ship goes on right next to it. |

- **Česká čísla v kroku `mista`:** 2 až 4 „místa“ (víc než 4 místa číslo mít nemůže, M4). Věta používá `Texts.places`, které už množné číslo umí.
- **Pořadí se neřídí seznamem.** `current` vždy vrátí první krok, jehož podmínka platí a jehož bit ještě není ve splněných. Když hráč udělá něco dřív, například vystřelí bez míření, odpovídající kroky se označí jako splněné a neukážou se. Nic neblokuje a nikdy se nečeká na krok, který už nemůže nastat.
- **`trefa` až na dalším tahu:** po prvním výstřelu je na tahu soupeř. Během jeho míření běží `mista`. `trefa` se ukáže, až je hráč znovu na tahu, a svítí tam, kam má střílet.
- **Svícení `trefa` na všech stolech:** `Targets.follow` počítá jen z vlastních výstřelů. Na středním a těžkém stole tak jednou ukáže sousedy zásahu, což tam jinak nevidí. Je to jediná výjimka z nápovědy podle obtížnosti a patří k vysvětlení pravidel, ne k výpočtu. Zadání to chce pro všechny stoly.

### Vstup bez lodí soupeře (F2)

`Tutorial.input(view, local)` skládá vstup jen z těchto polí pohledu (`GameLogic.view` / payload klienta):
- `phase`, `yourTurn`, `tableLevel`;
- počet vlastních lodí a velikost flotily;
- `placing`, `ready`;
- vlastní výstřely (`shots`: číslo, `hit`, `sunk`).

Lokální stav klienta přidá: sedí, míří, napsané číslo, dopadlo, čas a splněné kroky. Pole `foe`, lodě soupeře ani jeho moře do vstupu nevstupují.

### Kde je věta

- **U stolu** nahradí větu partie. `ctx.tutorial` v `MatchMessages.infoLines` nahradí `ctx.message` a výzvu, aby zůstala jedna hláška a šlo to testovat v Lune.
  - Přednost před tutoriálem mají jen varování limitu tahu, prohlížení vlastního moře a vysvětlení odmítnutého výstřelu. Jde o `ctx.notice`: chybový kód serveru a „To není ono, zkus to znovu.“. Vysvětlení drží, dokud hráč znovu nezamíří nebo nenapíše číslici.
  - Nápovědy lehkého stolu („Proč je tu 24?“, součet) zůstávají pod větou. Jsou to učivo, ne hláška.
- **Mimo stůl** je věta v malém pruhu nahoře uprostřed (`TutorialView`), mezi Albem a Nastavením. Široký je nejvýš 60 % obrazovky a nepřekrývá tlačítka Robloxu.
- **Křížek u věty** ukončí tutoriál. Vypadá malý (20 bodů), dotyková plocha je 44 × 44. U stolu je vpravo u hlášky, mimo stůl vpravo v pruhu.

### Ukazatel

Vždy nejvýš jeden. Šipka je kreslená z tvarů (jako `ArrowHead`), žlutá s tmavým obrysem, 40 bodů. Laditelná čísla jsou v `Config.TUTORIAL`.

- **Stůl ve světě (`table`):**
  - Cíl: nejbližší stůl s `Level = 1` a cedulkou `free`. Když žádný není, nejbližší volný stůl jiné obtížnosti. Když není volný žádný, šipka není, jen věta.
  - Šipka je `BillboardGui` 6 studů nad středem stolu a přepočítá se každou sekundu.
- **Tlačítka (`random`, `start`, `ready`, `keypad`, `fire`):** šipka míří na tlačítko z té strany, kde je víc místa (nad ním nebo vlevo od něj). Nepřekryje ho ani sousední tlačítka.
- **Moře soupeře (`foeSea`):**
  - Šipka stojí u horního okraje moře soupeře, mimo políčka, a míří dovnitř. Čísla na políčkách nezakryje.
  - Na ploché mřížce se poloha bere z `flat.grid`, na 3D stole z `Board3D.cellPosition("enemy", 0.5, 5.5)` přes kameru.
- **Svícení políček (`mista`, `trefa`):** obrys z `BoardModel` (nová množina `tutorial` vedle `follow`), který kreslí plochá mřížka i `SeaSurface`, u `mista` i na už odkrytých políčkách. Šipka se při svícení neukazuje, protože tam není nic ke klepnutí.
- **Pohyb:**
  - Šipka se pohupuje o 6 bodů (ve světě o 0,4 studu) s periodou 1 s.
  - S Efekty „méně“ stojí a jen svítí.
  - Při letu střely (`effect`) je schovaná, aby nerušila záběr kamery.

### Uložení a průběh (server rozhoduje)

- **Pole v `Progress.State`:**
  - `tutorial: string?`: `nil` znamená, že hráč tutoriál nemá (dřívější hráči). `"new"` běží u nového hráče, `"again"` běží po zapnutí z Nastavení, `"off"` skončil.
  - `tutorialSteps: number`: bity splněných kroků, 0 až 255.
  - Obě pole se ukládají spolu. `Progress.merge` bere hodnoty z poslední změny, stejně jako nastavení.
  - `isEmpty` pole nečte, takže první hra hráče je dál „fresh“ pro trychtýř.
- **Zapnutí:**
  - U nového hráče: když `ProfileCore` po načtení zjistí prázdný uložený postup, nastaví `tutorial = "new"`, `tutorialSteps = 0`.
  - Z Nastavení: `tutorial = "again"`, `tutorialSteps = 0`.
- **Úkony od klienta** přes `ProgressRequest("tutorial", data)`:
  - `{ kind = "step", step = 1..8 }` přidá bit;
  - `{ kind = "close" }` ukončí jako zavřený;
  - `{ kind = "done" }` ukončí jako dokončený, přijme se jen se splněným bitem 8;
  - `{ kind = "restart" }` zapne znovu.
- **Ověření:** server zkontroluje typy a celé číslo. Úkon přijme nejvýš jednou za `Config.TUTORIAL.reportCooldown` (0,2 s), a to kromě `restart` jen u běžícího tutoriálu. Nic z toho nemění partii.
- **Konec první partie:**
  - `MatchService` při začátku partie řekne profilu, že hráč hraje. Profil si zapamatuje (jen v paměti), jestli tutoriál v tu chvíli běžel.
  - Při konci té partie (`finished`, ne odchod) tutoriál, který pořád běží, skončí jako nedokončený.
  - Odchod uprostřed partie tutoriál neukončí: pokračuje v další partii od nesplněných kroků.
- **Klient** dostane `tutorial` a `tutorialSteps` v souhrnu postupu (`Summary`) a splněné kroky hlásí serveru. Ve Studiu bez úložiště běží vše stejně, jen se neukládá.

### Měření

- **Událost:** `Tutorial`, hodnota 1.
  - Pole „Konec - dokončený/zavřený/nedokončený“ a „Spuštění - nový hráč/Nastavení“.
  - Posílá server při ukončení, tedy jednou za každé spuštění tutoriálu.
- **Trychtýř první hry:** beze změny, aby šel porovnat s časem před tutoriálem.
- **Limity Robloxu:** 6 názvů událostí místo 5. Pole dají 6 nových kombinací hodnot, celkem 18, limit je 8 000.

### Nastavení

Tlačítko „Ukázat, jak se hraje“ je v záhlaví okna Nastavení vlevo od křížku, typ `helper`, aspoň 44 bodů vysoké. Nový řádek by se na telefon 667 × 331 nevešel, protože čtyři řádky a odpočet už zaplní výšku. Po klepnutí se okno zavře a tutoriál začne od kroků, jejichž podmínka platí: ke stolu u hráče, který nesedí, u stolu od `schovej`.

### Texty

Klíče `TUT_SIT`, `TUT_HIDE`, `TUT_START`, `TUT_READY`, `TUT_PICK_EASY`, `TUT_PICK`, `TUT_TYPE`, `TUT_FIRE`, `TUT_ONCE`, `tutSpots(n)`, `TUT_HIT`, `TUT_AGAIN`, `TUT_CLOSE`.

- Jsou v `cs.luau` i `en.luau` se stejnými klíči.
- Kontroly: `tests/lang.luau` hlídá stejné klíče, `tests/invarianty.luau` síto U3 a kontrolu U1.
- Změny proti zadání:
  - **Nový krok „Klepni na Hrát.“** V zadání chyběl a bez něj hra mezi kroky 2 a 3 čeká.
  - **Jiné znění kroků 3 a 4 na středním a těžkém stole,** kde se číslo píše.
  - **Anglicky „spots“ místo „places“,** protože je to kratší a dětštější.

## Server a klient

- **Server:**
  - uloží stav tutoriálu;
  - zapne ho u nového hráče;
  - ověří úkony od klienta;
  - ukončí ho po první dohrané partii;
  - pošle měření.
- **Klient:**
  - podle svého pohledu (`GameLogic.view`) a svého stavu rozhodne, který krok ukázat;
  - kreslí větu a ukazatel;
  - hlásí splněné kroky.
- Partie (`GameLogic`, `TableMatch`, počítač) tutoriál nezná a nedostává od něj nic.

## Invarianty

- **F1 (stejná pravidla):** `GameLogic`, `TableMatch`, `ComputerCaptain` a rozmístění lodí se nemění a stav tutoriálu nečtou. Kontrola zdrojů v `tests/invarianty.luau` (F1) se rozšíří o `tutorial`. Počítač hraje stejně a zásah se nezařizuje.
- **F2 (utajení lodí):** vstup `Tutorial` se skládá jen z vlastních polí pohledu. Test pustí dvě partie se stejnými výstřely a různými loděmi soupeře a ověří stejný výstup tutoriálu. Kontrola zdrojů hlídá, že `Tutorial.luau` nečte `foe`. Svícení `trefa` je `Targets.follow`, které čte jen vlastní výstřely, a `mista` jsou políčka už vystřeleného čísla.
- **U1 (pravdivé příklady):** žádný text tutoriálu neobsahuje příklad ani „=“. Krok `mista` uvádí počet míst vystřeleného čísla, který je pravdivý podle M2 a M4. Texty prochází stávající kontrola U1 všech řetězců balíčků.
- **U3 (nehodnotí):** věty popisují, co udělat nebo co se stalo, nikdy dítě. Projdou sítem U3. „Trefa!“ hodnotí výstřel, ne dítě.
- **U4 (číslem, ne polohou):** krok `vyber` vede na lehkém stole k číslu na políčku a na středním a těžkém k příkladu. `vystrel` říká, že se střílí číslem. Tutoriál neposílá žádný výstřel a nemění úkon `fire`, který dál nese jen číslo.
- **U2 (chyba nic nestojí):** tutoriál nic nestojí a nic nedává. Vysvětlení chybného výsledku má přednost před větou tutoriálu.

## Risks / Trade-offs

- **Věta na telefonu zabere řádek navíc, když nahradí krátkou výzvu.** Zmírnění: všechny věty jsou nejvýš 40 znaků, ruční zkouška na 667 × 375 a 375 × 667.
- **Šipka u moře soupeře na 3D stole může vyjet mimo obrazovku, když kamera míří jinam.** Zmírnění: šipka se drží uvnitř obrazovky a při letu střely je schovaná.
- **Stav tutoriálu může po odpojení v půlce kroku ukázat krok znovu, pokud se hlášení nestihlo uložit.** Dopad je malý, jde jen o jednu větu navíc.
- **Krok `trefa` se u hráče, který první loď netrefí do konce partie, neukáže.** Tutoriál pak skončí jako nedokončený, což měření zachytí.
- **Dva klienti stejného hráče (dvě zařízení):** vyhrává poslední změna, nejhůř se krok ukáže dvakrát.
