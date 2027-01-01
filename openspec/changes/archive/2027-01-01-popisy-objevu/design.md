## Context

Popisy objevů jsou v `FIND_DESCRIPTIONS` v `src/client/lang/cs.luau` a `en.luau`. Album (`AlbumView`) a konec partie (`EndBanner`) je jen zobrazují. Pravidla objevů jsou v `src/shared/Rewards.luau`: Proužek je výstřel 2, 3, 5 nebo 7, Čtverec číslo s lichým počtem políček (druhá mocnina). Vysvětlení čísla mimo tabulku skládá `L.whyMissing` z `MathUtils.missingReason`. Pro prvočíslo je `small == 1`, takže číslo jde jen jako 1 × n.

## Goals / Non-Goals

**Goals:**
- Popisy objevů a vysvětlení bez písmen místo čísel a bez slova prvočíslo / prime, v obou jazycích.
- Test, který to hlídá pro všechny texty balíčků.

**Non-Goals:**
- Měnit názvy objevů, pravidla v `Rewards`, odznaky nebo vzácnosti.
- Přepisovat jiné texty alba.

## Decisions

- **Vysvětlení mimo tabulku:** „Jde jen 1 × 13, a 13 už je mimo tabulku.“ Stavba je stejná jako u složeného čísla („Třeba 2 × 11 by šlo, ale 11 už je mimo tabulku.“), takže dítě uvidí jeden důvod: druhé číslo je větší než 10. Alternativa „Dá se jen jako 1 × 13“ bez důvodu je zamítnutá, protože neříká, proč to v tabulce není.
- **Test na celé balíčky, ne jen na popisy.** Kontrola projde všechny řetězce a složené texty balíčků, jako to dělá U1 a U3 v `tests/invarianty.luau`. Zakázaná slova („prvočísl“, „prime“) a vzor písmeno × písmeno se přidají do `tests/scenare.json` (sekce `invarianty`, nový klíč). Vzor hledá „%a × %a“ jen pro jednotlivá písmena, ať nechytá „10 × 10“.
- **Angličtina:** stejně krátké věty s čísly. „Fire 2, 3, 5 or 7.“ místo „Fire a prime number.“

### Invarianty

- **U1:** nové věty obsahují jen pravdivé příklady (3 × 8 a 8 × 3, 5 × 5, 1 × 13). Hlídá je stávající test U1.
- **U3:** texty nehodnotí, síto U3 projde.
- **M1 až M8, F1 až F3, U2, U4:** pravidla, server ani střílení se nemění.

## Risks / Trade-offs

- [„Vystřel 2, 3, 5 nebo 7“ prozradí, jak objev získat] → u ostatních objevů popis také říká, co udělat. Je to záměr: popis má dítě navést.
