# Design

## Context

- **Texty dnes:**
  - skoro všechny jsou v `src/client/Texts.luau` (311 řádků, řetězce a funkce s množnými čísly);
  - mimo něj jsou `Config.TABLES[].name` (názvy stolů), `MathUtils.whyMissing`, `Leaderboard` (nadpisy tabule, stavové texty, „Hráč“), `TableSign.TEXTS` (cedulky, text nastavuje server) a `ComputerCaptain.NAMES` (jméno postavy, `Humanoid.DisplayName` nastavuje server);
  - stany na ostrůvcích mají text přímo v modelech `assets/models/stan/*.model.json` („Lehký stůl“ / „čísla jsou vidět“, „Střední stůl“ / „mince 2×“, „Těžký stůl“ / „mince 3×“);
  - modely `assets/models/karta/*` mají české vzácnosti, ale hra je nepoužívá.
- **Server nesestavuje texty partie:** `MatchView` posílá kódy událostí a čísla, zprávy skládá `MatchMessages` na klientovi.
- **Nastavení** se ukládá jako `Progress.State.settings = { effects, view }` a ověřuje `Progress.settings`. Na klientu ho drží `SettingsSync`.
- **Seznam hráčů** bere názvy sloupců ze jmen `IntValue` v `leaderstats`: „Výhry“ a „Mince“ (`Leaderboard.WINS` a `Leaderboard.COINS`). Ty jsou stejné pro všechny klienty.

## Goals / Non-Goals

**Goals:**
- Čeština a angličtina, přepnutí za běhu.
- Jeden zdroj textů na klientovi, test úplnosti.
- Server jen s kódy.

**Non-Goals:**
- Další jazyky (stačí přidat soubor a tlačítko).
- Lokalizační tabulky Robloxu a jeho automatický překlad.
- Překlad jmen hráčů.

## Decisions

1. **Jazykové balíčky:**
   - `src/client/lang/cs.luau` a `src/client/lang/en.luau`, každý vrací tabulku se stejnými klíči: řetězce, tabulky (`RARITY`, `FIND_NAMES`, `COLOR_NAMES`, `TABLE_NAMES`, `TENT_NOTES`, `SIGN`, `CAPTAINS`, …) a funkce (`shot`, `plural`, `coins`, `daily`, `whyMissing`, `formatNumber`, …);
   - množná čísla si řeší každý balíček sám (čeština 1 / 2–4 / 5+, angličtina 1 / jinak).
2. **Přepínač `Texts`:**
   - `src/client/Texts.luau` zůstane jako jediný vstup: `Texts.setLanguage("cs" | "en")`, `Texts.language()` a `Texts.changed` (seznam posluchačů);
   - čtení `Texts.X` jde přes `__index` do platného balíčku, takže stávající volání `Texts.SHOT_FLYING` nebo `Texts.shot(...)` se nemění;
   - moduly si texty nesmějí ukládat při vytvoření, statické popisky obnoví při `Texts.changed`.
3. **Obnova pohledů:**
   - každý pohled se statickými popisky (`BoardFlat`, `MatchPanel`, `AlbumView`, `EndBanner`, `SettingsView`, `ColorShop`) dostane `relabel()`, které nastaví texty znovu;
   - `Main` po změně jazyka zavolá `relabel` u všech a `render()` partie, takže zprávy a tlačítka se složí v novém jazyce;
   - poslední zpráva (`message`) se uloží jako událost, ne hotový text, a znovu se složí: `MatchMessages.describe(event)` se zavolá znovu.
4. **Výchozí jazyk (`src/shared/Language.luau`, bez Roblox API):**
   - `Language.detect(robloxLocale, systemLocale)` → „cs“, když jeden začíná na „cs“ nebo „sk“, jinak „en“;
   - klient dosadí `LocalizationService.RobloxLocaleId` a `LocalizationService.SystemLocaleId`.
5. **Uložení:**
   - `settings.language`: „auto“ | „cs“ | „en“ a `Config.SETTINGS_DEFAULT.language = "auto"`;
   - „auto“ znamená zatím nezvoleno, klient pak použije `detect`;
   - `Progress.settings` přijme i starší tabulku bez `language` (doplní „auto“), jiné neznámé klíče nebo hodnoty dál zahodí;
   - ruční volba pošle „cs“ nebo „en“ přes `SettingsSync` jako ostatní volby.
6. **Sdílené moduly bez textů:**
   - `Config.TABLES[].name` zmizí (názvy jsou v balíčku podle `id`);
   - `MathUtils.whyMissing(n)` se nahradí `MathUtils.missingReason(n)` → `{ kind = "prime" }` nebo `{ kind = "outside", small, big }` a text složí balíček;
   - `TableSign.text` vrátí kód („free“, „waiting“, „computer“, „busy“);
   - `ComputerCaptain.pick` vrátí index jména a `ComputerCaptain.display` se přesune do balíčků (`CAPTAINS[i] .. " (AI)"`);
   - `Leaderboard` si nechá jen logiku, texty a formát čísel jsou v balíčku.
7. **Texty ve světě (`src/client/WorldTexts.luau`):**
   - **Cedulka:** server nastaví na štítek atribut `SignCode` a `Text` nechá prázdný. Klient text složí podle kódu a obnoví ho při změně atributu i jazyka.
   - **Stany:** klient najde `Stan<úroveň>` a do dvou štítků dosadí `TABLE_NAMES[id]` a `TENT_NOTES[id]`. Změna jen u klienta, `Workspace` se nemaže ani nepřestavuje.
   - **Tabule:** server píše jen jména a čísla a nastaví atribut `BoardState` („loading“, „nobody“, „ok“). Nadpisy a stavový text dosadí klient.
   - **Jméno počítače:** server nastaví na model `Pocitac<side>` atribut `CaptainIndex`, klient nastaví `Humanoid.DisplayName` lokálně. Lokální změna se nereplikuje a každý hráč vidí svůj jazyk.
   - Všechny `ScreenGui` a `SurfaceGui` hry dostanou `AutoLocalize = false`, aby je Roblox nepřekládal po svém.
8. **Seznam hráčů:**
   - `leaderstats` dostanou názvy bez jazyka „🏆“ (výhry) a „🪙“ (mince); hodnoty zůstávají, pořadí sloupců podle vytvoření;
   - lokální přejmenování na klientovi by se nedalo spolehlivě udržet, protože seznam hráčů je jádro Robloxu a server jména replikuje.
   - Při zkoušce se ověří, že se obě ikony ukážou na počítači, telefonu i ve webové verzi. Kdyby se „🪙“ někde neukázala, náhradou je „💰“.
9. **Test (`tests/lang.luau`):**
   - oba balíčky mají stejné klíče a stejné typy, rekurzivně;
   - žádný řetězec není prázdný ani nemá „{“ nebo „}“ z nevyplněné šablony;
   - funkce vrátí neprázdný text pro vzorová čísla 0, 1, 2, 5, 21 a 100;
   - zpráva o výstřelu pro všech 42 čísel v obou jazycích nemá dvě „=“;
   - `Language.detect` projde případy ze `scenare.json`;
   - anglické zprávy o výstřelu, množná čísla a důvod čísla mimo tabulku jsou ve `scenare.json` (sekce `jazyk`).
10. **Anglické texty:**
    - krátké, přítomný čas a oslovení „you“;
    - stejné zásady jako české: nehodnotí dítě („Not that one, try again“, ne „Wrong“);
    - čísla jsou bez slovních tvarů a příklady stejné jako v češtině.

## Risks / Trade-offs

- **Velký zásah do klienta:** obnova statických popisků se snadno zapomene. Proto test úplnosti balíčků a ruční zkouška přepnutí na každé obrazovce: ostrůvek, album, Nastavení, rozmísťování, souboj a konec partie.
- **Delší anglické texty se nemusí vejít.** Ve zkoušce se projde telefon 667 × 331 v angličtině.
- **Ikony v seznamu hráčů** nemusí být na všech zařízeních. Ověří se ve zkoušce, náhrada je v rozhodnutí 8.
- **Jméno počítače nastavené lokálně** může při novém vytvoření postavy problesknout v češtině. Klient ho nastaví při objevení modelu, takže jde o jeden snímek.

## Odchylky při implementaci

- **Posluchači změny jazyka:** `Texts.onChanged(fn)` vrátí funkci, která posluchače odebere (místo veřejného seznamu `Texts.changed`). `Texts.packs` zpřístupní oba balíčky pro testy.
- **Jméno počítače:** server posílá klíč jména (`ComputerCaptain.KEYS`, např. „kosatka“) v atributu `Captain` místo indexu. Stav stolu (`TableSign.Status.names`) nese tytéž klíče. Do nastavení klientem má postava `DisplayName` „(AI)“.
- **Hledání textů ve světě:** cedulky, postavy počítače a tabule mají značku `CollectionService` (`Config.TAG_SIGN`, `TAG_CAPTAIN`, `TAG_BOARD`), `WorldTexts` je najde přes značky a sleduje atributy.
- **Tabule:** server zapíše řádky sloupců jako JSON v atributu `Rows` (jméno, nebo "" pro neznámý účet, a číslo). Formát čísla (`1 240` / `1,240`) a „Hráč“ / „Player“ doplní klient.
- **Číslo mimo tabulku:** `MathUtils.missingReason(n)` vrátí `{ number, small, big }` (prvočíslo je `small == 1`), větu složí `Texts.whyMissing(reason)`.
- **Výchozí jazyk:** `Language.resolve(choice, robloxLocale, systemLocale)` spojí ruční volbu a `detect`.
- **Okno Nastavení:** se třemi řádky a odpočtem se řádky na telefonu na šířku sníží až na 40 bodů, aby se okno vešlo.
- **AutoLocalize** vypne `WorldTexts` u všech `ScreenGui` a `SurfaceGui` v `PlayerGui` a `Workspace` (i těch, které vzniknou později), server navíc u cedulek a tabule.
