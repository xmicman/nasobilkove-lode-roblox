# Proposal

## Why

Krémové plochy a tmavý text nepůsobí jako Roblox, na který jsou děti zvyklé. Hry v Robloxu mají tučné bílé písmo s obrysem, barevná tlačítka s přechodem a tmavě modrá okna. Vzorem je `docs/vzor-roblox-styl.png` (styl, ne přesné rozložení).

Barvy jsou dnes opsané v deseti modulech klienta (například `DEEP`, `SLAB` a `INK` zvlášť v `MatchPanel`, `BoardFlat`, `AlbumView` a `SettingsView`), takže jednotný vzhled nejde udržet.

## What Changes

- **`UiTheme`:** nový modul klienta, jediné místo pro barvy, písma a obrysy rozhraní. Ostatní moduly klienta nemají vlastní barvy UI, výjimkou jsou moře, lodě, efekty a odznaky.
- **Písmo:**
  - Montserrat v nejtučnějším řezu, bílé s obrysem `14182a`;
  - když řez nebo česká písmena chybí ve Studiu nebo ve webové verzi, zůstane `Config.FONT_TITLE` (Nunito Heavy).
- **Tlačítko:**
  - svislý přechod, tmavý vnější obrys, světlá vnitřní linka a zaoblení;
  - při stisku se lehce zmenší;
  - barvy podle druhu:
    - hlavní akce `a4ec4e → 5fc52e`;
    - pomocná `6cc4ff → 2f8fe0`;
    - odejít a zavřít `f2675f → c93a3a`;
    - nevybráno `727a8c → 4a5164`;
    - neaktivní `5a6070 → 434857` s textem `a9afbd`;
    - mince a odměny `ffd84a → f5a51d`.
- **Vybraná volba** má bílý rámeček, aby nezáleželo jen na barvě.
- **Okna** mají přechod `2f6491 → 173a5c`, obrys `14182a`, velký nadpis přes horní okraj a názvy skupin žlutě `ffd84a`. Obsah okna je ve tmavších zaoblených skupinách jako ve vzoru.
- **Mimo stůl** jsou Album a Nastavení velké ikony s popiskem pod nimi.
- **Beze změny:**
  - barvy moře a zásahů (`SeaTheme`);
  - chování, texty a rozložení;
  - dotyková plocha aspoň 44 × 44 bodů.
- **Rozpor se specifikací:** `rozhrani` „Česká písmena“ říká, že nadpisy a tlačítka „MUST zůstat zaoblené“. Montserrat zaoblený není. Požadavek se upraví na „silné písmo s obrysem“.
- **Ze vzoru se nepřebírá** (mění rozložení nebo texty):
  - ikona u Odejít;
  - Nastavení u stolu jen jako ozubené kolo bez popisku;
  - dvojtečky za názvy skupin;
  - podnadpis „zasáhne 4 pole“ na Vystřelit;
  - světle modrá políčka moře.
- **Mimo rozsah:** tabule se žebříčkem, cedulky a stany ve světě (staví je server, mají vlastní styl), plocha moře a 3D stůl.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `rozhrani`:
  - „Česká písmena“: silné písmo s obrysem místo zaobleného, záložní písmo;
  - nový požadavek „Vzhled ve stylu Robloxu“.
- `hraci-stul`: „Tlačítko a okno Nastavení“, mimo stůl velká ikona s popiskem.

## Impact

- **Klient:**
  - nový `src/client/UiTheme.luau`;
  - úprava `MatchPanel`, `BoardFlat`, `SettingsView`, `AlbumView`, `ColorShop` (přes `AlbumView`), `EndBanner`, `BadgeView` (jen rámeček) a `Main.client` (ikony mimo stůl).
- **Konfigurace:** `src/shared/Config.luau` (`FONT_UI`, `PRESS_SCALE`).
- **Testy:** nový `tests/theme.luau`. Ověří, že mimo `UiTheme` a povolené moduly (moře, lodě, efekty, odznaky) není v `src/client` žádné `Color3`.
- **Zkoušky ve Studiu:** cesty k textům tlačítek se změní (text je v dítěti `Popisek`).
