## Context

Model `assets/models/zatoka.model.json` má skupiny `More` (voda), `Ostrov` a `Obzor` (písek), `Paluba` (dřevo), `Strom` (kmen), `Koruna` (listí), `Drobnosti`, `Lampiony`, `Majak`, `Mraky` a `Hranice`. Barvy jsou uložené přímo v assetu. Dnes jsou bledé, například paluba 8d8576 má sytost 0,16 a písek ecd9ae sytost 0,26.

`EnvironmentService.buildLobby` zátoku klonuje, ostrůvky obtížností skládá z kopií `Ostrov`, `Paluba` a `Strom` a lávky barví podle dílu paluby (`wood.Color`). Den a noc řeší `EnvironmentController` na klientovi přes `Lighting`, barvy dílů nemění.

## Goals / Non-Goals

**Goals:**
- Teplejší a sytější dřevo, písek, strom a voda kolem ostrůvků z jedné palety.
- Moře na stole zůstane nejvýraznější ve dne i v noci.
- Žádná zátěž navíc pro telefon.

**Non-Goals:**
- `SeaTheme`, rozložení, materiály, osvětlení noci.
- Tabule, žebříček, cedulky (`tabule-v-zatoce`).
- Lampiony, maják, mraky a hranice, ty mají vlastní barvy a nemění se.

## Decisions

- **Barva se mění za běhu, asset zůstane.** Server po naklonování zátoky projde skupiny a přebarví díly podle `WorldPalette`. Ladit se dá jen v `Config.luau`, jak chce `CLAUDE.md`. Alternativa „přepsat barvy v JSON assetu“ je zamítnutá, protože čísla by žila mimo `Config`.
- **Přebarvuje se podle druhu dílu, ne celá skupina.** Skupiny modelu jsou smíšené: `More` má i bílou pěnu, `Obzor` písek i zelené kopce, `Drobnosti` kameny, červené dřevo a trávu. `WorldPalette.kind` proto určí druh dílu podle skupiny, materiálu a barvy (modrá voda, písek, dřevo, kmen, zeleň). Pěna, kameny a ostatní díly zůstanou.
- **Paleta zachová odstíny uvnitř druhu.** Dnes má skupina víc odstínů (paluba 4, koruna 3). `WorldPalette.plan` zachová poměr jasu vůči nejsvětlejšímu dílu stejného druhu ve skupině a přenese ho na barvu z palety. Prkna tak dál nejsou jednolitá.
- **Návrh palety** (doladí se při ruční zkoušce, platí strop sytosti):
  - písek f2d29b (teplý zlatavý, sytost 0,36);
  - dřevo palub c08a55 (medové, 0,56), lávky z něj jako dnes;
  - kmen 8a5a36 (0,61);
  - koruna 4fb560 (0,56);
  - voda kolem ostrůvků 4aa3b3 (0,59, jas 0,70, tedy méně sytá i tmavší než modré moře na stole 1fc3d2 se sytostí 0,85 a jasem 0,82).
- **Pojistky jako test v Lune:**
  - každá barva palety má sytost nejvýš `WORLD_MAX_SATURATION`;
  - voda kolem ostrůvků je méně sytá a tmavší než `water` modrého moře (1fc3d2), ostatní barvy okolí jsou méně syté (písek je světlejší, výraznost drží sytost);
  - písek, dřevo a kmen mají teplý odstín (hue 20° až 50°);
  - po obarvení se počet dílů nezmění.
- **Noc:** barvy dílů se v noci nemění, ztmaví je `Lighting`. Moře na stole má vlastní noční nastavení (`Stůl v noci`). Při ruční zkoušce se ověří, že je i v noci nejvýraznější, zvlášť u bledé Perleti.

### Invarianty

- **M1 až M8, F1 až F3, U1 až U4:** změna se týká jen barev okolí. Matematiky, partie, soukromí ani textů se nedotkne.
- **F1:** barvy okolí jsou pro všechny stejné a nedávají výhodu.

## Risks / Trade-offs

- **Perleť (b9c6d8) je bledá a sytostí okolí neporazí.** Výraznost u ní drží tmavý okraj desky a bílé linky, ne sytost. Ruční zkouška ji ověří zvlášť. Kdyby zanikala, sníží se strop sytosti, ne barvy moře.
- **Teplé barvy v noci mohou působit hnědě.** Ověří se ve Studiu. Paleta se dá doladit v `Config`.
- **Ručně postavená zátoka zůstane bledá.** Je to záměr, ručně postavené věci se nemění.
