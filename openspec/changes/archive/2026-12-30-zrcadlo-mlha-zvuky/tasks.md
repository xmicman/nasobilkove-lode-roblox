# Tasks

## 1. Časy a plán zvuků
- [x] 1.1 `Config`: přidat:
  - `DIAGONAL_FLASH` 0,3 a `FOG_CLEAR` 1,2;
  - `SOUND_MAX_SAME` 2;
  - `SOUNDS` s klíči `launch`, `launch_big`, `splash`, `splash_big`, `boom`, `boom_big`, `sink`, `fanfare`, `tap`, `nope`, `horn`, `win`, `lose` (id a `PlaybackSpeed`). Šplouchnutí a výbuch dostanou zástupné `rbxasset://sounds/…`, ostatní prázdné id.
  
  `lune run tests/run` projde.
- [x] 1.2 `ShotTimeline.sounds(shot, reduced)` s testy v `tests/run.luau` nad částí `efekty` v `tests/scenare.json`:
  - zvuky 24 s lodí na [4,6] podle scénáře;
  - `reduced`: bez odpalu, vše v 0 s;
  - potopení při posledním dopadu.
  
  Testy projdou.
- [x] 1.3 `src/shared/SoundPlan.luau` (`allow`) s testem „třetí stejný se přeskočí“. Zvuky čísel 24, 28 a 49 přidat i do `tests/scenare.json` (nová část `efekty`) a načíst v testech. Testy projdou.

## 2. Klient: zvuky, záblesk, mlha
- [x] 2.1 `SoundFx`: šablony z `Config.SOUNDS`, prázdné id se přeskočí, limit přes `SoundPlan.allow`, `setEnabled` a úklid. `rojo build` projde.
- [x] 2.2 `ShotFx`: záblesk políčka na úhlopříčce rušený v `cancel` (čára zrcadla po zkoušce vypuštěna). `rojo build` projde.
- [x] 2.3 `Board3D.setFog("on" | "clear" | "off")` s kopiemi `Assets.mlha` nad mořem soupeře, rozestoupení do stran za 1,2 s a úklid v `destroy`. `rojo build` projde.

## 3. Main a přepínače
- [x] 3.1 `Texts` a `tests/texts.luau`: popisky přepínačů Zvuk a Efekty. `BoardFlat`: dvě tlačítka s callbacky `onSound` a `onEffects`, na počítači za štítkem obtížnosti, na telefonu vedle přepínače pohledu. Testy a `rojo build` projdou.
- [x] 3.2 `Main.client`:
  - proměnné `soundOn` a `fewerEffects`, které přežijí odchod od stolu;
  - plán zvuků v `startEffect` se stejnou generací efektu;
  - ťuknutí při míření a pokládání, tón u neplatného výstřelu, houkačka u `start`, znělka podle `won`;
  - mlha podle fáze;
  - režim „méně efektů“: žádné `fx:play`, otřes ani mlha, hned celý výsledek a zpráva, kamera dál drží `CAMERA_HOLD`.
  
  `rojo build` projde.
- [x] 3.3 `EndBanner`: velký nápis výsledku s počtem výstřelů nahoře uprostřed, konfety při výhře (`Config.CONFETTI_SECONDS` 3), při méně efektech bez animace. `Main.client` ho ukáže po konci efektu posledního výstřelu a schová při jiné fázi a při odchodu. `rojo build` projde.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [x] 4.2 Studio, počítač, Efekty „všechny“:
  - 24: žádná čára přes mřížku;
  - 36: záblesk [6,6];
  - mlha při rozmísťování, rozestoupí se po Hotovo, po návratu během souboje není;
  - šplouchnutí a výbuch v okamžiku dopadů, nikdy víc než dva stejné najednou;
  - prázdné zvuky nic nerozbijí a v Output nejsou chyby.
- [x] 4.6 Studio a Device Simulator: výhra (nápis až po dopadu, konfety 3 s, zbylé lodě vidět) a prohra (klidný nápis bez konfet). Hrát znovu nápis schová.
- [x] 4.3 Studio, přepínače:
  - Zvuk vypnutý ztiší vše;
  - Efekty „méně“: žádné střely, otřes, záblesk ani mlha, výsledek a zpráva hned, zvuky hrají;
  - obě volby zůstanou po Odejít a novém usednutí.
- [x] 4.4 Device Simulator 667 × 375 v kompaktním i standardním pohledu: přepínače jsou vidět vedle přepínače pohledu, dají se přečíst a nic nepřekrývají, mlha a záblesk fungují na 3D stole.
- [x] 4.5 Skutečný telefon (po Publish): zvuky hrají a přepínače jdou trefit prstem.

## Workflow follow-up
- Vlastní zvuky (Suno nebo jiný generátor) člověk nahraje do Robloxu a pošle id. Doplní se do `Config.SOUNDS` bez další změny ve specifikaci.
