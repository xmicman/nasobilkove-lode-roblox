# Proposal

## Why

Stany obtížností a cedulky „Volno“ působí, jako by byly z jiné hry, a nápis „čísla jsou vidět“ hráči nic neřekne. Hráči Robloxu jsou zvyklí na velké tabule s barevným rámem a ikonou. Tlačítko Nastavení je navíc mimo stůl skoro uprostřed obrazovky, i když seznam hráčů vidět není.

## What Changes

- **Jeden styl tabulí** pro celou zátoku, z jedné stavební funkce na serveru:
  - teplý oranžový dřevěný rám, zaoblená horní lišta, žluté rohy a modré patky na zemi;
  - tmavě modrá plocha 173a5c, bílé tučné písmo s obrysem 14182a (barvy a písmo jako `UiTheme`);
  - nahoře uprostřed kulatý žlutý medailon s ikonou;
  - text svítí stejně ve dne i v noci a neleskne se.
- **Tabule obtížnosti místo stanu**, na jeho místě naproti lávce a čelem k ní:
  - velký nápis „Lehký“, „Střední“, „Těžký“, pod ním ikona mince a „× 1“, „× 2“, „× 3“;
  - v medailonu 1, 2 nebo 3 hvězdy, horní lišta zelená, modrá a fialová;
  - nápis „čísla jsou vidět“ zmizí;
  - čitelná už ze středního ostrůvku.
- **Žebříček** ve stejném stylu s pohárem v medailonu, čelem k místu, kde se hráč objeví. Dole je zelený řádek s výsledkem hráče, který se dívá (jeho výhry a mince).
- **Cedulky u stolů** jako menší tabulka bez medailonu. Barva podle stavu: „Volno“ zelená, „Čeká hráč. Přisedni si!“ žlutá, „Hraje se“ a „Hraje s počítačem“ šedá. Stav je poznat i z textu.
- **Nastavení mimo stůl** (oprava `viditelne-odejit`): vpravo nahoře u pravého okraje. Na počítači je v řádku lišty Robloxu vpravo, takže seznam hráčů, který začíná pod lištou, nikdy nepřekryje. Stejné místo platí i u stolu.
- Nápisy skládá klient z `Texts` podle kódů a čísel od serveru, v modelech nejsou napevno.
- **BREAKING (assets):** modely `assets/models/stan` se smažou, tabule se staví z kódu.

## Capabilities

### New Capabilities

Žádné.

### Modified Capabilities

- `lobby`: tabule obtížnosti místo stanu, nový vzhled cedulky u stolu.
- `prostredi`: společný styl tabulí v zátoce a jejich čitelnost ve dne i v noci.
- `zebricek`: vzhled tabule, natočení k místu startu a řádek s výsledkem hráče.
- `hraci-stul`: místo tlačítka Nastavení na počítači (lišta Robloxu vpravo).

## Impact

- **Nový kód:** `src/server/SignBoard.luau` (stavba tabule), `src/shared/SignStyle.luau` (rozměry a barvy bez Roblox API, testovatelné).
- **Upravené:**
  - `src/server/EnvironmentService.luau` (tabule místo stanu), `src/shared/LobbyLayout.luau` (místo tabule a výška);
  - `src/server/TableService.luau` (`buildSign`), `src/shared/TableSign.luau` (barva podle kódu);
  - `src/server/LeaderboardService.luau` (vzhled, natočení), `src/client/WorldTexts.luau` (texty tabulí, řádek hráče);
  - `src/client/HudLayout.luau`, `src/client/AlbumView.luau`, `src/client/BoardFlat.luau` (Nastavení v liště);
  - `src/shared/Config.luau`, `src/client/lang/cs.luau` a `en.luau`.
- **Smazané:** `assets/models/stan/` (soubory v repozitáři, ne ručně postavené věci ve `Workspace`).
- **Testy:** `tests/lobby.luau`, `tests/hud.luau`, `tests/scenare.json`.
- **Závislost:** staví na nearchivované změně `viditelne-odejit` (`HudLayout`). Archivovat se má až po ní.
