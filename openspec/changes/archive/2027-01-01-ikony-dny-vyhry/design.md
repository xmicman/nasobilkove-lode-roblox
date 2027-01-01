## Context

`AlbumView` skládá pravý sloupec alba (`Objevy`) z řádků objevů, textu denního úkolu (`DenniUkol`, 15 % výšky) a řádku `Statistika` (7,5 % výšky) s textem `Texts.days · Texts.wins`. Mince vedle tlačítka Album jsou žlutá pilulka (`UiTheme.fill(pill, "coin")`) s mincí z tvarů (kruh s obrysem) a číslem s obrysem. Čísla formátuje `Texts.formatNumber` (česky mezery, anglicky čárky po tisících).

## Goals / Non-Goals

**Goals:** počty dnů a výher nápadné a srozumitelné jako ikona s číslem, stejný styl jako mince, čitelné na telefonu.

**Non-Goals:** nové údaje, změna ukládání, štítky mimo album.

## Decisions

- **Nový modul `StatBadge`:** `StatBadge.new(parent, kind, icon)` vrátí štítek s `set(number, caption)`.
  - Pozadí `UiTheme.fill` druhu `helper` (modrá) pro dny a `coin` (zlatá) pro výhry, zaoblené rohy.
  - Vlevo čtvercová ikona přes 70 % výšky štítku. Vpravo nahoře velké číslo (`FONT_BIG`, obrys jako mince), pod ním popisek (`FONT_TEXT`, menší).
  - Velikost písma přes `TextScaled` s `UITextSizeConstraint`, aby se štítek přizpůsobil výšce řádku na telefonu i počítači.
- **Ikony z tvarů, ne emoji:** emoji vypadají na každém zařízení jinak a s obrysem písma se kreslí špatně. Mince je už teď z tvarů.
  - Kalendář: bílý zaoblený čtverec s barevným pruhem nahoře, dvěma kroužky a zelenou fajfkou ze dvou otočených obdélníků.
  - Pohár: zlatá miska (zaoblený obdélník se zaoblenými spodními rohy), dvě ucha (kroužky s obrysem), nožka a podstavec.
- **Rozložení:** `Statistika` se z textu změní na rámeček s `UIListLayout` na šířku, dva štítky po polovině šířky s mezerou 6 bodů. Výška řádku z 7,5 % na 11 % výšky sloupce, denní úkol z 15 % na 13 %, aby se sloupec vešel. Na telefonu 667 × 375 je to asi 28 bodů na štítek, číslo zabere 60 % výšky.
- **Texty:** `STAT_DAYS` („splněné dny“ / „days done“) a `STAT_WINS` („výhry“ / „wins“). `Texts.days` a `Texts.wins` zůstávají jen pokud je používá jiné místo, jinak se odstraní i s testem.

- **Písmo štítku pevně podle výšky:** `TextScaled` zmenšoval krátké číslo („2“) na drobné písmo. Číslo má polovinu výšky štítku (16 až 40 bodů), popisek 22 % (11 až 18 bodů), stejně jako pevné písmo pilulky s mincemi.
- **Vysvětlivka vzácností pryč:** rámeček `Vzacnost` a text `rarityReason` se odstraní. Barvy karet zůstávají, důvod vzácnosti ukazuje detail karty (`cardWhy`). Na šířku sloupec objevů začíná hned pod záhlavím, na výšku hned pod kartami.
- **Odsazení úvodní věty:** mezera pod záhlavím 14 bodů (telefon 8), mezi větou a kartami 12 bodů (telefon 8). Dotyková plocha karty zůstává aspoň 44 bodů.

## Server a klient

Jen klient. Počty dnů a výher už klient dostává v souhrnu postupu (`completedDays`, `wins`), nic nového neposílá server.

## Invarianty

Týká se jen zobrazení vlastního postupu hráče. Texty nehodnotí dítě (jen počty), nic o soupeři ani o jiných hráčích se neukazuje.

## Risks / Trade-offs

- Na telefonu je štítek nízký a popisek malý. Zmírnění: minimální písmo 9 bodů, ruční zkouška na 667 × 375.
- Pohár z tvarů může vypadat hrubě. Zmírnění: jednoduchý tvar s obrysem jako mince, v ručním testu se posoudí.
