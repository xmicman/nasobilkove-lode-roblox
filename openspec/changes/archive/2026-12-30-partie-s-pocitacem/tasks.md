# Tasks

## 1. Čistá logika a testy
- [x] 1.1 `Config`: `BOT_DELAY = 1.5`, `FIRE_COOLDOWN = 0.5`, `ACTION_COOLDOWN = 0.1`
- [x] 1.2 `src/shared/Placement`: `tap` (položení další délky, zvednutí lodě, odmítnutí dotyku) a `blocked` (políčka s křížkem)
- [x] 1.3 `src/shared/Hints`: opakovaný součet („6 řad po 5“, „5 + 5 + 5 + 5 + 5 + 5“) a soused („od souseda 24: 24 + 4“)
- [x] 1.4 Testy `Placement` a `Hints` v Lune: scénáře ze specifikace (loď na [5,9], křížky kolem [5,5]–[5,6], zvednutí lodě, soused [4,6] → [4,7]), spouští se z `tests/run.luau`
- [x] 1.5 `BoardModel`: obtížnost stolu (hodnoty políček, mezisoučty, výsledek v cíli) a zásahy s vodou, rozšířit `tests/board.luau` o lehký, střední a těžký stůl

## 2. Partie na serveru
- [x] 2.1 `TableService`: atribut `Level` na stole (výchozí 1) a signál, když se sedadlo uvolní
- [x] 2.2 `MatchService`: `Remotes.MatchAction` a `Remotes.MatchState`, ověření akce, typů a četnosti pro každého hráče
- [x] 2.3 Založení partie jen pro hráče, který sedí sám, počítač rozmístí hned, odpočet 90 s s doplněním lodí
- [x] 2.4 Rozmístění přes `Placement`, Náhodně a Hotovo, los začínajícího
- [x] 2.5 Výstřel hráče přes `GameLogic.fire` s kódem chyby, tah počítače po `BOT_DELAY` s kontrolou generace partie
- [x] 2.6 Konec partie, Hrát znovu a zrušení partie při odchodu, obnovení postavy nebo odpojení
- [x] 2.7 Posílání stavu: jen `GameLogic.view` a doplňující čísla. Test v Lune, že pohled během souboje neobsahuje `foeShips`.

## 3. Obrazovka na klientovi
- [x] 3.1 `Texts`: všechny nové věty, převod chybových kódů na věty, `whyMissing` u čísla mimo tabulku
- [x] 3.2 `Board3D`: lodě a křížky na vlastní desce, zásah, voda a potopená loď na obou deskách, klepnutí na vlastní desku
- [x] 3.3 `BoardFlat`: vlastní moře při rozmístění, moře soupeře na tahu, schování mřížky, když hraje počítač
- [x] 3.4 `MatchPanel`: Hrát s počítačem, Směr, Náhodně, Hotovo a odpočet
- [x] 3.5 `MatchPanel`: klávesnice 0–9, Smazat a Vystřelit (aktivní jen na tahu), fyzická klávesnice, kontrola čísla proti zamířenému políčku
- [x] 3.6 `MatchPanel`: nápověda podle stolu, zpráva, poslední výstřely obou (žlutě a fialově, zásah červeně)
- [x] 3.7 `MatchPanel`: konec partie s výsledkem, počtem výstřelů, Hrát znovu a Odejít
- [x] 3.8 `Main.client.luau`: napojení na `MatchState` a `MatchAction`, rozvržení na počítači i telefonu
- [x] 3.9 Zvýraznění políček posledního výstřelu na obou mořích (žlutě hráč, fialově počítač), krátké zablikání po dopadu, ve 3D i na ploché mřížce

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 4.2 Studio, počítač: celá partie na straně 1 i 2, výhra i prohra, Hrát znovu, odchod uprostřed souboje
- [x] 4.3 Studio: nechat vypršet čas rozmístění s jednou položenou lodí, vystřelit 13 a podruhé 24, zadat špatný výsledek u zamířeného políčka
- [x] 4.4 Studio: atribut `Level` 1, 2 a 3 a kontrola nápovědy podle scénářů ze specifikace
- [x] 4.5 Device Simulator 667 × 375 na šířku i na výšku: celá partie bez překrývání ovládání
- [x] 4.6 Skutečný telefon: celá partie prstem, zapsat, co bylo nepohodlné

## Poznámky ze zkoušek na telefonu

- 4.5 nahrazena skutečným telefonem na výšku (video 30. 12. 2026), poloha na šířku se znovu vyzkouší po přepracování moře.
- „Super-bomba!“ se ukazuje skoro u každého čísla a nemá žádný efekt. Řeší se se změnou efektů.
- Zprávy počítače jsou na telefonu dlouhé (dvě rovnosti, výsledek a tah v jedné zprávě). Řeší se s lehkým stolem.
- Skok u stolu zvedne hráče od stolu. Zatím ponecháno podle specifikace hraci-stul.
