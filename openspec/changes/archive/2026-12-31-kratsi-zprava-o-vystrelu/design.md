# Design

## Context

- Zprávu po výstřelu skládá `Texts.shot(byYou, n, size, hits, sunk, superBomb, foe)` takto: `{kdo} {n} = {Texts.factors(n, size)}. {výsledek} [potopení]`. „Jsi na tahu!“ připojuje `MatchMessages.describe`.
- `Texts.factors` volá jen `Texts.shot`. Kromě toho ji používá test `tests/texts.luau`.
- Výpis posledních výstřelů skládá `MatchPanel.shotLine` z vlastních dvojic a × b. `Texts.factors` nepoužívá a nemění se.
- Všechno běží jen na klientovi. Server posílá číslo a zásahy jako dosud.

## Goals / Non-Goals

**Goals:**
- Krátká zpráva bez rozkladu na všech stolech.
- Test, který zabrání návratu zápisu se dvěma rovnítky.

**Non-Goals:**
- Změny výpisu výstřelů, nápovědy u míření ani ostatních textů.

## Decisions

1. **Znění:** `{kdo} číslo {n}. {výsledek}`, případně s „ Loď je potopená!“ nebo „ Potopil ti loď!“.
   - **kdo:** „Vystřelil jsi“, „Soupeř vystřelil“ nebo „Počítač vystřelil“, jako dosud.
   - **výsledek:** „1 zásah!“, „2 zásahy!“ nebo „Jen voda.“, jako dosud.
2. **Podpis:** `Texts.shot(byYou, n, hits, sunk, foe)`. Parametry `size` a `superBomb` se už nepoužívají, takže se odstraní a jediné volání v `MatchMessages.describe` se upraví.
3. **`Texts.factors` se smaže**, protože po změně nemá žádné použití. Test rozkladů v `tests/texts.luau` se smaže s ní.
4. **Kontrola dvou rovnítek** v `tests/texts.luau`:
   - projde všechny textové hodnoty v `Texts`, včetně vnořených tabulek;
   - projde zprávy `Texts.shot` pro všech 42 čísel tabulky, pro všechny tři střelce a pro vodu, zásah i potopení;
   - žádný text nesmí obsahovat dvě „=“.
6. **Zpráva hned po výstřelu:**
   - `Texts.shotStart(byYou, n, foe)` vrátí „{kdo} číslo {n}.“ a `Texts.shot` z ní skládá celou zprávu;
   - `MatchMessages.Ctx` dostane `effectNumber` (číslo běžícího efektu);
   - během efektu info ukáže `ctx.message` (jen u efektu soupeře, tedy výsledek hráčova výstřelu) a pod ním `shotStart`, místo dřívějšího „Střela letí…“ nebo „Letí střela počítače…“ (ty zůstávají jen na tlačítku lehkého stolu);
   - `Main.startEffect` maže zprávu jen při vlastním výstřelu, při výstřelu soupeře ji nechá. Výsledek doplní konec efektu jako dosud.
5. **Scénáře v `tests/scenare.json`:** sekce `zprava` s očekávanými zprávami (kdo, číslo, zásahy, potopení → text). Test je v `tests/texts.luau`.

## Risks / Trade-offs

- **Zpráva už neříká, kde všude číslo leží.** To ukazuje výpis výstřelů pod zprávou a na moři zvýrazněná políčka, takže informace nezmizí.
