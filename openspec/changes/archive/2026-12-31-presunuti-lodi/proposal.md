# Proposal

## Why

Při hraní 31. 12. 2026: po Náhodně chtěl hráč lodě na moři ještě upravit. Dnes jde jen loď klepnutím zvednout a pak položit znovu. Po zvednutí se ale položí „další chybějící“ loď ve směru z tlačítka Otočit, ne nutně ta zvednutá a v jejím směru. Přetažení je pro děti přirozenější: chytit loď a pustit ji jinde.

## What Changes

- **Přetažení lodě:** při rozmísťování jde položenou loď chytit myší nebo prstem a táhnout po vlastním moři. Pod ukazatelem je průhledný náhled nového místa, zelený, nebo červený, když se tam loď nevejde.
- **Úchop:** loď se drží za políčko, za které ji hráč chytil, a posouvá se s ukazatelem. U kraje moře se posune dovnitř jako při pokládání.
- **Puštění:**
  - na povoleném místě se loď přesune;
  - na zakázaném místě nebo mimo vlastní moře se nic nezmění a loď zůstane, kde byla.
- **Klepnutí bez tažení** loď dál zvedne jako dnes.
- **Směr:** přetahovaná loď si nechá svůj směr. Během tažení ji otočí klávesa R nebo klepnutí na Otočit (druhým prstem). Směr pro příští loď na tlačítku Otočit se tím nemění.
- **Pořadí lodí se nemění:** „Vzít loď zpátky“ dál zvedne naposledy položenou loď, i když se mezitím přesunula jiná.
- **Kdy:** jen při rozmísťování do klepnutí na Hotovo, po Náhodně i po ručním položení, na ploché mřížce i na 3D stole.
- **Server** přesun ověří stejnými pravidly jako položení (typy, mřížka, dotyk lodí, četnost úkonů) a odmítne ho mimo rozmísťování a po Hotovo.

## Capabilities

### New Capabilities

(žádné)

### Modified Capabilities
- `prubeh-partie`:
  - nový požadavek „Přetažení lodě“;
  - „Náhled lodě“ platí i pro přetahovanou loď.

## Impact

- **Sdílené:** `src/shared/Placement.luau` (`move` a `movePreview`, stejný výpočet pro server i náhled).
- **Server:** `src/shared/TableMatch.luau` (úkon `move` přes `placingMatch`), `src/server/TableService.luau` (povolený úkon a jeho četnost podle `Config.ACTION_COOLDOWN`).
- **Klient:** `src/client/Main.client.luau` (stisk na lodi, tažení, puštění, klávesa R), `BoardFlat` a `Board3D` (náhled už umí, přibude zeslabení přetahované lodě).
- **Testy:** sekce `presun` v `tests/scenare.json`, testy v `tests/placement.luau` a `tests/simulace.luau`.
