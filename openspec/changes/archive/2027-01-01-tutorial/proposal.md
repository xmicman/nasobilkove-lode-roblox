## Why

Tester z druhé třídy navrhl tutoriál. Kdo zná klasické lodě, čeká, že střílí na políčko. Tady střílí číslem a zasáhne všechna místa, kde číslo vyjde. Nový hráč to musí pochopit při prvním výstřelu, jinak hra působí nefér nebo zmateně. Trychtýř první hry (`mereni-hry`) už ukazuje, kde noví hráči odpadají, takže půjde porovnat před tutoriálem a po něm.

## What Changes

- **Tutoriál v běžné první partii, ne zvláštní obrazovka:** hra postupně ukazuje, co udělat teď. Vždy jen jedna krátká věta a jeden ukazatel (šipka) u místa, kam klepnout. Krok zmizí, jakmile ho hráč splní. Tlačítko Další není.
- **Šest kroků na lehkém stole:**

  | Krok | Kdy | Kam ukazuje | Česky | Anglicky |
  |---|---|---|---|---|
  | 1 | nový hráč je v zátoce | nejbližší volná židle u lehkého stolu | Sedni si ke stolu. | Sit down at a table. |
  | 2 | sedí, lodě ještě neleží | tlačítko Náhodně | Schovej svoje lodě. | Hide your ships. |
  | 3 | je poprvé na tahu | moře soupeře | Vyber číslo. | Pick a number. |
  | 4 | zamířil | tlačítko výstřelu | Trefíš všechna místa s tímhle číslem. | You hit every spot with this number. |
  | 5 | první výstřel dopadl | odkrytá políčka (svítí) | Jeden výstřel, 4 místa! | One shot, 4 spots! |
  | 6 | první zásah lodě | neodkrytí sousedé zásahu (svítí) | Trefa! Loď pokračuje hned vedle. | Hit! The ship goes on right next to it. |

  - Nový krok mezi 2 a 3, který v zadání chyběl: když jsou lodě položené, „Lodě jsou schované. Klepni na Hrát.“ („… na Hotovo.“ při rozmísťování) se šipkou na to tlačítko. Bez něj by hra mezi kroky 2 a 3 čekala a nic neukázala.
  - Krok 5 bere počet ze skutečného výstřelu („Jeden výstřel, 2 místa!“). U čísla na jednom místě: „Tohle číslo je tu jen jednou.“ / „This number is here only once.“
- **Střední a těžký stůl** mají místo kroků 3 a 4 vlastní znění, protože se tam výsledek píše na klávesnici. Žádný krok neprozradí výsledek příkladu:
  - 3: moře soupeře, „Klepni na políčko, ukáže příklad.“ / „Tap a square to see a problem.“;
  - 4a: klávesnice, „Spočítej příklad a napiš číslo.“ / „Work it out and type the number.“;
  - 4b: tlačítko výstřelu, „Trefíš všechna místa s tímhle číslem.“ (stejně jako na lehkém stole).
- **Nic neblokuje:** hráč může udělat cokoli jiného, tutoriál se přizpůsobí a splněný krok už neukáže. Pravidla, počítač a rozmístění lodí jsou stejné jako jindy (F1). Tutoriál čte jen to, co klient už má, nikdy polohu nezasažené lodě (F2).
- **Jedna hláška najednou:** věta tutoriálu nahradí běžnou hlášku partie. Přednost má jen věta, která vysvětluje odmítnutý výstřel („To není ono, zkus to znovu.“, „24 už jsi zkusil…“), dokud hráč neudělá další krok. Mimo stůl je věta nahoře uprostřed obrazovky.
- **Jednou a jen novým hráčům:** tutoriál běží u hráče, který přišel s prázdným postupem, a skončí krokem 6 nebo koncem první dohrané partie. Stav je uložený v postupu hráče na serveru, dřívější hráči ho neuvidí.
- **Zavřít a pustit znovu:** u věty je malý křížek, který tutoriál ukončí. V Nastavení přibude tlačítko „Ukázat, jak se hraje“ / „Show me how to play“, které tutoriál zapne znovu od začátku.
- **Hra ve dvou:** každý vidí jen svůj tutoriál, limit na tah běží stejně.
- **Méně efektů:** ukazatel se nehýbe, jen svítí.
- **Měření:** trychtýř první hry zůstává beze změny. Přibude událost `Tutorial` s poli, jak skončil (dokončený, zavřený, nedokončený) a odkud se spustil (nový hráč, Nastavení). Doplní se do `docs/mereni.md`.
- **Nepatří sem:** postava průvodce, dlouhé texty, cvičná mapa, video, hlasový komentář, odměna za dokončení, tutoriál pro album a barvy moře.

## Capabilities

### New Capabilities
- `tutorial`: kroky tutoriálu v první partii, ukazatel, věta, přizpůsobení pořadí, zavření a zapnutí znovu (včetně tlačítka v záhlaví okna Nastavení).

### Modified Capabilities
- `postup-hrace`: postup ukládá i stav tutoriálu (běží, skončil, splněné kroky).
- `mereni`: nová událost `Tutorial` (6 názvů událostí místo 5) a nová pole.

## Impact

- `src/shared/Tutorial.luau` (nový): logika kroků bez Roblox API, vstupem je jen pohled klienta (`GameLogic.view`), stav u stolu a splněné kroky.
- `src/shared/Progress.luau`, `ProfileCore.luau`: pole `tutorial` a `tutorialSteps`, spojení při uložení, zapnutí u nového hráče, souhrn pro klienta.
- `src/server/ProfileService.luau` (nebo `MatchService`): nový vzdálený úkon od klienta (splněný krok, zavření, zapnutí z Nastavení) s ověřením typů a četnosti, konec tutoriálu po první dohrané partii.
- `src/shared/Measure.luau`, `src/server/MeasureService.luau`, `Config.MEASURE`: událost `Tutorial`.
- `src/client/TutorialView.luau` (nový): věta s křížkem, šipka na obrazovce a šipka nad židlí ve světě, svícení políček.
- `src/client/Main.client.luau`, `MatchMessages`, `MatchPanel`, `BoardFlat`, `Board3D`/`SeaSurface`, `SettingsView`: napojení.
- `src/client/lang/cs.luau`, `en.luau`: texty kroků a tlačítka v Nastavení.
- `Config.luau`: časy a velikosti ukazatele (`Config.TUTORIAL`).
- `tests/tutorial.luau` (nový), `tests/scenare.json`, `docs/mereni.md`, `docs/plan.md`.
