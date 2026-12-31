# Proposal

## Why

Nápad syna z testu 31. 12. 2026: přepínače Zvuk, Efekty a 3D stůl/Mřížka zabírají místo na hrací ploše. Navíc platí jen do zavření hry, takže je dítě musí nastavovat pořád znovu.

## What Changes

- **Tlačítko Nastavení:** ozubené kolo s popiskem „Nastavení“, u stolu hned vedle Odejít (na telefonu dole pod panelem), mimo stůl vedle mincí. Dotyková plocha aspoň 44 × 44 bodů.
- **Okno Nastavení:**
  - volby Efekty (vše/méně) a Zobrazení (Mřížka/3D stůl, jen na dotykovém zařízení);
  - změna platí hned, bez potvrzování;
  - zavře ho křížek i klepnutí mimo okno;
  - nepropustí klepnutí na hru, zamířené políčko i rozepsané číslo zůstanou;
  - limity běží dál a okno samo ukazuje odpočet rozmísťování a upozornění „Jsi na tahu. Vyber políčko a vystřel.“;
  - vejde se na telefon 667 × 331 bodů na šířku i na výšku.
- **Samostatná tlačítka zmizí:** Zvuk, Efekty a 3D stůl/Mřížka. Odejít a Album zůstávají.
- **Nápis obtížnosti u stolu zmizí** (požadavek z 31. 12. 2026), obtížnost je vidět podle ostrůvku a nápovědy.
- **Víc místa pro mřížku na telefonu na výšku** (chyba nalezená při zkoušce): panel nedrží místo na příklady mimo souboj a nerezervuje místo pro tlačítko skoku, které je u stolu schované.
- **Přepínač zvuku zmizí úplně:** zvuky hry hrají vždy a hlasitost si hráč řídí v nabídce Robloxu (rozhodnuto 31. 12. 2026).
- **Ukládání:** volby se ukládají k postupu hráče a platí i příště. Server ověří typ, povolené hodnoty i četnost. Starší uložený postup bez nastavení dostane výchozí hodnoty: Efekty vše, Mřížka.
- **Mimo rozsah:**
  - jazyk, ten bude samostatná změna;
  - odpočet tahu při souboji, ten se dál neukazuje (rozhodnuto 31. 12. 2026).

## Capabilities

### New Capabilities
<!-- žádné -->

### Modified Capabilities
- `hraci-stul`:
  - nový požadavek na tlačítko a okno Nastavení;
  - „Přepínač pohledu na telefonu“ se přesune do okna a ukládá se;
  - „Přepínače Zvuk a Efekty“ nahradí „Volba Efekty“ v okně, přepínač zvuku zmizí.
- `hraci-stul`: „Obtížnost stolu“ bez nápisu u stolu.
- `prostredi`: „Okolí s méně efekty“ mluví o volbě v Nastavení a platí i příště.
- `postup-hrace`:
  - „Uložení postupu“ ukládá i nastavení;
  - „Klient vidí jen svůj postup“ dovolí klientovi změnit nastavení s ověřením.

## Impact

- `src/shared/Progress.luau`: pole `settings` ve stavu, deltě a souhrnu, `Progress.settings` (ověření), `sanitize` a `merge`.
- `src/shared/ProfileCore.luau`: `core.settings(player, raw)` s ověřením a četností. `src/server/ProfileService.luau`: akce `"settings"` na `ProgressRequest`.
- `src/shared/Config.luau`: `SETTINGS_COOLDOWN`, výchozí nastavení.
- Klient:
  - nové `src/client/SettingsView.luau` (tlačítko, ozubené kolo z prvků rozhraní, okno);
  - `BoardFlat.luau`: pryč přepínače;
  - `AlbumView.luau`: místo pro tlačítko vedle mincí;
  - `Main.client.luau`: stav voleb z postupu, odesílání, blokování vstupu;
  - `Texts.luau`.
- Testy: `tests/scenare.json` (sekce `nastaveni`), `tests/sim` (ukládání a podvržené požadavky).
- Uložená data: nové pole, bez nové verze. Starý stav se doplní výchozími hodnotami.
