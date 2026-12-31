# Design

## Context

- **Barvy:** 96 výskytů `Color3` v 10 modulech klienta. Rozhraní tvoří `MatchPanel`, `BoardFlat`, `SettingsView`, `AlbumView`, `EndBanner` a `BadgeView`. Moře, lodě a efekty tvoří `SeaSurface`, `Board3D`, `ShotFx` a `EnvironmentController`.
- **Tlačítka** jsou dnes `TextButton` s plnou barvou a textem přímo v sobě (`makeButton`, `button`). `setEnabled` ztlumí výplň a nastaví text bílý.
- **Písmo:** `Config.FONT_TITLE` = Nunito Heavy. Požadavek `rozhrani` „Česká písmena“ chce zaoblené písmo, viz úprava ve specifikaci.
- **Vzor `docs/vzor-roblox-styl.png`** (1800 × 900):
  - okna „Souboj“ a „Nastavení“ s velkým bílým nadpisem s obrysem, který přečnívá přes horní okraj;
  - obsah je v tmavších zaoblených skupinách;
  - tlačítka mají přechod, tmavší spodní lem, tlustý tmavý obrys a světlou linku nahoře;
  - vybraná volba má svou barvu (zelená nebo modrá) a bílý rámeček s mezerou kolem tlačítka, nevybraná je šedá;
  - Náhodně je šedé s bílým textem, otočení lodě modré;
  - veškerý text, i malý, je bílý nebo žlutý s tmavým obrysem.

## Goals / Non-Goals

**Goals:**
- jeden modul se vzhledem;
- tlačítka a okna ve stylu Robloxu;
- čitelnost na telefonu;
- automatická kontrola, že barvy jinde nejsou.

**Non-Goals:**
- změna chování, textů nebo rozložení (kromě ikon mimo stůl);
- vzhled moře, lodí, efektů, 3D stolu a textů ve světě.

## Decisions

1. **`src/client/UiTheme.luau`:**
   - barvy:
     - `UiTheme.COLORS`: `outline = 14182a`, `text = ffffff`, `muted = a9afbd`, `group = ffd84a`;
     - okna `2f6491 → 173a5c`;
   - druhy tlačítek `UiTheme.KINDS` s dvojicí barev nahoře → dole:
     - `main`: `a4ec4e → 5fc52e`;
     - `helper`: `6cc4ff → 2f8fe0`;
     - `exit`: `f2675f → c93a3a`;
     - `idle`: `727a8c → 4a5164`;
     - `off`: `5a6070 → 434857`;
     - `coin`: `ffd84a → f5a51d`;
   - písma `UiTheme.FONT` a `UiTheme.FONT_TEXT` se záložním písmem (rozhodnutí 2);
   - funkce:
     - `button(parent, name, text, kind)`, `setText(b, text)`, `setKind(b, kind)`, `setEnabled(b, on)`, `setSelected(b, on)`;
     - `label(parent, name, size)`, `window(parent, name, title)`, `groupLabel(parent, text)`;
   - žádné Roblox API mimo instance rozhraní, ale je v `src/client`, protože tvoří instance.
2. **Písmo Montserrat:**
   - `Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)`, tedy nejtučnější řez, který Roblox u Montserratu nabízí;
   - při zkoušce se ve Studiu a ve webové verzi zobrazí „ěščřžůťďň ĚŠČŘŽŮŤĎŇ“;
   - když něco chybí, `Config.FONT_UI` se přepne na `FONT_TITLE` jedním řádkem;
   - laditelné jméno písma je v `Config.FONT_UI` (`{ family, weight }`), `UiTheme` ho jen čte.
3. **Stavba tlačítka:**
   - `TextButton` s `Text = ""`, `AutoButtonColor = false`, `UIGradient` (rotace 90°) a `UICorner`;
   - vnější `UIStroke` (`ApplyStrokeMode = Border`, `outline`, 2–3 body podle výšky);
   - vnitřní linka je `Frame` „Linka“ o kousek menší, průhledná, s vlastním `UICorner` a bílým `UIStroke` 1 bod s průhledností 0,6;
   - spodní lem: gradient má tři body, posledních 12 % výšky je o 20 % tmavší dolní barva, jako ve vzoru;
   - text je v dítěti `TextLabel` „Popisek“ bez gradientu, takže ho přechod neobarví;
   - stisk: `UIScale` na `Config.PRESS_SCALE = 0.94` při `InputBegan` a zpět při `InputEnded`, bez tweenu, aby to fungovalo i s méně efekty;
   - neaktivní tlačítko: druh `off`, text `muted`, bez reakce na stisk;
   - vybrané: rámeček `Frame` „Vyber“ o 6 bodů větší než tlačítko, průhledný, s bílým `UIStroke` 3 body. Mezi ním a tlačítkem je mezera jako ve vzoru. Vybraná volba má svůj druh (`main` nebo `helper`), nevybraná `idle`.
4. **Obrys písma podle velikosti:**
   - `UIStroke` u textu se neškáluje s `TextScaled`;
   - `UiTheme.label` při změně `TextBounds` nastaví tloušťku na `clamp(round(TextBounds.Y × 0,08), 1, 3)`;
   - pod 14 bodů je obrys 1 bod a průhlednost 0,2, aby se háčky nesmazaly.
5. **Okno:**
   - `Frame` s přechodem `window` a obrysem `outline` 3 body, zaoblení 16;
   - nadpis je velký bílý `TextLabel` s tlustým obrysem bez podkladu, svisle na středu horního okraje okna, takže přečnívá ven;
   - obsah okna je ve skupinách: `Frame` o barvu tmavší (`section = 17304f`, průhlednost 0,15), zaoblení 12, se žlutým názvem nahoře;
   - názvy skupin (`Efekty`, `Zobrazení`, `Objevy`) jsou žluté `group`;
   - nadpis přes okraj má okno Nastavení; album má místo nadpisu záložky a konec partie velký výsledek, obě okna mají přechod a obrys;
   - stejný styl mají detail karty, otázka na odchod a otázka na nákup barvy.
6. **Mapování dnešních tlačítek na druhy:**
   - `main`: Hotovo, Vystřelit, Start, Hrát znovu;
   - `helper`: Moje moře, směr lodě, klávesy čísel, vybraná záložka alba, vybraná volba Zobrazení;
   - `idle`: Náhodně (šedé s bílým textem jako ve vzoru), Začít znovu, Vzít loď zpátky, Smazat, nevybraná záložka alba, nevybraný příklad;
   - `coin` s bílým rámečkem: příklad, který svítí;
   - `exit`: Odejít, Zavřít a křížky;
   - `idle`: nevybrané volby v Nastavení;
   - vybraná volba Efekty: `main` s bílým rámečkem;
   - `coin`: pilulka s mincemi a cena barvy moře.
7. **Ikony mimo stůl:**
   - Album a Nastavení jsou čtverce 64 × 64 (na telefonu 52) s kreslenou ikonou (kniha z obdélníků, ozubené kolo už existuje) a popiskem pod nimi;
   - ikony jsou u sebe, pilulka s mincemi je za nimi (přání z 31. 12. 2026);
   - u stolu zůstává Nastavení jako dnes, tlačítko vedle Odejít.
8. **Kontrola barev (`tests/theme.luau`):**
   - Lune projde soubory v `src/client` a v jiných než `UiTheme`, `SeaSurface`, `Board3D`, `ShotFx`, `EnvironmentController`, `BadgeView`, `BoardFlat` a `ShipIcon` (barvy lodě) hledá `Color3.`;
   - barvy moře ze `SeaTheme` v náhledu barvy v albu se převádějí přes `UiTheme.hex`;
   - `BoardFlat` smí mít jen barvy moře a lodí a jeho UI barvy se přesunou;
   - test vypíše soubor a řádek každého nálezu;
   - zároveň ověří, že všech 6 druhů tlačítek má dvě barvy.

## Risks / Trade-offs

- **Zásah do všech pohledů.** Cesty k instancím pro zkoušky ve Studiu se změní (text je v `Popisek`). Chování se nemění, testy logiky zůstávají.
- **Montserrat nemusí mít Heavy ve webové verzi.** Ověří se, záloha je jeden řádek v `Config`.
- **Obrys na malém písmu** může slít háčky. Proto pravidlo pro písmo pod 14 bodů a zkouška na telefonu 667 × 331.
- **Ze vzoru se nepřebírá to, co by měnilo rozložení nebo texty** (ikona u Odejít, Nastavení bez popisku, dvojtečky, podnadpis na Vystřelit). Kdyby to bylo žádoucí, bude to samostatná změna.
