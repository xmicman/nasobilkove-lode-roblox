## ADDED Requirements

### Requirement: Rozcestník u místa příchodu
Uprostřed prostředního ostrůvku SHALL stát rozcestník se třemi šipkami, každá míří k lávce své obtížnosti. Šipka MUST mít barvu lišty tabule té obtížnosti, nápis obtížnosti a 1 až 3 hvězdy, čitelné z obou stran. Spodní hrana šipek MUST být aspoň 6,5 studu nad palubou. Rozcestník MUST NOT stát na místě příchodu ani v cestě k lávkám a přidá nejvýš 24 dílů a 6 SurfaceGui.

#### Scenario: Směr k obtížnosti
- **WHEN** hráč přijde na prostřední ostrůvek
- **THEN** šipka „Lehký“ se zelenou lištou míří k lávce na Lehký ostrůvek s odchylkou nejvýš 5°, stejně „Střední“ a „Těžký“

#### Scenario: Nápisy v jazyce hráče
- **WHEN** hráč má angličtinu
- **THEN** šipky ukazují „Easy“ s 1 hvězdou, „Medium“ se 2 a „Hard“ se 3

#### Scenario: Nepřekáží
- **WHEN** 12 hráčů přijde najednou
- **THEN** žádné místo příchodu není blíž než 3 study od sloupu a postavy pod šipkami projdou
