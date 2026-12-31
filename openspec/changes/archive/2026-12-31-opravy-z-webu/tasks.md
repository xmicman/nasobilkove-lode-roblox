# Tasks

## 1. Chat a písmo
- [x] 1.1 `default.project.json`: `TextChatService` bez výchozích kanálů a příkazů, okno chatu, pole pro psaní i bubliny vypnuté. Klient navíc vypne `CoreGuiType.Chat`. `rojo build` projde.
- [x] 1.2 `Config.FONT_TITLE` (Nunito, Heavy). Všechna místa s `Enum.Font.FredokaOne` přejdou na `FontFace` z `Config`:
  - `AlbumView`, `BoardFlat`, `MatchPanel`, `SeaSurface`;
  - `ShotFx`, `EndBanner`, `LeaderboardService`.

  Test v Lune: ve `src` není `FredokaOne`.

## 2. Efekty
- [x] 2.1 Textury ohně, kouře a jisker a zvuky šplouchnutí a výbuchu: v Creator Store nejsou od účtu Roblox, proto nahrané kopie dnešních souborů (`assets/fx`). Ověřené ve Studiu.
- [x] 2.2 `Config.PARTICLES` a nová id v `Config.SOUNDS`. `Board3D` a `ShotFx` berou textury z `Config`. Test v Lune: ve `src` není `rbxasset://` a každá textura v `Config.PARTICLES` je `rbxassetid://` s číslem.

- [x] 2.3 Plameny a kouř v `Board3D` po dávkách (`Emit` každých `Config.PARTICLE_PULSE`), protože webová verze trvalé vypouštění nekreslí.

## 3. Prázdné moře
- [x] 3.1 `src/client/IdleSea.luau`:
  - prázdné moře na obou deskách každého stolu podle `Level` a zvolené barvy;
  - skrýt u stolu, kde hráč sedí, a ukázat po odchodu;
  - změna barvy v albu se projeví i na prázdných stolech.

  Napojit v `Main.client`. `rojo build` projde.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 4.2 Studio:
  - bez okna chatu, `/` nic neotevře;
  - Odejít a Album jdou stisknout;
  - Vystřelit, Náhodně, Zůstat, Čtverec, políčko a tabule „Žebříček“ v jednom písmu;
  - prázdný stůl s mořem a po usednutí a odchodu zase;
  - výbuch, plameny a kouř po zásahu;
  - ve 2 Players druhý hráč vidí u hrajícího stolu jen prázdné moře.
- [x] 4.3 Device Simulator 667 × 375 na šířku i na výšku: tlačítka v rozích jdou stisknout, nadpisy se vejdou.
- [x] 4.4 Po Publish (hra zůstane soukromá) webová verze přes claude-in-chrome: česká písmena, výbuch a plameny po zásahu, zvuky, bez chatu.
