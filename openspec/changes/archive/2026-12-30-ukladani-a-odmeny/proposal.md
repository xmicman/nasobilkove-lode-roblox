# Proposal

## Why
Výpočet odměn je hotový v `Rewards.luau`, ale hra je zatím nikomu nedává a nic si nepamatuje. Po partii dítě nevidí, co získalo, a po odpojení začíná od nuly. Odměny mají být důvod se vracet a procvičovat i další dny.

## What Changes
- **Odměny během partie:**
  - mince za zásahy a výhru podle stolu (10 a 50 × násobek stolu);
  - karta za první zásah každým číslem tabulky;
  - objevy z každého výstřelu;
  - plnění denního úkolu.
  
  Platí stejně proti počítači i proti hráči. Za výstřely, které za hráče udělal počítač, se nic nedává.
- **Souhrn na konci partie:** velký nápis navíc ukáže získané mince, nové karty s vzácností, nové objevy a splněný denní úkol. Objevy se pojmenují až tady, během partie se o nich nemluví.
- **Album:** dokud hráč nesedí u stolu, má vlevo nahoře tlačítko Album a vedle něj počet mincí. Album ukáže:
  - 42 karet: získané s vzácností, ostatní jen jako šedé číslo;
  - 6 objevů: získané s názvem a vysvětlením, ostatní jako otazník;
  - dnešní úkol a počet splněných dnů;
  - počet výher.
- **Ukládání:** mince, výhry, karty, objevy, denní úkol a splněné dny přežijí odpojení i nový server. Ukládá se nejpozději na konci partie, při odchodu ze hry a průběžně během hry.
- **Výpadek ukládání:** hra běží dál a dítě nic nepozná. Odměny se drží v paměti serveru a uložení se zkouší znovu. Načtený stav se nikdy nepřepíše prázdným.

Do změny nepatří:
- barvy moře za mince a žebříček (nová změna `barvy-a-zebricek`);
- odznaky Robloxu (`publikovani`);
- obchod a cokoli za Robux;
- odměny za pouhé přihlášení.

## Capabilities

### New Capabilities
- `postup-hrace`: co hráč během partie získá, co se uloží a jak se to ukáže na konci partie a v albu.

### Modified Capabilities
- (žádné, výpočet v `odmeny` platí beze změny)

## Impact
- **Sdílené:** nový čistý modul `Progress.luau` (stav hráče, započtení výstřelu a výhry, spojení s uloženým stavem) s testy v Lune a ve `tests/scenare.json`. `Config` dostane čísla pro ukládání.
- **Server:** nová `ProfileService` (DataStore, načtení, ukládání, opakování). `MatchService` po každém výstřelu a na konci partie volá `ProfileService` a souhrn pošle s pohledem.
- **Klient:** nové `AlbumView` (tlačítko a okno), `EndBanner` dostane řádek s odměnami, `Texts` nové texty.
- **Studio:** pro zkoušku ukládání je třeba zapnout Game Settings → Security → Enable Studio Access to API Services. Hra zůstává soukromá.
- **Plán:** do `docs/plan.md` přibude změna `barvy-a-zebricek` před `lobby`.
