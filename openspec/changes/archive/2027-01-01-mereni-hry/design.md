## Context

- **`AnalyticsService`** (dokumentace Robloxu, ověřeno):
  - posílá jen ze serveru a jen z publikované hry, ze Studia a od klienta nic;
  - `LogOnboardingFunnelStepEvent(player, step, name)`: jednorázový trychtýř, opakovaný krok Roblox ignoruje a přeskočený krok dopočítá;
  - `LogCustomEvent(player, name, value?, fields?)`: vlastní události;
  - pole jsou jen `CustomField01` až `03` a hodnoty musí být texty;
  - limity: 100 názvů vlastních událostí, 10 trychtýřů, 3 pole na událost, 8 000 kombinací hodnot polí, 120 + 20 × CCU událostí za minutu. Co je přes limit, tiše zmizí.
  - Vestavěné přehledy Engagement a Retention už měří příchody, délku hraní a návraty D1, D7 a D30. Na návraty se proto žádná vlastní událost neposílá.
- **Hra:** `TableMatch` (čisté jádro s `env`) řídí partie, `TableService` sedadla, `ProfileCore` postup (`isEmpty` pozná prázdný postup). Chybný výsledek kontroluje klient a serveru ho neposílá (invariant U2), otevření alba je také jen na klientovi.

## Goals / Non-Goals

**Goals:**
- Trychtýř první hry a 5 vlastních událostí, každá s nejvýš 3 poli.
- Pořadí a „jednou“ se dá ověřit v Lune bez Robloxu.
- Žádné osobní údaje, nic mimo Roblox, hra bez měření funguje stejně.

**Non-Goals:**
- Ekonomické události mincí, A/B testy, ConfigService.
- Měření na klientovi.
- Vlastní přehledy nebo ukládání měření do DataStore.

## Decisions

- **Čisté jádro `src/shared/Measure.luau`.** `Measure.new(env)` s `env.send(player, kind, name, step|value, fields)`.
  - Drží pro každého hráče, jestli je nový, nejvyšší odeslaný krok, počet partií v relaci a hlášení za partii.
  - Krok `n` pošle jen tehdy, když poslední odeslaný krok je `n − 1`. Nic se nepřeskakuje, protože Roblox by přeskočené kroky dopočítal a zkreslil odpady.
  - Názvy kroků a událostí a hodnoty polí jsou v `Config.MEASURE`.
- **„Nový hráč“ = prázdný postup při příchodu** (`ProfileCore.isEmpty`). Krok 1 odejde až po načtení postupu. Kdo se vrátí s mincemi, trychtýř už neposílá. Díky tomu se nemění uložený postup a na vracející se hráče se nepálí limit.
- **Napojení:**
  - `TableMatch` dostane volitelný `env.measure` a volá ho:
    - při prvním úspěšném `place` nebo `random` (první loď);
    - při kompletní flotile (všechny lodě);
    - při prvním platném výstřelu a prvním zásahu;
    - při startu partie (`ZacatekPartie`, počítá se začátek druhé partie);
    - při konci (`KonecPartie`, dohraná partie);
    - v `leaveMatch` ve fázi `placing` nebo `battle` (`OdchodUprostred`).
  - Usednutí hlásí `TableMatch.seatChanged` (dá se tak otestovat v simulaci), příchod `ProfileCore` přes `env.onLoaded` po načtení.
  - Bez `env.measure` se nic neděje, takže stávající testy se nemění.
- **Hlášení od klienta:**
  - Chybné výsledky počítá `Main.client` v paměti za partii. Na konci partie pošle jednou `MatchAction("mistakes", { number = n })` (už povolené pole `number`, F3 nedostane nové pole).
  - `TableMatch` ho přijme jen od hráče té partie ve fázi `finished`, jen jednou za partii, jen jako celé číslo 0 až `Config.MEASURE.maxMistakes` (200). Nic jiného nemění a nastavuje vlastní časovač četnosti, ať neblokuje další úkony. Při 0 se nic neposílá.
  - Otevření alba pošle klient jako `ProgressRequest("album")`. Server ho přijme nejvýš jednou za `Config.MEASURE.albumCooldown` (10 s).
- **`MeasureService` na serveru:**
  - Ve Studiu (`RunService:IsStudio()`) `send` nic nedělá.
  - Jinak každé volání běží v `task.spawn` a `pcall`. Chyba se zapíše jednou přes `warn` pro vývojáře a hra pokračuje.
  - Pole se skládají jako `{ [CustomField01.Name] = "Obtížnost - 2", ... }`.
- **Rozpočet limitů:** 5 názvů vlastních událostí ze 100, 1 trychtýř z 10, nejvýš 3 pole. Kombinací hodnot polí je 3 × 2 × 2 = 12 z 8 000. Na hráče a partii je to zhruba 5 událostí, při 12 hráčích hluboko pod 360 za minutu.
- **`docs/mereni.md`:** tabulka otázka → událost nebo krok → kde ji najít v Creator Hubu. Návraty a délka hraní odkazují na vestavěné přehledy.

### Co dostane klient

Nic nového. Klient jen posílá dvě hlášení (počet chybných výsledků, otevření alba) a server nic nevrací.

### Invarianty

- **U2 (chybný výsledek nic nestojí):** hlášení počtu přijde až po konci partie a nemění tah, mince, partii ani nic jiného. Test to ověří stejnou partií s hlášením i bez něj.
- **F2:** klient nedostane nic nového, pohled (`GameLogic.view`) se nemění.
- **F3:** server rozhoduje o všem. Hlášení klienta jen doplní počet do měření a ověří se typ, rozsah i četnost.
- **M1 až M8, F1, U1, U3, U4:** pravidla, texty a střelba se nemění.

## Risks / Trade-offs

- **Hráč může počet chybných výsledků zkreslit** (poslat 0 nebo 200). Hru to neovlivní, zkreslí jen souhrn. Rozsah je omezený.
- **Hráč, který odejde a vrátí se před dohráním první partie**, už má mince, a jeho trychtýř skončí. Přehled proto ukazuje první návštěvu, což je záměr.
- **Ověření jde jen v publikované hře** a grafy se plní asi 24 hodin. Ruční zkouška ve Studiu ověří jen, že hra běží a nic se neposílá. Skutečné události se ověří v Creator Hubu po publikování (View Events).
