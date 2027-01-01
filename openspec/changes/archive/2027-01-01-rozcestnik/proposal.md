## Why

Po příchodu hráč vidí před sebou jen Střední ostrůvek. Že vlevo je Lehký a vpravo Těžký, zjistí, až když se rozhlédne nebo dojde na konec lávky. Dítě má hned u příchodu vědět, kudy jít na jakou obtížnost.

## What Changes

- **Rozcestník uprostřed prostředního ostrůvku:** uprostřed kružnice míst pro příchod stojí dřevěný sloup se třemi šipkami.
  - Každá šipka míří k lávce své obtížnosti.
  - Šipky mají barvu lišty tabulí obtížnosti: Lehký zelená, Střední modrá, Těžký fialová.
  - Na šipce je nápis obtížnosti („Lehký“ / „Easy“) a hvězdy 1 až 3 jako v medailonu tabule.
  - Styl je stejný jako u tabulí zátoky (`SignStyle`): oranžový rám, tmavá plocha a bílé písmo s obrysem.
- **Čitelnost:** nápisy jsou z obou stran šipky. Šipky jsou nad hlavou postavy a nepřekážejí v cestě.
- **Texty:** skládá je klient z `Texts.LEVEL_NAMES` v češtině i angličtině, server staví jen díly a označí je obtížností.
- **Nepatří sem:** hudba, navigační čára na zemi, změna tabulí obtížnosti a cedulek.

## Capabilities

### New Capabilities

### Modified Capabilities
- `lobby`: nový požadavek na rozcestník u místa příchodu.

## Impact

- `src/shared/Config.luau`: rozměry a výšky šipek v `SIGNS.arrow`, značka `TAG_SIGNPOST`.
- `src/shared/LobbyLayout.luau`: poloha rozcestníku a směr šipek k lávkám (`layout.signpost`).
- `src/shared/SignStyle.luau`: díly šipky (deska, rám, hrot).
- `src/server/EnvironmentService.luau`: postaví rozcestník.
- `src/client/WorldTexts.luau`: nápisy a hvězdy na šipkách.
- `tests/lobby.luau` a `tests/scenare.json`:
  - šipky míří k lávkám;
  - nic se nepřekrývá s místy příchodu, žebříčkem ani stromem;
  - šipky jsou nad hlavou;
  - nejvýš 24 dílů a 6 SurfaceGui;
  - texty v cs a en.
- Předpoklad: nejdřív se archivuje `tabule-v-zatoce` (zavádí `SignStyle`).
