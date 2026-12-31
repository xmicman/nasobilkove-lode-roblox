# Design

## Context

- **`BoardFlat._layout`:**
  - počítač (i tablet, protože `Config.PHONE_SHORT_SIDE = 500`): Odejít 150 × 50 vlevo nahoře pod lištou (`top + 8`), hned za ním místo pro Nastavení 170 × 50;
  - telefon: `_placeBottomRow` dá Odejít (nejvýš 120 bodů) a Nastavení vedle sebe do řádku 44 bodů dole pod panelem (na šířku v pravém sloupci, na výšku přes šířku). Panel nad řádkem končí o `leaveH + pad` výš.
- **`SettingsView`:** jedno tlačítko „Nastaveni“ (druh `helper`, ozubené kolo a popisek), které se vkládá do místa v `BoardFlat` nebo `AlbumView` (`setSlot`). Mimo stůl je ikona s popiskem vedle Alba (`AlbumView._layoutTop`).
- **`MatchPanel`:** v klidu tlačítko start (`START_HEIGHT = 56`), po konci tlačítko again přes celou šířku akcí. `MatchMessages.buttons` je stejný seznam pro testy a simulaci.
- **`UiTheme.KINDS.idle`** je už 727a8c → 4a5164.
- **Chat** se vypíná přes `StarterGui:SetCoreGuiEnabled` v `pcall` (Main.client). Seznam hráčů zatím zapnutý pořád.

## Goals / Non-Goals

**Goals:**
- Odejít výrazné a jinde než Nastavení, Nastavení jako zavedená ikona;
- pravidla rozložení ověřitelná v Lune pro všech 5 velikostí ze zadání.

**Non-Goals:**
- změna otázky na odchod, okna Nastavení a jeho voleb;
- změna hranice telefon/počítač (`PHONE_SHORT_SIDE`);
- jiné rozložení mřížky a panelu, než vyžaduje přesun řádku.

## Decisions

1. **`HudLayout.place(input) -> { leave: Rect?, settings: Rect, rowTop: number }`** v `src/client/HudLayout.luau`, bez Roblox API:
   - vstup: šířka, výška, horní lišta (`top`), telefon, u stolu, Odejít v rohu (rozmísťování a souboj), u telefonu i obdélník pravého sloupce nebo mřížky;
   - **počítač a tablet:** Odejít 170 × 56 vlevo nahoře na `top + 8`, Nastavení 56 × 56 vpravo nahoře na `top + 8`;
   - **telefon na šířku:** řádek 44 bodů nahoře v pravém sloupci, Odejít vlevo (nejvýš 140), Nastavení 44 × 44 vpravo. Panel začíná pod řádkem a končí dole, takže má stejnou výšku jako dnes;
   - **telefon na výšku:** řádek 44 bodů nahoře přes šířku, mřížka pod ním. Mřížka má stejnou velikost jako dnes, panel končí dole;
   - **mimo stůl:** Nastavení vpravo nahoře pod lištou, na počítači vlevo od seznamu hráčů (`PLAYER_LIST_W`, šířka seznamu změřená ve Studiu), na telefonu u pravého okraje;
   - `BoardFlat`, `SettingsView` a `AlbumView` jen přebírají obdélníky. Pravidla zadání se testují nad výsledkem.
2. **Pravidla v testu** (sekce `hud` v `tests/scenare.json`, obrazovky 667 × 331, 331 × 667, 1024 × 768, 768 × 1024, 1280 × 720, u stolu i mimo něj, s Odejít v rohu i bez):
   - obě tlačítka aspoň 44 × 44 a celá na obrazovce pod lištou;
   - mezi Odejít a Nastavením aspoň 88 bodů;
   - žádné do dolních rohů (dolní třetina výšky a krajní čtvrtina šířky);
   - na telefonu se nepřekrývají s mřížkou ani panelem a mřížka má stejnou stranu jako dnes.
3. **Nastavení:** `SettingsView` dostane vlastní ScreenGui místo vkládání do cizích míst (`setSlot` zmizí). Druh `idle`, kolo přes 62 % plochy, bez popisku. Jméno „Nastaveni“ zůstává, testy a `TextService` se ho týkají jen přes nadpis okna.
4. **Odejít:** `UiTheme.exitIcon(parent)` nakreslí z rámečků dveře a šipku ven, nápis vpravo od ikony. Stejná ikona je u Odejít v rohu i v akcích.
5. **Odejít u hlavních akcí:** `MatchPanel` dostane tlačítko `LeaveAction` v řádku se start/again: Odejít třetina šířky vlevo, hlavní akce dvě třetiny vpravo (u palce), obě `START_HEIGHT`. `MatchMessages.buttons` přidá `{ name = "leave" }` v klidu a po konci partie. `BoardFlat.leave` je v té době schované. Klepnutí volá stejné `leaveSeat` bez otázky.
6. **Seznam hráčů:** `Main.client` při usednutí `SetCoreGuiEnabled(PlayerList, false)`, při odchodu od stolu zpět `true`, obojí v `pcall`. Zapnutý zůstane i po chybě, nikdy se nevypne mimo stůl.

## Risks / Trade-offs

- **Šířka seznamu hráčů** není v API. `PLAYER_LIST_W` se změří ve Studiu na počítači a zapíše s poznámkou. Kdyby se seznam rozšířil, posune se Nastavení pod něj.
- **Nastavení bez nápisu** je méně popsané. Ozubené kolo je ale v Robloxu zavedené a název je v nadpisu okna.
- **Odejít a hlavní akce v jednom řádku:** delší anglický text „Play with computer“ ve dvou třetinách šířky. Písmo se zmenší jako jinde (`UiTheme.caption`), na telefonu na výšku se ověří.

## Odchylky při implementaci

- **Nastavení dál ve slotu:** tlačítko se pořád vkládá do místa v `BoardFlat` a `AlbumView` (`setSlot` bez parametru ikony), obě místa ale počítá `HudLayout`. Vlastní ScreenGui nebyl potřeba.
- **`HudLayout.phone`** počítá na telefonu i mřížku a panel, takže test hlídá i stejnou velikost mřížky a překryv s panelem.
- **Šířka seznamu hráčů** se ve Studiu změřit nedá, snímek obrazovky prvky Robloxu nezachytí. `PLAYER_LIST_W = 260` je odhad, ověří se na zkoušce.
- **Odejít v rohu bez stavu partie:** dokud nepřijde první stav, zůstane Odejít v rohu, aby šlo odejít vždy.
- **Seznam hráčů** se skrývá a vrací s opakováním jako vypnutí chatu, protože CoreGui nemusí být hned připravené.
- **Nastavení u stolu v rohu:** podle zkoušky ve Studiu působilo Nastavení vlevo od skrytého seznamu hráčů jako posunuté. U stolu je proto v pravém horním rohu, mimo stůl ve stejné výšce vlevo od seznamu.
