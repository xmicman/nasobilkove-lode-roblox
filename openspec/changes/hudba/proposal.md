## Why

Ve hře zní jen krátké zvuky výstřelů a zásahů, jinak je ticho. Klidná hudba v zátoce a soustředěnější u stolu dodá hře náladu, na jakou jsou hráči Robloxu zvyklí. Kdo chce ticho (třeba ve škole), hudbu jedním klepnutím vypne.

## What Changes

- **Dvě skladby ve smyčce:**
  - v zátoce veselá a klidná;
  - u stolu tišší, aby rušila co nejméně.
  - Při usednutí a vstání se skladby plynule prolnou (1,5 s).
- **Vítězná písnička:** když hráč vyhraje, zazní jednou krátká vítězná skladba (15 až 35 s). Začne, až je konec partie vidět (po dopadu poslední rakety), spolu s nápisem výhry.
  - Hudba stolu mezitím ztichne a po dohrání písničky se plynule vrátí.
  - Písnička skončí dřív, když hráč klepne na Hrát znovu nebo odejde od stolu.
  - Je to hudba, takže ji vypínač hudby vypne také.
  - Při prohře nic nového nezazní. Prohra nemá znít jako trest.
- **Ztlumení při výstřelu:** během letu rakety a dopadu se hudba ztlumí na polovinu, aby bylo slyšet zvuky výstřelu. Pak se vrátí.
- **Vypínač v okně Nastavení:** „Hudba: Zapnutá / Vypnutá“ (cs i en).
  - Volba se uloží do postupu jako ostatní nastavení a platí i na dalším zařízení. Výchozí je zapnutá.
  - Zvuky výstřelů a zásahů vypínač nevypne, celkovou hlasitost dál řídí nabídka Robloxu.
- **Hudba jen z Creator Store:** skladby s licencí Robloxu pro hry, zdarma, bez nahrávání cizí hudby. Id skladeb jsou v `Config.MUSIC`. Skladby vybereš poslechem ve Studiu ze 3 až 4 nabídnutých.
- **Nepatří sem:** znělka prohry, hudba v noci (jiná skladba na těžkém stole), zvuky prostředí (moře, racci), výběr skladby hráčem.

## Capabilities

### New Capabilities
- `hudba`: hudba v zátoce a u stolu, ztlumení při výstřelu a vypínač v Nastavení.

### Modified Capabilities

## Impact

- **Nové moduly:**
  - `src/shared/MusicPlan.luau`: čisté rozhodnutí, jaká skladba a jaká hlasitost podle místa, efektu a volby, testované v Lune;
  - `src/client/Music.luau`: `AudioPlayer` a `AudioDeviceOutput`, prolnutí a ztlumení.
- **Upravené moduly:**
  - `src/shared/Progress.luau`: nastavení `music` ("on" | "off"). Staré uložené nastavení bez `music` platí jako "on".
  - `src/shared/Config.luau`: `MUSIC` (id skladeb včetně vítězné, hlasitost, prolnutí, ztlumení), `SETTINGS_DEFAULT.music`.
  - `src/client/SettingsView.luau`: nový řádek volby.
  - `src/client/Main.client.luau`: napojení na usednutí, efekt výstřelu a nastavení.
  - `src/client/lang/cs.luau` a `en.luau`: texty volby.
- **Testy:** `tests/hudba.luau`, úpravy `tests/settings.luau`, sekce `hudba` v `tests/scenare.json`.
