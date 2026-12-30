# Proposal

## Why
Na telefonu je tlačítko skoku hned vedle ovládání hry a na počítači stačí zavadit o mezerník. Skok dnes hráče zvedne od stolu a rozehraná partie se zruší. Dítě tak přijde o partii omylem, aniž by chtělo odejít.

## What Changes
- **BREAKING:** dokud hráč sedí u stolu, skok ho nezvedne. Mezerník ani tlačítko skoku na telefonu nic neudělají. Platí pro všechny stoly.
- Od stolu se odchází jen tlačítkem Odejít.
- Během rozmísťování a souboje se Odejít nejdřív zeptá „Opravdu odejít? Partie skončí.“ Před začátkem partie a po jejím konci odejde hned.
- Po odchodu, obnovení postavy i odpojení funguje skok zase normálně.
- Do změny nepatří: vzhled moře, lehký stůl a hra ve dvou.

## Capabilities

### New Capabilities
Žádné.

### Modified Capabilities
- `hraci-stul`: odchod od stolu jen tlačítkem Odejít, s potvrzením během partie, skok u stolu nefunguje
- `prubeh-partie`: zrušení partie už nevyvolá skok, ale potvrzený odchod, obnovení postavy nebo odpojení

## Impact
- **Server:** `TableService` hráči při usednutí vypne skok a při uvolnění sedadla ho vrátí. Odchod provede server na žádost klienta, stejně jako dnes uvolňuje sedadlo při obnovení postavy.
- **Klient:** `Main.client` přestane v `leaveSeat` používat `Humanoid.Jump`. `BoardFlat` dostane potvrzovací dialog u Odejít, `Texts` jeho texty.
- **Sdílené:** jen nové hodnoty v `Config.luau`, pokud budou potřeba.
- Navazuje na archivované `stul-a-mrizka` a `partie-s-pocitacem`. Měla by být hotová před `more-misto-bublin`, aby zkoušky dalších změn nezdržoval omylem ukončený stůl.
