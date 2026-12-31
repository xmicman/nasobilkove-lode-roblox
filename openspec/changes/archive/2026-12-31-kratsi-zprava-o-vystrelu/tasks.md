# Tasks

## 1. Text zprávy

- [x] 1.1 `Texts.shot(byYou, n, hits, sunk, foe)`: „{kdo} číslo {n}. {výsledek}“ s potopením. Úprava volání v `MatchMessages.describe`.
- [x] 1.2 Smazat `Texts.factors` a její test.
- [x] 1.3 `tests/scenare.json`: sekce `zprava` (hráč, počítač, soupeř; voda, 1 a 2 zásahy, potopení vlastní i cizí lodi). Test v `tests/texts.luau`.
- [x] 1.4 `tests/texts.luau`: žádný text v `Texts` ani žádná zpráva `Texts.shot` pro 42 čísel nemá dvě „=“. Upravit očekávané zprávy v `tests/texts.luau` a `tests/messages.luau`.
- [x] 1.5 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 1b. Zpráva hned po výstřelu

- [x] 1.6 `Texts.shotStart`, `ctx.effectNumber`, info během efektu: výsledek hráče (při efektu soupeře) a první část zprávy. `Main.startEffect` nechá zprávu při výstřelu soupeře.
- [x] 1.7 Testy v `tests/messages.luau` a scénáře `tests/scenare.json` (`zprava.behemLetu`): vlastní let, let počítače i soupeře, lehký stůl. `lune run tests/run` a `rojo build` bez chyb.

## 2. Ruční zkouška ve Studiu

- [x] 2.1 Počítač: partie s počítačem na lehkém a středním stole. Hned po výstřelu „Vystřelil jsi číslo 24.“, po dopadu výsledek, který zůstane i během letu střely počítače. Po výstřelu hráče i počítače zpráva bez rozkladu, například „Počítač vystřelil číslo 40. Jen voda. Jsi na tahu!“. Výpis výstřelů pod ní je beze změny.
- [x] 2.2 Device Simulator 667 × 375 na šířku: zpráva se vejde do infa.
