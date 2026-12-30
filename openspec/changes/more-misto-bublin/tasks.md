# Tasks

## 1. Barvy a model
- [ ] 1.1 `src/shared/SeaTheme.luau` s oběma podobami a `forLevel`
- [ ] 1.2 `tests/seatheme.luau`, spouští se z `tests/run.luau`: obě podoby mají všechny klíče, barvy jsou platné, stoly 1 a 2 mají `more`, stůl 3 `radar`, neznámý stůl `more`, kontrast textu proti obrysu nebo výplni je aspoň 4,5
- [ ] 1.3 Zkontrolovat, že nový `assets/models/stul.model.json` bez koulí je v projektu a `rojo build` projde
- [ ] 1.4 Nová čísla do `Config.luau`

## 2. Hladina na 3D stole
- [ ] 2.1 `SeaSurface`: hladina, linky a čísla na okrajích, správně natočené pro obě strany
- [ ] 2.2 `SeaSurface.setCell` pro všechny stavy, pruhy k zamířenému políčku a obrys posledního výstřelu s blikáním
- [ ] 2.3 `Board3D`: předat políčka hladině, odstranit klony značek a popisků, které už nejsou potřeba, skrýt koule u starého stolu a vrátit je v `destroy`
- [ ] 2.4 Vraky na obou mořích hned po potopení
- [ ] 2.5 Radar na těžkém stole včetně svítivého obrysu lodí
- [ ] 2.6 Pomalý pohyb hladiny

## 3. Telefon
- [ ] 3.1 `BoardFlat`: barvy ze `SeaTheme`, stejné stavy jako `SeaSurface`, zaoblené čtverce místo koulí
- [ ] 3.2 Odstranit `BALL_COLORS` a nepoužité funkce

## 4. Zkouška
- [ ] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [ ] 4.2 Studio, počítač: strana 1 i 2, atribut `Level` 1, 2 a 3, celá partie s vodou, zásahem, vrakem a koncem partie
- [ ] 4.3 Studio: ručně vložený starý stůl s koulemi, usednout a odejít
- [ ] 4.4 Device Simulator 667 × 375 na šířku i na výšku: čísla jsou čitelná a stavy jdou rozeznat
- [ ] 4.5 Skutečný telefon: porovnat plynulost a čitelnost s předchozí verzí
