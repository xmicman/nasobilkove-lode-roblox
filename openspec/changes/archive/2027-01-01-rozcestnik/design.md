## Context

- Prostřední ostrůvek: paluba o poloměru 14,2 studu kolem počátku. Místa příchodu (`SpawnSpots`) leží na kružnici o poloměru 9 studů. Start je v (0; 17,8) a žebříček v (−15; 12).
- Střed paluby je volný, jsou tam jen prkna (model `zatoka`). Lávky vedou na západ (Lehký), na sever (Střední) a na východ (Těžký). Směry se počítají z `LobbyLayout.build().islets`.
- `tabule-v-zatoce` zavádí `SignStyle` (barvy, díly tabulí), `SignBoard` (stavba na serveru) a `WorldTexts.levelBoard` (texty na klientovi). Rozcestník je použije.

## Goals / Non-Goals

**Goals:**
- Tři šipky ve stylu tabulí, každá míří ke své lávce a je čitelná od každého místa příchodu.
- Poloha a směry jsou čistá data, která ověří testy bez Robloxu.

**Non-Goals:**
- Hudba, navigační čára, animace šipek.
- Změna tabulí obtížnosti.

## Decisions

- **Poloha uprostřed kružnice příchodu (0; 0).** Každé místo příchodu je od sloupu 9 studů, takže rozcestník vidí každý hned po příchodu.
- **`LobbyLayout.signpost`:** `{ x, z, arrows = { { level, yaw, y } } }`.
  - `yaw` šipky je úhel ze středu k začátku lávky dané obtížnosti (`LobbyLayout.facing`).
  - Výšky šipek jsou 7; 8,7 a 10,4 studu (spodní hrana), v pořadí Lehký, Střední, Těžký. Odstup je větší než výška šipky s lištou, takže se šipky nepřekrývají ani u sloupu.
  - Šipka i s hrotem končí aspoň 1,5 studu před kružnicí míst příchodu (asi 7 studů od sloupu). Nad cestou k lávkám tak nic nevisí. Po první zkoušce ve Studiu byly šipky 9 studů dlouhé a překážely.
- **Díly šipky (`SignStyle.arrowPieces`, sloup `SignStyle.postPieces`):**
  - deska 5,5 × 1,1 studu s rámem a hrotem barvy obtížnosti (čtverec natočený o 45°, tenčí než deska, takže vyčnívá jen trojúhelník za jejím koncem);
  - lišta barvy obtížnosti nahoře;
  - jeden sloup s patkou pro celý rozcestník.
  - Díly jsou ukotvené, bez kolizí kromě sloupu.
- **Nápis:** dva `SurfaceGui` na šipku (Front a Back). Zezadu se tak nápis nečte zrcadlově a hrot míří stále stejně. Text je „Lehký ★“, hvězdy jako `SignBoard.stars`, velikost písma `SIGNS.arrow.textSize` (0,7 studu).
  - Klient šipky najde přes značku `TAG_SIGNPOST` a atribut `Level` a doplní text z `Texts.LEVEL_NAMES`.
  - Celkem rozcestník přidá 3 × 2 = 6 `SurfaceGui` a nejvýš 24 dílů, `MaxDistance` 120 studů.
- **Barvy:** `Config.SIGNS.levelBars` (green, blue, purple), stejné jako lišta tabule obtížnosti.

### Co dostane klient

Jen díly ve Workspace s atributem `Level`. Texty skládá klient, server neposílá žádný text.

### Invarianty

Rozcestník je dekorace zátoky. Pravidla partie, výpočty, pohled klienta ani texty partie se nemění. Nápisy obtížností nehodnotí dítě (U3), jsou to stejné názvy jako na tabulích. Invarianty M1 až M8, F1 až F3 a U1 až U4 změna nezasahuje.

## Risks / Trade-offs

- **Šipka míří od pozorovatele nebo k němu**, a pak je vidět z boku. Od Startu je tak šipka „Střední“ vidět z boku, ale Střední ostrůvek s tabulí je přímo před hráčem. Lehký a Těžký, které nejsou vidět, mají šipky čelem.
- **Glyf ★ v písmu Nunito:** stejné riziko jako u tabulí. Když chybí, nahradí se kresbou jako pohár.
