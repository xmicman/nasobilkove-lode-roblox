## 1. Texty

- [x] 1.1 `cs.luau` a `en.luau`: `FIND_DESCRIPTIONS` zrcadlo, ctverec, prouzek podle návrhu.
- [x] 1.2 `cs.luau` a `en.luau`: `whyMissing` pro `small == 1` „Jde jen 1 × {n}, a {n} už je mimo tabulku.“ / „It's only 1 × {n}, and {n} is outside the table.“
- [x] 1.3 `CLAUDE.md`: řádek „Kde co je“ bez „zatím prázdné“, `src/server/` serverové služby, `src/client/` klient s jazykovými balíčky v `lang/`.

## 2. Testy

- [x] 2.1 `tests/texts.luau` a `tests/scenare.json` (`vysvetleni`, `jazyk`): nové texty.
- [x] 2.2 Kontrola v `tests/invarianty.luau` (blok U1/U3): žádný text cs a en neobsahuje písmeno × písmeno ani „prvočísl“ / „prime“. Slova v `tests/scenare.json`.
- [x] 2.3 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Album v češtině: popisy Zrcadla, Čtverce a Proužku podle návrhu, vejdou se na telefon 667 × 375.
- [x] 3.2 Album v angličtině: totéž.
- [x] 3.3 U stolu vystřelit 13: vysvětlení „Jde jen 1 × 13, a 13 už je mimo tabulku.“
