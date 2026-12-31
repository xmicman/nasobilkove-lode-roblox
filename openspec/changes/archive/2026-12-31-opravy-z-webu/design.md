# Design

## Context
- **Chat:** `TextChatService` má `ChatVersion = TextChatService`, výchozí kanály a zapnuté okno chatu i pole pro psaní. Okno leží v levém horním rohu, kde jsou tlačítka Odejít a Album.
- **Písmo:**
  - `Enum.Font.FredokaOne` je v `AlbumView`, `BoardFlat`, `MatchPanel`, `SeaSurface`, `ShotFx`, `EndBanner` a `LeaderboardService`.
  - Ve Studiu FredokaOne kreslí ř, ě, ů, č, Č, Ř a Ť náhradním tenkým písmem.
  - Gotham (dnes Montserrat), Builder Sans, Montserrat a Nunito mají všechna česká písmena.
- **Efekty:**
  - `ShotFx` (jiskry) a `Board3D` (plameny, kouř) berou textury z `rbxasset://textures/particles/…`.
  - Čtyři zvuky v `Config.SOUNDS` jsou z `rbxasset://sounds/…`.
  - Jsou to soubory nainstalované aplikace. V aplikaci Studio jsou vidět, webová verze je nejspíš nemá.
  - Úlomky výbuchu jsou obyčejné díly, ty by vidět být měly. Na webu se mají ověřit.
- **Prázdný stůl:**
  - Model `GameTable` má dvě krémové desky 6,6 × 6,6 (`Dil12` a `Dil133`).
  - Moře na nich kreslí jen `Board3D` přes `SeaSurface`, a to jen hráči, který u stolu sedí.
  - Obtížnost je v atributu `Level` modelu stolu (`TableService.level`, výchozí 1).

## Goals / Non-Goals
**Goals:**
- Žádný chat na žádném zařízení.
- Jedno písmo nadpisů, které umí česky.
- Efekty a zvuky jen z obsahu na Robloxu.
- Stoly bez bílých ploch.

**Non-Goals:**
- Sledování cizí partie (prázdné moře neukazuje nic ze stavu hry).
- Nové efekty, nové zvuky.

## Decisions

**Chat vypnout v projektu, ne skriptem.**
- `default.project.json` nastaví `TextChatService`:
  - `CreateDefaultTextChannels = false`, `CreateDefaultCommands = false`;
  - `ChatWindowConfiguration.Enabled = false`;
  - `ChatInputBarConfiguration.Enabled = false`;
  - `BubbleChatConfiguration.Enabled = false`.
- Bez výchozích kanálů nejde poslat zprávu ani klávesou `/`.
- Pro jistotu klient ještě zavolá `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)`.
- *Alternativa:* vypnout jen okno skriptem. Kanály by zůstaly a zpráva by šla poslat.
- Při publikování (`publikovani`) se v Creator Hubu ještě vypne komunikace. To do této změny nepatří.

**Písmo Nunito Heavy pro nadpisy.**
- Je zaoblené jako FredokaOne a ve Studiu kreslí všechna česká písmena.
- V `Config` bude `FONT_TITLE = { family = "rbxasset://fonts/families/Nunito.json", weight = "Heavy" }`. Jsou to jen řetězce, takže `src/shared` zůstane bez Roblox API.
- Klient i server si z toho postaví `Font.new(family, Enum.FontWeight[weight])` a nastaví `FontFace` místo `Font`.
- Písma rodiny `rbxasset://fonts/families/` stahuje Roblox ze svého obsahu, ne z aplikace. Na webu se to ještě ověří.
- *Alternativa:* Montserrat Heavy. Je hranatější a stejné jako běžný text, nadpisy by se od textu nelišily.

**Efekty z nahraného obsahu.**
- `Config.PARTICLES = { fire, smoke, sparks }` s `rbxassetid://…`.
- Zvuky `splash` a `boom` dostanou `rbxassetid://…`.
- Obsah vybereme z Creator Store, nahraný účtem Roblox, zdarma, a se stejným vzhledem jako dnešní textury. Najde se přes `search_asset` v Studio MCP a před použitím se ověří ve Studiu.
- Když vhodný není, nahrajeme dnešní textury jako vlastní obrázky (vyžaduje nahrání na účet tvůrce).
- `rbxasset://` pak ve zdrojích nesmí být. Test v Lune to hlídá.

**Plameny a kouř po dávkách.**
- Na webu (beta) je vidět jednorázové `Emit` (jiskry výbuchu), trvalé vypouštění (`Rate`) ne. Zjištěno při zkoušce ve webové verzi.
- Plameny a kouř mají `Rate = 0` a smyčka každých `Config.PARTICLE_PULSE` (0,1 s) vypustí dávku podle dřívějšího počtu za sekundu (plameny 22, kouř 18).
- Smyčka skončí, když emitor zmizí nebo se vypne. V aplikaci vypadají stejně.

**Prázdné moře z klienta.**
- Nový klientský modul `IdleSea` najde ve `Workspace` stoly, tedy modely se `Zidle1/Seat1` a `Zidle2/Seat2`.
- Na každém stole vytvoří dvě `SeaSurface` v podobě `SeaTheme.forLevel(level, zvolená barva)`. Nedá na ně žádné značky.
- Když hráč usedne, `IdleSea` u jeho stolu moře skryje a ukáže je zase po odchodu.
- Hráč na serveru nic nového nedostává. Prázdné moře je jen ozdoba a neví nic o partii, takže zásada „klient nikdy nevidí polohu lodí“ platí dál.
- Vlastní barvu hráč vidí i na prázdných stolech. Je to jeho obrazovka, nikdo jiný ji nevidí.
- *Alternativa:* obarvit krémové desky modře na serveru. Nebyla by vidět mřížka a čísla a nesedělo by to s podobou stolu.

## Risks / Trade-offs
- **Webovou verzi nelze vyzkoušet ve Studiu.** Vyzkouší se přes claude-in-chrome. Spouští jen publikovanou verzi, takže je potřeba Publish (hra zůstane soukromá).
- **Obsah z Creator Store** může autor odebrat. Proto jen obsah nahraný účtem Roblox, nebo vlastní nahraný.
- **Nunito na webu:** kdyby ani tam nekreslilo česká písmena, rodina písma se změní jen v `Config`.

## Migration Plan
Žádná data se nemění. Po publikování stačí nové servery.
