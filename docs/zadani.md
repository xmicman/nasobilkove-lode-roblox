# Zadání: Násobilkové lodě

Nahrazuje původní zadání. Vychází z webového prototypu, který je v `reference/prototyp.html`.

## 1. O co jde
Dva hráči si sednou ke stolu a hrají lodě na násobilkové tabulce 10 × 10. Místo souřadnic střílí čísla: 24 zasáhne všechna políčka, kde řádek × sloupec = 24. Hra je pro děti od 7 let a procvičuje s nimi tři věci:
- násobení je opakované sčítání,
- na pořadí nezáleží (4 × 6 = 6 × 4),
- jedno číslo má víc rozkladů.

## 2. Pravidla
| Oblast | Pravidlo |
|---|---|
| Mřížka | 10 × 10, políčko má hodnotu řádek × sloupec |
| Lodě | délky 3, 2 a 2, rovně, nesmějí se dotýkat ani rohem |
| Rozmístění | 90 sekund, chybějící lodě se doplní náhodně |
| Začátek | začínajícího losuje server |
| Výstřel | zasáhne všechna políčka s daným součinem |
| Opakování | každý hráč smí každé číslo použít jednou |
| Neplatný výstřel | tah nestojí, hra vysvětlí proč |
| Super-bomba | číslo, které je v tabulce aspoň třikrát, bez omezení počtu |
| Výhra | první potopí všech 7 políček |

Přesné chování je v `openspec/specs/pravidla-partie` a v `tests/scenare.json`.

## 3. Stoly
Obtížnost patří ke stolu, ne k hráči. Oba u stolu mají stejnou nápovědu i násobek mincí.

| Stůl | Nápověda | Mince |
|---|---|---|
| Lehký | všechna čísla jsou vidět | 1× |
| Střední | opakovaný součet a soused | 2× |
| Těžký | jen příklad, počítá se zpaměti | 3× |

- V lobby je víc stolů od každé obtížnosti. U stolu je vidět, jestli tam někdo čeká.
- Kdo sedí sám, může hrát proti počítači.
- Když soupeř odejde během souboje, dohraje za něj počítač. Při rozmísťování se partie zruší a hráč zůstane sedět.
- Odveta se hraje u stejného stolu.

## 4. Průběh partie
1. **Usednutí.** Kamera najede nad tvoje moře, soupeřovo zakrývá mlha.
2. **Rozmístění.** Loď se bere z mola u stolu, na telefonu stačí klepnout. Políčka, kam už loď nesmí, mají křížek. Vidíš, jaká čísla pod lodí budou.
3. **Souboj.** Mlha se rozestoupí. Klepnutím na políčko míříš, zadáš výsledek a vystřelíš. Rakety letí přes stůl, super-bomba posílá černé bomby.
4. **Výsledek.** Po dopadu se mihne zrcadlo a číslo se odrazí ze 4 × 6 na 6 × 4. Zásah hoří, potopená loď ztmavne.
5. **Konec.** Zobrazí se zbylé lodě soupeře, mince, nové karty a objevy. Pak Hrát znovu, nebo Odejít.

## 5. Míření a nápověda
Po klepnutí na políčko 6 × 5:
- pruh zvýrazní řádek a sloupec jen k políčku, obdélník mezi nimi zůstane barevný,
- velký příklad v obou pořadích pod sebou: 6 × 5 = ? a 5 × 6 = ?,
- zvlášť nápověda: 6 řad po 5, 5 + 5 + 5 + 5 + 5 + 5, v mřížce mezisoučty 5, 10, 15, 20, 25, ?,
- vedle zásahu 24 navíc „od souseda: 24 + 6“.

Směr součtu se losuje a klepnutím na druhý příklad se přepne. V prvním řádku a sloupci je pevný, aby bylo co sčítat (1 × 7 = 1 + 1 + 1 + 1 + 1 + 1 + 1). Příklad 6 × 6 se ukáže jen jednou.

Když hráč míří na 6 × 5 a zadá jiné číslo než 30, hra ho nechá počítat znovu a tah mu zůstane. Míření zruší druhým klepnutím.

## 6. Obrazovka
- **Počítač:** 3D stůl, kamera šikmo za hráčem, soupeřovo moře před soupeřem. Klávesnice vpravo, příklad a nápověda vlevo.
- **Telefon:** při míření plochá mřížka přes obrazovku. Na šířku je mřížka vlevo a ovládání vpravo, na výšku pod sebou. 3D pohled zůstává pro start, let raket a konec.
- **Poslední výstřely:** já žlutě, soupeř fialově. Příklady v obou pořadích pod sebou, výsledek vpravo přes oba řádky, příklad, který trefil, červeně.
- Zásah a voda se liší tvarem, nejen barvou. Dotykové plochy mají aspoň 44 px, políčka mřížky co největší.

Vzhled je na obrázcích v `reference/`, barvy a modely v `assets/models/`.

## 7. Odměny
| Co | Kolik |
|---|---|
| Zásah | 10 mincí × násobek stolu |
| Výhra | 50 mincí × násobek stolu |
| Denní úkol | 100 mincí |
| Každý sedmý splněný den | dalších 300 mincí |

- **Album:** 42 karet, jedna za každé číslo tabulky. Kartu dá první zásah tímto číslem. Vzácnost podle počtu výskytů: 4× běžná, 3× neobvyklá, 2× epická, 1× legendární. Vzácnost se ukáže až po získání, jinak by prozradila nejlepší schovky.
- **Objevy:** zrcadlo, čtverec, trojice, proužek, soused, dvojitý zásah. Hra je pojmenuje až po partii. Každý má svůj odznak, zatím jen ve hře v albu, ne odznak Robloxu na profilu.
- **Denní úkol:** vystřel 3 různá čísla z dnešní řady násobilky. Řady se střídají 2, 5, 3, 4, 6, 9, 7, 8, den se počítá v UTC. Vynechaný den nic nemaže.
- **Barvy moře** za mince: Bonbony 200, Korálový útes 600, Perleť 1500. Mění jen vzhled.
- **Žebříček:** výhry a mince.

Výhra nad počítačem se odměňuje stejně jako nad hráčem.

## 8. Bezpečnost a soukromí
- Server ověřuje každý vstup a posílá jen `GameLogic.view`.
- Ukládají se jen karty, objevy, mince, výhry, barvy, splněné dny, nastavení a stav tutoriálu (`openspec/specs/postup-hrace`).
- Hra nepotřebuje chat ani volný text.

## 9. Rozhodnuto
| Otázka | Rozhodnutí |
|---|---|
| Limit na tah, aby nikdo neblokoval stůl | jen v partii dvou hráčů: bez odpočtu, po 60 sekundách upozornění, po dalších 60 tah propadne, po třetím propadnutí dohraje počítač (`openspec/specs/prubeh-partie`) |
| Počet stolů | tři lehké, dva střední a dva těžké, 7 stolů se 14 místy, limit 12 hráčů na server (`openspec/specs/lobby`) |
| Angličtina | čeština a angličtina, volba v Nastavení, texty v `src/client/lang` (`openspec/specs/jazyk`) |

## 10. K rozhodnutí
| Otázka | Návrh |
|---|---|
| Vyrovnání šancí dospělého a dítěte | zatím nic |
