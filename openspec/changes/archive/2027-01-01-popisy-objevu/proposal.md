## Why

Popisy objevů v albu používají písmena místo čísel („a × b = b × a“) a slovo „prvočíslo“. Dítě ve 2. třídě písmena v příkladech ani prvočísla ještě nezná. Změna `srozumitelne-album` to vynechala. Stejné slovo je i ve vysvětlení, proč číslo v tabulce není („Je to prvočíslo…“).

## What Changes

- **Zrcadlo:** „3 × 8 je stejně jako 8 × 3.“ (en „3 × 8 is the same as 8 × 3.“)
- **Čtverec:** „Vystřel číslo, kde násobíš stejná čísla, třeba 5 × 5.“ (en „Fire a number where you multiply the same numbers, like 5 × 5.“)
- **Proužek:** „Vystřel 2, 3, 5 nebo 7.“ (en „Fire 2, 3, 5 or 7.“)
- **Vysvětlení čísla mimo tabulku:** místo „Je to prvočíslo, jde složit jen jako 1 × 13.“ bude „Jde jen 1 × 13, a 13 už je mimo tabulku.“ Ladí s druhou větou „Třeba 2 × 11 by šlo, ale 11 už je mimo tabulku.“ (en „It's only 1 × 13, and 13 is outside the table.“)
- Ostatní popisy, názvy a pravidla objevů se nemění.
- Test: žádný popis objevu ani jiný text balíčků cs a en neobsahuje písmena místo čísel (a × b) ani slovo prvočíslo / prime.
- `CLAUDE.md`: oprava řádku, že `src/server` a `src/client` jsou „zatím prázdné“.

## Capabilities

### New Capabilities

### Modified Capabilities
- `postup-hrace`: nový požadavek „Popisy objevů pro druhou třídu“, scénář alba s novým textem Zrcadla.
- `pravidla-partie`: scénář „Číslo mimo tabulku“ bez slova prvočíslo.
- `prubeh-partie`: scénář „Číslo mimo tabulku“ s novou větou.

## Impact

- `src/client/lang/cs.luau`, `en.luau`: `FIND_DESCRIPTIONS` (zrcadlo, ctverec, prouzek) a `whyMissing`.
- `tests/texts.luau`, `tests/scenare.json` (sekce `vysvetleni` a `jazyk`), nová kontrola v `tests/invarianty.luau` (U1/U3 texty) nebo `tests/lang.luau`.
- `CLAUDE.md`: řádek „Kde co je“.
- Server, `src/shared` a pravidla objevů se nemění.
