# Design

## Context

Postup drží `ProfileCore` (`src/shared`, bez Roblox API). Pro každého hráče má záznam se stavem (`state`) a změnami od posledního uložení (`delta`). Ukládá se vždy přes `store.update`, které uložený stav se změnami jen spojí (`Progress.merge(Progress.sanitize(old), snapshot)`). Ve hře je úložištěm DataStore (`ProfileService`), v testech `tests/sim/Store.luau`, které umí selhat.

Co kontrola našla a co jsem ověřil v kódu:
1. `saveEntry` po chybě sníží `inFlight` a další pokus naplánuje až za `PROFILE_RETRY` (10 s). `BindToClose` v `ProfileService` čeká jen, dokud je `inFlight > 0`, takže skončí hned. Hráči, kteří odešli, v `entries` už nejsou a `saveAll` je neuloží vůbec.
2. `Progress.sanitize` pole, kterým nerozumí, zahodí. Každý zápis tedy uloží jen známá pole.
3. `Progress.choose` vrátí `"ok"` i pro barvu, která už je zvolená, a `core.color` pak hned ukládá (`saveSoon`).
4. `load` může číst (`store.get`) ve chvíli, kdy běží `update` téhož hráče. Snímek, který se ukládá, už není v `delta` a ještě nemusí být v přečtených datech.
5. Před načtením se výstřel počítá proti prázdnému `Progress.new()`. Denní úkol se tak může splnit podruhé (`completedDays` a mince jdou do delty) a karta se ohlásí jako nová, i když ji hráč má.

## Goals / Non-Goals

**Goals:**
- Při vypínání serveru uložit postup všech hráčů (i těch, kteří už odešli), dokud to jde, nejdéle do limitu.
- Zápis nikdy nesmaže pole, kterým server nerozumí.
- Načtení a uložení jednoho hráče se nikdy nepřekrývají.
- Před načtením nic neohlásit ani neodměnit podle neznámého stavu. Vše se započte po načtení.

**Non-Goals:**
- Zamykání relace (session locking) a ochrana proti dvěma serverům najednou. Spojování přes `update` to dnes řeší dost dobře.
- Změna tvaru uložených dat nebo klíče `Progress_v1`.
- Zprávy mezi klientem a serverem. Klient se nemění.

## Decisions

### 1. Vypínání: stav „closing“ a seznam neuložených

- `core.saveAll()` nastaví `closing = true` a spustí uložení všech záznamů v `entries` i záznamů v novém seznamu `unsaved`. Do `unsaved` se záznam dostane, když hráč odejde a jeho změny nejsou uložené (nepovedené uložení nebo čekající pokus). Po povedeném uložení se ze seznamu odebere.
- Během `closing` se nepovedené uložení zkusí znovu za `Config.PROFILE_CLOSE_RETRY` (2 s) místo `PROFILE_RETRY`. Limit pokusů `SAVE_ATTEMPTS` se neuplatní, ukončí to až limit čekání.
- `core.inFlight()` nahradí `core.pending()`: počet záznamů, které se právě ukládají, nebo mají neuložené změny (včetně `unsaved`).
- `ProfileService` v `BindToClose` čeká, dokud `pending() > 0`, nejdéle `Config.PROFILE_CLOSE_SECONDS` (25 s, Roblox dává 30 s).
- Proč ne jen kratší `PROFILE_RETRY`: mimo vypínání chceme šetřit limity DataStore a čekat déle.

### 2. Neznámá pole se zachovají

- Ukládací funkce v `ProfileCore` (uvnitř `store.update`) po `Progress.merge` zkopíruje z původních dat `old` každé pole na nejvyšší úrovni, které `Progress` nezná (seznam `Progress.FIELDS`). Známá pole vždy přepíše spojený stav.
- `version` se uloží jako větší z uložené a vlastní verze, aby starší server nesnížil verzi, kterou zapsal novější.
- Proč ne odmítnout zápis u vyšší verze: hráč by na starším serveru během postupné aktualizace nic neuložil.

### 3. Volba barvy

- `core.color` u akce `"choose"` porovná zvolenou barvu před a po. Když se nezměnila, vrátí `"ok"` a nic nezapíše do delty ani neukládá. Klient dostane stejný kód jako dnes.
- Změněná volba jde do delty a uloží se přes `scheduleSave` (do 60 s) a vždy při odchodu. Nákup se dál ukládá hned (`saveSoon`).

### 4. Načtení a ukládání se nepotkají

- Záznam dostane příznak `loading`. `saveEntry` během `loading` jen nastaví `saveAgain` a uloží se po dokončení načtení.
- `load` během `saving` nastaví `loadAgain` a spustí se, až uložení skončí (v `saveEntry` po dokončení).
- Proč ne načítat přes `update`: každé připojení by zapisovalo, což stojí limit zápisů, a `Store` v testech i ve hře by se musel měnit.

### 5. Před načtením

- `Progress.shot` dostane parametr `known: boolean` (postup je načtený). Když je `false`:
  - číslo dnešní řady se jen přidá do `dailyShots` (nejvýš `DAILY_SHOTS`), úkol se nesplní a nic se nepřipíše;
  - karty a objevy se zapíšou do stavu a změn, ale ve vráceném zisku (`Gain`) jsou prázdné, takže se na konci partie neohlásí.
- `Progress.track` karty a objevy do delty bere ze stavu, ne jen ze zisku. Proto dostane zvlášť seznam nově zapsaných (interní zisk), aby se karta z doby před načtením uložila.
- `Progress.merge` dokončí denní úkol vždy, když po spojení má dnešní den aspoň `DAILY_SHOTS` čísel a úkol není splněný. To dnes platí jen pro stejný den, nově i pro případ, kdy změny přinesou novější den. Odměna tak vznikne jen při spojení s uloženým stavem, nejvýš jednou.
- Po načtení (`load`) se stav spojí s uloženým jako dnes a denní úkol se tím případně dokončí. Hráči se pošle nový souhrn, do souhrnu partie se to nepropíše.

### Co běží kde

Všechno běží na serveru (`ProfileCore`, `Progress`, `ProfileService`). Klient dostává stejný souhrn (`Progress.Summary`) jako dnes. Zpráva o nové kartě a splněném úkolu na konci partie se jen méně často objeví (před načtením vůbec).

### Invarianty

- **F1:** pravidla a stav partie se nemění, změna se týká jen ukládání postupu.
- **F2:** klient nedostane nic nového, žádná data o soupeři.
- **F3:** o všem dál rozhoduje server. Klient jen volí barvu, kterou server ověří jako dnes.
- **U2:** chybný výsledek dál nic nestojí. Ukládání se výsledků netýká.
- **M1 až M8, U1, U3, U4:** nedotčené, matematika, texty ani výstřely se nemění.

## Risks / Trade-offs

- [Při vypínání s výpadkem se zkouší ukládat každé 2 s za každého hráče, což může narazit na limit zápisů DataStore] → Zápisy, které limit odmítne, se berou jako nepovedené a zkusí se znovu. Čekání má pevný strop 25 s.
- [Karta nebo denní úkol získané před načtením se neohlásí, i když jsou opravdu nové] → Přednost má pravdivost, hráč je uvidí v albu. Nastává to jen při výpadku.
- [Kopírování neznámých polí uchová i nepořádek, který by tam kdy zapsala chyba] → Zapisuje jen náš server. Pole na nejvyšší úrovni se jen kopírují, nic se z nich nečte.

## Migration Plan

Tvar uložených dat se nemění, nasazení je jen nová verze hry. Návrat zpět je předchozí verze. Pole, která tato verze zachová, starší verze zase zahodí, ale tato verze žádná nová pole nepřidává.
