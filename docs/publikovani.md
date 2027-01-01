# Publikování

Podklad pro změnu `publikovani`. Stav: 1. 1. 2027.

## Kde jsou materiály
Stránku hry (název, popis, ikonu, náhledy) vede marketing na Google Drive účtu `mathfleetgame@gmail.com`, ve složce `marketing/`. V repozitáři se neudržují, jen se na ně odkazuje:

| Co | Kde na Drive |
|---|---|
| název, podtitul, ikona, logo, barvy | `01-znacka/brand-identity.md` |
| náhledy a co z nich platí | `04-stranka-na-robloxu/o-materialech.md` |
| co hra umí a stav vydání | `00-kontext/fakta-o-hre.md` |
| kdy a pro koho se vydává | `00-kontext/strategie.md` |

- Veřejný název je **Math Fleet**, podtitul „Times Table Battleships“, popis anglicky. Je uložený přímo v Creator Hubu.
- „Násobilkové lodě“ je český název uvnitř hry a v repozitáři.
- Ikona je `01-znacka/math-fleet-ikona-1024.png`. Náhledy musí odpovídat tomu, co hráč ve hře uvidí.

## Odznaky
Rozhodnuto 2026-12-31: odznaky jsou zatím jen ve hře, jako obrázek u objevu v albu (kreslí je `BadgeView`). Odznaky Robloxu v Creator Hubu se nezakládají, protože se nedají smazat a na profilu dítěte jsou vidět. Přidat je jde později ke stejným objevům, pokud o ně bude zájem.

## Nastavení v Creator Hubu
- Po publikování restartovat servery. Starší server by při uložení smazal koupené barvy.
- Vypnout komunikaci (chat je vypnutý i ve hře).
- Dotazník obsahu neměnit: „Mild“ a „Violence (Repeated/Mild)“ odpovídají hře, pro Evropu vychází PEGI 3. Hra má lodě, rakety a kreslené výbuchy bez krve a bez postav, které by se zranily.
- Limit serveru je 12 hráčů. Stolů je 7 se 14 místy (3 lehké, 2 střední, 2 těžké), takže i na plném serveru zbývají dvě volná místa. Při změně počtu stolů se mění i tady.
- Globální žebříček v seznamu hráčů: zaregistrovat `Wins_v1` nebo `Coins_v1` (Active leaderboard).
- Měření hry je popsané v `docs/mereni.md`.

## Kdo hru uvidí
Stav z prosince 2026, před publikováním ověř na https://create.roblox.com/docs/en-us/production/publishing/kids-and-select.md

- **Od 16 let:** stačí účet s ověřeným věkem. „Ages 16+“ nevyplývá z dotazníku obsahu.
- **9 až 15 let:** navíc ověření totožnosti, dvoufázové ověření a 100 aktivních hráčů od 16 let během 60 dnů.
- **5 až 8 let:** navíc vratný poplatek nebo předplatné Roblox Plus či Premium aspoň na dva měsíce. Obsah smí být nejvýš Mild.
- Rodič může konkrétní hru svému dítěti povolit ručně.
