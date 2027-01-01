## Why

V albu jsou splněné dny a výhry jen řádek textu „Splněné dny: 4 · Výhry: 12“ pod denním úkolem. Dítě ho snadno přehlédne a mezi barevnými odznaky objevů působí jako poznámka pod čarou. Ve hrách pro děti je zvyk ukazovat takové počty jako ikonu s velkým číslem, stejně jako tu už ukazujeme mince.

## What Changes

- **Dva štítky místo řádku textu:** pod denním úkolem jsou vedle sebe dva štítky ve stylu pilulky s mincemi.
  - Splněné dny: modrý štítek s ikonou kalendáře se zaškrtnutím, velké číslo a pod ním krátký popisek „splněné dny“.
  - Výhry: zlatý štítek s ikonou poháru, velké číslo a popisek „výhry“.
  - Popisek zůstává, aby dítě vědělo, co číslo znamená, ikona sama by nestačila.
  - Na telefonu na šířku 667 × 375 se oba štítky vejdou do sloupce objevů vedle sebe.
- **Ikony:** kreslené z tvarů jako mince, ne emoji, aby vypadaly všude stejně.
- **Texty:** popisky v `cs.luau` a `en.luau`, velké číslo s oddělenými tisíci jako u mincí (česky „1 250“, anglicky „1,250“).
- **Bez vysvětlivky vzácností:** čtyři barevné štítky „běžná: 4 místa“ … z alba zmizí. Působily přeplácaně a dítěti stačí barva karty. Proč je karta vzácná, vysvětlí detail karty po klepnutí („49 je v tabulce jen na 1 místě. Proto je legendární.“).
- **Úvodní věta s odsazením:** nad větou „Tref loď číslem…“ a pod ní je mezera, aby nebyla namáčknutá na záložky a karty.
- **Nepatří sem:** nové statistiky, změna toho, co se ukládá, odměny za dny nebo výhry, štítky mimo album.

## Capabilities

### New Capabilities

### Modified Capabilities
- `postup-hrace`: nový požadavek na podobu počtu splněných dnů a výher v albu. Požadavek „Vysvětlení v albu“ už nežádá důvod u každé vzácnosti.

## Impact

- `src/client/AlbumView.luau`: dva štítky místo textu `Statistika`.
- `src/client/StatBadge.luau` (nový): štítek s ikonou, číslem a popiskem, ikony kalendáře a poháru z tvarů.
- `src/client/lang/cs.luau`, `en.luau`: popisky `STAT_DAYS`, `STAT_WINS`; pryč `days`, `wins` a `rarityReason`.
- `tests/texts.luau`, `tests/scenare.json`: popisky v obou jazycích, číslo s mezerami.
- Server se nemění.
