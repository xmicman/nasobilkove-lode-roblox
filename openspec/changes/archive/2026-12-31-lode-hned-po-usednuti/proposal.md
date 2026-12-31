## Why

Hráč si sedne ke stolu, klepne na své moře a nic se nestane. Lodě jde pokládat až po „Hrát s počítačem“. Dítě tak hned na začátku získá dojem, že hra nefunguje. Každé klepnutí na desku má něco udělat.

## What Changes

- **Lodě hned po usednutí:** hráč, který sedí u stolu bez partie, může hned pokládat lodě stejně jako při rozmísťování: náhled, Otočit, Náhodně, Vzít loď zpátky, Začít znovu (a přetažení z `presunuti-lodi`). Odpočet neběží, tlačítko Hotovo není.
- **Zpráva:** „Klepni na své moře a polož loď.“, na počítači „Klikni…“. Když leží všechny lodě: „Lodě jsou připravené. Klepni na Hrát.“ (na počítači „Klikni“).
- **Moře soupeře před startem:** klepnutí ukáže „Sem budeš střílet, až začne hra.“
- **Telefon:** v kompaktním pohledu se před startem ukáže vlastní moře, ne moře soupeře.
- **Start s položenými loděmi:** po „Hrát s počítačem“, „Hrát spolu“ nebo usednutí druhého hráče položené lodě zůstanou.
  - Všechny lodě leží: hráč je rovnou hotový, bez Hotovo. Když jsou hotoví oba (počítač vždy), začne hned souboj.
  - Některá chybí: rozmísťování pokračuje s tím, co leží, a s odpočtem 90 sekund jako dnes.
- **Hrát jde kdykoliv**, i bez položené lodi.
- **Odchod od stolu lodě smaže.** Hrát znovu po konci partie začíná s prázdným mořem jako dnes.
- **Server:** lodě před startem drží a ověřuje server stejnými pravidly jako rozmísťování. Soupeř u stolu je nedostane ani v datech.
- **Molo:** lodě na molu ubývají už při pokládání před startem. Cedulka u stolu se nemění („Čeká hráč. Přisedni si!“).
- **Rozložení:** „Hrát“ zůstává nejvýraznější, tlačítka pro lodě jsou menší a stojí na stejném místě jako při rozmísťování. Vejde se na telefon 667 × 331 i na tablet.
- **Oprava:** mezi Odejít a hlavní akcí (Hrát, Hrát znovu) je mezera aspoň 12 bodů, teď je 6.

## Capabilities

### New Capabilities

Žádné.

### Modified Capabilities

- `prubeh-partie`: lodě před startem, start s položenými loděmi, Hotovo jen po startu, Začít znovu a Vzít loď zpátky i před startem, partie dvou hráčů s položenými loděmi, moře soupeře před startem.
- `hraci-stul`: vlastní moře v kompaktním pohledu před startem, ovládání před startem, mezera mezi Odejít a hlavní akcí.
- `lobby`: molo ubývá i před startem, cedulka se nemění.

## Impact

- **Kód:**
  - `src/shared/TableMatch.luau` (lodě před startem podle stolu a strany, úkony place, random, clear, undo, move i bez partie, převzetí lodí při založení partie, okamžitý souboj, smazání při odchodu, stav pro molo).
  - `src/shared/MatchView.luau` (`idle` s vlastními loděmi).
  - `src/shared/TableSign.luau` (molo ubývá i ve fázi bez partie).
  - `src/client/MatchMessages.luau`, `src/client/MatchPanel.luau`, `src/client/Main.client.luau`, `src/client/lang/cs.luau` a `en.luau`.
- **Testy:** `tests/simulace.luau`, `tests/messages.luau`, `tests/lobby.luau`, `tests/scenare.json`.
- **Bez změny:** síťové rozhraní (`MatchAction` se stejnými úkony), DataStore, `TableService`.
- **Závislosti:** navazuje na `viditelne-odejit` (Odejít v řádku s hlavní akcí) a `presunuti-lodi` (přetažení lodě). Obě by měly být archivované dřív.
