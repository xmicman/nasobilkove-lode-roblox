# Design

## Context

- **Stany:** `EnvironmentService.buildLobby` klonuje `Assets.stan.<id>` na místo `LobbyLayout.tents`, tedy 89 studů od středu zátoky, naproti lávce. Texty „Lehký stůl“ a „čísla jsou vidět“ dosazuje `WorldTexts.tent` (`TABLE_NAMES`, `TENT_NOTES`).
- **Cedulky:** `TableService.buildSign` staví desku 6 × 1,6 studu na sloupku. Text dosazuje klient podle atributu `SignCode` (`TableSign.code`: free, waiting, computer, busy).
- **Žebříček:** `LeaderboardService.buildBoard` staví desku 12 × 8 studů na `LEADERBOARD_SPOT` (−15, 12) čelem ke středu zátoky. Texty skládá klient z atributů `Rows` a `BoardState`. Start (`Zatoka.Start`) je na (0, 17,8), asi 16 studů od tabule.
- **Nastavení mimo stůl:** `HudLayout.offTable` ho na počítači dává vlevo od místa pro seznam hráčů (`PLAYER_LIST_W = 260`). Roblox ale neumí říct, jestli je seznam otevřený. `StarterGui:GetCoreGuiEnabled(PlayerList)` jen říká, že ho hra povolila.

## Goals / Non-Goals

**Goals:**
- Jedna stavební funkce pro tři druhy tabulí (velká s medailonem, žebříček, malá cedulka).
- Rozměry, barvy a umístění bez Roblox API v `src/shared`, aby šly testovat v Lune.
- Texty jen v balíčcích jazyků, server posílá kódy a čísla.
- Nastavení u pravého okraje a nikdy pod seznamem hráčů.

**Non-Goals:**
- Žádné obrázky nahrané do Robloxu. Ikony jsou z dílů a prvků rozhraní.
- Rozložení ostrůvků, stolů a mol se nemění.

## Decisions

1. **Stavba tabule `SignBoard.build(spec, frame, parent)` na serveru.** Díly:
   - plocha 173a5c, rám kolem z 4 dílů Wood v oranžové, horní lišta jako válec ležící přes celou šířku (zaoblení);
   - žluté rohy (4 malé kostky);
   - modré patky (2 kvádry na zemi) a 2 nohy.

   Velká tabule má navíc medailon: žlutý válec nastojato s tmavým okrajem. Text a ikony jsou v jednom `SurfaceGui` na ploše s `LightInfluence = 0` a `Brightness` 1. Proto se neleskne a v noci má stejnou barvu. Medailon má vlastní malý `SurfaceGui`.
   - *Proč díly a ne model v assets:* tři velikosti a barvy lišty z jednoho kódu. Rozměry jsou testovatelné a styl se mění na jednom místě.
2. **`src/shared/SignStyle.luau`** (bez Roblox API):
   - barvy (plocha, obrys, rám, rohy, patky, lišty: zelená 5fd11f, modrá 1f8fe0, fialová 8b4fd8, žlutá ffc928, šedá 8a93a6);
   - rozměry tří druhů: velká 10 × 6,5, žebříček 12 × 8, cedulka 6,5 × 2 studu;
   - výška nápisu a pravidla `liftFor(kind)`.

   `TableSign.color(code)`: free → zelená, waiting → žlutá, computer a busy → šedá.
3. **Ikony z prvků rozhraní** v `SurfaceGui`:
   - mince jako v `AlbumView` (žlutý kruh s okrajem);
   - hvězdy jako znak ★ v písmu titulků (ve Studiu se ověří, že ho písmo má, jinak 5 otočených rámečků);
   - pohár z rámečků (miska, ouška, noha, podstavec).
4. **Tabule obtížnosti** stojí na místě stanu (`LobbyLayout.tents`, přejmenované na `boards`), čelem k lávce. Model se jmenuje `Tabule<úroveň>` s atributem `Level`. Klient (`WorldTexts`) dosadí `Texts.LEVEL_NAMES[id]` a `× <coins>` z `Config.TABLES`. Výška nápisu je 2,4 studu, aby se dal přečíst z konce lávky u středního ostrůvku (asi 66 studů). Modely `assets/models/stan` se smažou a s nimi `TENT_NOTES`. `TABLE_NAMES` zůstane pro jiná místa.
5. **Cedulka u stolu** se staví přes `SignBoard` (malá, bez medailonu) na stejném místě `LobbyLayout.signs`. Stojí nízko u kraje chodníku (střed 2,6 studu nad palubou, pod očima postavy) a tabule obtížnosti je zvednutá (spodní hrana 5 studů). Z lávky je tak cedulka vždy pod tabulí a obrázky se nepřekrývají, což ověří test promítnutím z výšek oka 4,5 až 20 studů. Patky se vejdou na kraj chodníku mezi stoly a nesahají na cesty k židlím, což ověří test v `tests/lobby.luau` proti `seatPaths`. Server nastaví barvu lišty podle `TableSign.color` při každé změně `SignCode`.
6. **Žebříček** stojí na `LEADERBOARD_SPOT` jako dosud, ale čelem ke `Zatoka.Start`. Dole je zelený řádek `Vlastni`, kam klient sám píše `Texts.boardMine(wins, coins)` ze svých `leaderstats`. Server do řádku nic neposílá a hráč vidí jen svá čísla. Ručně postavený `Zebricek` dostane řádek jen tehdy, když v něm je TextLabel `Vlastni`.
7. **Nastavení v řádku lišty Robloxu.** Na počítači a tabletu je Nastavení 44 × 44 bodů vpravo v liště Robloxu, svisle uprostřed jejích 58 bodů, s pravým okrajem `GuiService.TopbarInset.Max.X − 16`. Seznam hráčů začíná pod lištou, takže se nikdy nepřekryjí a není potřeba zjišťovat, jestli je otevřený. Totéž místo platí u stolu. Na telefonu se nic nemění.
   - *Zamítnuto:* odsunutí jen při otevřeném seznamu. Roblox stav seznamu nehlásí.
   - *Zamítnuto:* odsunutí vždy, jak je to teď. Uživatel vidí tlačítko uprostřed.
   - Odejít zůstává pod lištou vlevo, protože vlevo v liště jsou tlačítka Robloxu.
8. **Výkon na telefonu:** všechny tabule dohromady nejvýš 200 dílů a 24 `SurfaceGui` (10 tabulí, cedulky oboustranné). Díly jsou ukotvené, bez kolizí kromě patek a bez stínu. `SurfaceGui` cedulek mají `MaxDistance` 120 studů. Tabule nemají animace ani smyčky.

## Risks / Trade-offs

- **Písmo nemusí mít ★.** Ověří se v Studiu, náhradou jsou rámečky.
- **Lišta Robloxu se může změnit** a vpravo v ní se může objevit tlačítko. Proto se okraj bere z `TopbarInset`, ne napevno.
- **Mění se požadavek ze změny `viditelne-odejit`, která ještě není archivovaná.** Tahle změna se musí archivovat až po ní. Jinak archiv odmítne delta pro „Umístění Odejít a Nastavení“.
- **Čitelnost ze 66 studů na telefonu** je hraniční (asi 8 bodů výšky písma na šířku). Měří se na počítači, na telefonu stačí, že je tabule z dálky poznat podle barvy a hvězd.
