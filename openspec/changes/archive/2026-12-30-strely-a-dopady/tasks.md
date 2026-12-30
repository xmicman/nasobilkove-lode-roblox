# Tasks

## 1. Časování a stav před dopadem
- [x] 1.1 `Config`: `SHOT_FLIGHT` 1,0, `SHOT_PAIR_GAP` 0,2, `SHOT_MIRROR_GAP` 0,4, `SHOT_END` 2,2, `SHOT_SHAKE` 0,2, `SINK_SECONDS`, `SUPER_BOMB_SECONDS`, `MISSILE_SIZE` a `BOT_DELAY` 4,0, `CAMERA_HOLD` 1,0; `lune run tests/run` projde
- [x] 1.2 `src/shared/ShotTimeline.luau` (`impacts`, `revealed`, `ends`) a `tests/shottimeline.luau`: 24 (1,0 / 1,2 / 1,4 / 1,6 s), 36 (1,0 / 1,2 / 1,4 s), 49 (jen 1,0 s), 1 a 100 a pro všechna čísla tabulky konec nejvýš 2,2 s; testy projdou
- [x] 1.3 `BoardModel`: nepovinné `shown` u výstřelu v `marks`, potopení až s posledním dopadem, rozšířit `tests/board.luau` o 24 v čase 1,1 s; testy projdou

## 2. Efekty na 3D stole
- [x] 2.1 `Board3D`: `cellPosition`, plameny na zasažených a nepotopených políčkách obou desek a animované potopení nového vraku; `rojo build` projde
- [x] 2.2 `CameraController.shake`; `rojo build` projde
- [x] 2.3 `ShotFx`: let raket a super-bomb se stopou, voda, výbuch s otřesem, nápis „Super-bomba!“ a `cancel`; `rojo build` projde

## 3. Přehrávání v Main
- [x] 3.1 `Main.client`: efekt na událost `shot`, zobrazený stav podle `ShotTimeline.revealed`, odložená zpráva, neaktivní Vystřelit a klávesy, kamera na moře cíle, `hidden` mřížka na telefonu během efektu, přeskočení při dalším stavu a úklid při odchodu; `rojo build` projde

- [x] 3.2 `MatchPanel` a `Texts`: na lehkém stole jedno tlačítko výstřelu se dvěma řádky místo dosahu a tlačítka; testy textů a `rojo build` projdou

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 4.2 Studio, počítač: výstřely 49, 24 a 36 a výstřel počítače (rakety, bomby, pořadí dopadů, voda, výbuch, plameny, potopení, „Super-bomba!“), kamera po dopadu ještě 1 s zůstane na zasaženém moři, po prohře zůstane na vlastním moři, počítač nestřílí dřív než za 4 s
- [x] 4.3 Studio: odejít s hořící lodí soupeře a znovu si sednout, plameny hoří bez nového letu
- [x] 4.4 Device Simulator 667 × 375 v kompaktním i standardním pohledu: během letu 3D stůl, po dopadu zpět mřížka, Vystřelit je během efektu neaktivní, lehký stůl má jedno tlačítko „Vystřelit 24 / zasáhne 4 pole“ „Vyber políčko“ jen na tahu, během letu „Letí střela počítače…“ a „Střela letí…“, při čekání „Počítač míří…“
- [x] 4.5 Skutečný telefon: efekty se nesekají (ověřeno na iPhonu 17 Pro, slabší zařízení testuje uživatel zvlášť)

## Workflow follow-up
- Archivovat až po `lehky-stul-bez-pocitani`, obě mění požadavek „Střídání tahů“.
