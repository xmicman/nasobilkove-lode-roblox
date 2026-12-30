# Tasks

## 1. Čistá logika a testy
- [x] 1.1 `src/shared/Targets.luau`: `reach`, `follow` a `twins`
- [x] 1.2 `tests/targets.luau`, spouští se z `tests/run.luau`: 24, 36, 48 a 49 na začátku, okolí potopené lodě na [9,7] a [10,7], jeden zásah [6,4], dva zásahy v řadě a dvě zasažené lodě (konce první, sousedé druhé) a na 200 náhodných partiích po každém výstřelu: čísla z `follow` obsahují všechna čísla z `botOptions`, když existuje zásah do nepotopené lodě, a při jedné zasažené nepotopené lodi se shodují přesně
- [x] 1.3 `Config.TABLES`: `tapToFire`
- [x] 1.4 `BoardModel`: druh `twin`, `glow` a `follow`, rozšířit `tests/board.luau`. Testy středního a těžkého stolu musí projít beze změny.

## 2. Obrazovka
- [x] 2.1 `Texts`: dosah, „Proč je tu 24?“, součet s výsledkem, zpráva o výstřelu bez „Super-bomba!“ na všech stolech, rozšířit `tests/texts.luau`
- [x] 2.2 `SeaTheme`, `SeaSurface` a `BoardFlat`: zesvětlení, dvojčata, obrys pokračování a obtažený obdélník
- [x] 2.3 `MatchPanel`: dosah a tlačítko místo klávesnice, když je `tapToFire`
- [x] 2.4 `Main.client`: výstřel číslem zamířeného políčka, klávesa Enter, číslice a Backspace z fyzické klávesnice se ignorují, neaktivní tlačítko u použitého čísla

## 3. Zkouška
- [x] 3.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 3.2 Studio, počítač: celá partie na lehkém stole jen myší, pak střední a těžký stůl, jestli se nic nezměnilo
- [x] 3.3 Device Simulator 667 × 375 na šířku i na výšku: vysvětlení, dosah i tlačítko jsou vidět najednou
- [ ] 3.4 Partie s dítětem: zapsat, jestli po zásahu střílí vedle a jestli samo řekne, proč 24 svítí na více místech
