# Plán změn

Každý řádek je jedna změna v OpenSpec. Podrobně se rozepisuje až ta, která je na řadě.

| # | Změna | Co půjde vyzkoušet | Stav |
|---|---|---|---|
| 0 | základ | pravidla a odměny procházejí testy | hotovo |
| 1 | `stul-a-mrizka` | sednout si, vidět mřížku a mířit na počítači i telefonu | hotovo |
| 2 | `partie-s-pocitacem` | celá partie proti počítači | hotovo |
| 3 | `odchod-jen-tlacitkem` | skok nezvedne od stolu, Odejít se během partie zeptá | hotovo |
| 4 | `more-misto-bublin` | vodní mřížka místo bublin, radar na těžkém stole, vraky | hotovo |
| 4a | `prepinac-pohledu-na-telefonu` | na telefonu přepnout mezi plochou mřížkou a hraním na 3D stole | hotovo |
| 5 | `lehky-stul-bez-pocitani` | dítě klepne a vystřelí, svítí všechna stejná čísla | hotovo |
| 6 | `strely-a-dopady` | rakety, bomby, voda, výbuch, potopení | hotovo |
| 7 | `zrcadlo-mlha-zvuky` | záblesk úhlopříčky, mlha, zvuky, méně efektů, nápis na konci partie | hotovo |
| 8 | `prostredi-zatoka` | ostrůvek se stromem a majákem kolem stolu, noc u těžkého stolu | hotovo |
| 9 | `hra-ve-dvou` | partie dvou hráčů, odchod soupeře, odveta, limit na tah | hotovo |
| 10 | `ukladani-a-odmeny` | mince, album, objevy, denní úkol přežijí odpojení | hotovo |
| 11 | `automaticke-testy` | simulace celé partie v Lune (Studio MCP později) | hotovo |
| 12 | `barvy-a-zebricek` | barvy moře za mince, žebříček výher a mincí | hotovo |
| 12a | `opravy-z-webu` | bez chatu, česká písmena, efekty na webu, moře na prázdném stole | hotovo |
| 13 | `lobby` | víc stolů v zátoce, stany, molo | hotovo |
| 13a | `pocitac-u-stolu` | postava počítače na jeho sedadle, jméno s (AI) | hotovo |
| 14 | `publikovani` | hra na Robloxu, odznaky, dětské účty | |

Změna 1 je schválně první: největší neznámá je, jestli se na telefonu dá trefit políčko.

Poznámky pro `publikovani`:
- Po publikování restartovat servery. Starší server by při uložení smazal koupené barvy.
- V Creator Hubu vypnout komunikaci (chat je vypnutý i ve hře).
- Dotazník obsahu neměnit: „Mild“ a „Violence (Repeated/Mild)“ odpovídají hře, pro Evropu vychází PEGI 3.
- „Ages 16+“ nevyplývá z dotazníku. Hráče pod 16 let Roblox pustí až po splnění podmínek: ověření totožnosti, dvoufázové ověření, poplatek nebo předplatné a 100 aktivních hráčů 16+ za 60 dní.
- Globální žebříček v seznamu hráčů: zaregistrovat `Wins_v1` nebo `Coins_v1` v Creator Hubu (Active leaderboard).

Další na řadě je `lobby`. Vlastní zvuky se doplní do `Config.SOUNDS` bez nové změny.
