# Proposal

## Why

Při zkoušce se synem (2. třída) byla po výstřelu matoucí zpráva. Obsahuje řetěz příkladů se dvěma rovnítky („40 = 4 × 10 = 5 × 8“) a takový zápis děti ve 2. třídě ještě neznají. Stejné příklady ukazuje i výpis posledních výstřelů, ten tam ale zůstává, protože jsou pod sebou a každý zvlášť.

## What Changes

- Zpráva po výstřelu říká jen kdo střílel, jaké číslo, výsledek a kdo je na tahu:
  - „Počítač vystřelil číslo 40. Jen voda. Jsi na tahu!“
  - „Soupeř vystřelil číslo 12. 1 zásah! Jsi na tahu!“
  - „Vystřelil jsi číslo 24. 1 zásah!“
- Platí pro výstřely hráče, počítače i druhého hráče, na všech obtížnostech.
- **Zpráva hned po výstřelu** (doplněno 31. 12. 2026 po zkoušce, zpráva byla vidět jen chvíli po dopadu):
  - hned po výstřelu je v infu „Vystřelil jsi číslo 24.“ a výsledek se doplní po dopadu;
  - výsledek hráče zůstane vidět i během letu střely soupeře, pod ním „Počítač vystřelil číslo 40.“, dokud ho nenahradí výsledek soupeře;
  - pravidlo „Výsledek až po dopadu“ platí dál.
- Texty o zásahu, potopení a vodě se nemění.
- Výpis posledních výstřelů (příklady v obou pořadích pod sebou) se nemění.
- Nikde ve hře se dítěti neukáže zápis se dvěma rovnítky. `Texts.factors` se používá jen ve zprávě o výstřelu, takže se smaže.
- **Mimo rozsah:** jiné texty, výpis výstřelů, nápověda u míření a popisek tlačítka na lehkém stole během letu („Letí střela počítače…“).

## Capabilities

### New Capabilities
<!-- žádné -->

### Modified Capabilities
- `prubeh-partie`:
  - nový požadavek „Zpráva hned po výstřelu“;
  - „Zpráva o výstřelu bez nápisu Super-bomba“ se rozšíří o krátké znění;
  - scénáře se starým zněním v „Výsledek až po dopadu“, „Odchod soupeře během souboje“ a „Soupeř ve zprávách“ se přepíší.

## Impact

- `src/client/Texts.luau`: `Texts.shot` bez rozkladů a bez nepoužitých parametrů (`size`, `superBomb`), `Texts.factors` smazat.
- `src/client/MatchMessages.luau`: jediné volání `Texts.shot`.
- `tests/texts.luau`, `tests/messages.luau`: nové znění a kontrola, že žádný text nemá dvě rovnítka.
- `tests/scenare.json`: nová sekce `zprava` s očekávanými zprávami.
- Server se nemění.
