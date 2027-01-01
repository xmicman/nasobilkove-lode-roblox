# Měření hry

Hra měří jen souhrny přes `AnalyticsService` Robloxu. Neposílá jména, ID ani výsledky jednotlivých dětí a nic neodchází mimo Roblox. Posílá jen server publikované hry, ze Studia a z testů se neposílá nic. Výpadek měření hru nezastaví (`pcall`, nové vlákno).

- Kód: `src/shared/Measure.luau` (co a kdy), `src/server/MeasureService.luau` (odeslání), názvy a hodnoty polí v `Config.MEASURE`.
- Kde to najít: Creator Hub → hra → Analytics. Kroky v části **Funnels** (Onboarding), události v části **Custom Events**. Nové události ukáže **View Events** hned, grafy se plní asi 24 hodin.
- Limity Robloxu: 100 názvů vlastních událostí (hra používá 6), 10 trychtýřů (1), 3 pole na událost, 8 000 kombinací hodnot polí (hra má 18), 120 + 20 × CCU událostí za minutu.

## Trychtýř první hry (Onboarding)

Jen u hráče, který přišel s prázdným postupem. Každý krok nejvýš jednou a jen po předchozím, nic se nepřeskakuje.

| Krok | Název | Kdy | Na jakou otázku odpovídá |
| --- | --- | --- | --- |
| 1 | `Prichod` | postup je načtený | Kolik nových hráčů přišlo? Základ pro ostatní kroky. |
| 2 | `Usednuti` | první usednutí ke stolu | Najdou noví hráči stůl a židli? |
| 3 | `PrvniLod` | první položená loď (klepnutím nebo Náhodně) | Pochopí, že mají položit lodě? |
| 4 | `VsechnyLode` | celá flotila položená | Zvládnou rozmístit všechny lodě? |
| 5 | `PrvniVystrel` | první platný výstřel | Přijdou na to, jak se střílí součinem? |
| 6 | `PrvniZasah` | první zásah lodi | Dočkají se prvního úspěchu? |
| 7 | `DohranaPartie` | konec první partie | Vydrží do konce partie? |
| 8 | `DruhaPartie` | začátek druhé partie (po dohrané první) | Chtějí hrát znovu? |

Největší rozdíl mezi dvěma sousedními kroky ukazuje, kde se noví hráči zaseknou.

## Vlastní události (Custom Events)

| Událost | Pole | Hodnota | Na jakou otázku odpovídá |
| --- | --- | --- | --- |
| `ZacatekPartie` | obtížnost, soupeř | 1 | Kterou obtížnost a jakého soupeře si hráči vybírají? |
| `KonecPartie` | obtížnost, soupeř | 1 | Kolik partií se dohraje? Poměr ke začátkům ukazuje, kolik se jich nedohraje. |
| `OdchodUprostred` | obtížnost, soupeř, fáze | 1 | Kde hráči odcházejí: už při rozmísťování, nebo až v souboji? Na které obtížnosti? |
| `ChybnyVysledek` | obtížnost | počet chybných výsledků za partii | Jak těžké jsou příklady na které obtížnosti? Průměr hodnoty na partii. |
| `OtevreniAlba` | žádné | 1 (nejvýš jednou za 10 s) | Zajímá hráče album, karty a barvy moře? |
| `Tutorial` | konec, spuštění | 1 (jednou za každé spuštění tutoriálu) | Dokončí noví hráči tutoriál, nebo ho zavřou? Kolik hráčů si ho pustí znovu z Nastavení? |

Hodnoty polí: `Obtížnost - 1/2/3`, `Soupeř - počítač/hráč` (podle začátku partie), `Fáze - rozmísťování/souboj`, `Konec - dokončený/zavřený/nedokončený`, `Spuštění - nový hráč/Nastavení`.

`Tutorial` posílá server, když tutoriál skončí: dokončený (krok s trefou), zavřený (křížek u věty) nebo nedokončený (konec první dohrané partie, která s tutoriálem začala). Hráč, který odejde ze hry uprostřed tutoriálu, událost nepošle, tutoriál mu běží dál. Trychtýř první hry se kvůli tutoriálu nemění, aby šel porovnat s časem před ním.

`ChybnyVysledek` a `OtevreniAlba` hlásí klient, protože je zná jen on. Server hlášení ověří (hráč té partie, až po konci, jednou za partii, celé číslo 0 až 200) a ve hře nic nemění. Hráč tak může zkreslit jen souhrn, ne hru.

## Na co se žádná událost neposílá

Vestavěné přehledy Robloxu už měří:

- **Vracejí se hráči?** Přehled **Retention** (D1, D7, D30).
- **Jak dlouho hrají a kolik jich je?** Přehled **Engagement** (denní hráči, délka hraní, noví hráči).
- **Odkud přišli?** Přehled **Acquisition**.
- **Chyby a výkon?** Přehledy **Error Report** a **Performance**.
