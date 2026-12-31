# jazyk Specification

## Purpose

Hra česky a anglicky: volba jazyka v Nastavení, výchozí jazyk podle Robloxu, jazyk každého hráče zvlášť a úplný překlad všech textů včetně textů ve světě.

## Requirements

### Requirement: Volba jazyka
V okně Nastavení SHALL být řádek Jazyk s tlačítky „Čeština“ a „English“, každý název ve svém jazyce a stejný v obou jazycích hry. Zvolený jazyk MUST platit hned, bez nového připojení, i uprostřed partie. Rozepsané číslo, zamíření ani stav partie se přepnutím MUST NOT změnit.

#### Scenario: Přepnutí během partie
- **WHEN** hráč česky míří na [6,5] na středním stole a v Nastavení zvolí English
- **THEN** panel hned ukazuje anglické texty, dál 6 × 5 = ? a 5 × 6 = ?, a okno nabízí „Čeština“ a „English“

#### Scenario: Příklady stejné
- **WHEN** hráč v angličtině vystřelí 30 a zasáhne jedno políčko
- **THEN** výpis výstřelů ukazuje „5 × 6“ a „6 × 5“ stejně jako v češtině

### Requirement: Výchozí jazyk
Dokud hráč jazyk ručně nezvolil, SHALL se určit z jazyka Robloxu a zařízení: když jeden z nich začíná na „cs“ nebo „sk“, je hra česky, jinak anglicky. Ruční volba MUST mít vždy přednost, uložit se k postupu hráče a platit i příště a na jiném zařízení.

#### Scenario: Slovenský Roblox
- **WHEN** se poprvé připojí hráč s jazykem Robloxu „sk-sk“
- **THEN** hra je česky

#### Scenario: Německé zařízení
- **WHEN** se poprvé připojí hráč s jazykem Robloxu i zařízení „de-de“
- **THEN** hra je anglicky

#### Scenario: Ruční volba přednost
- **WHEN** hráč s českým Robloxem zvolí English a druhý den se připojí z jiného zařízení
- **THEN** hra je hned anglicky

### Requirement: Jazyk každého hráče
Každý hráč SHALL vidět hru ve svém jazyce nezávisle na ostatních. Server MUST posílat klientovi jen kódy, čísla a jména a texty MUST skládat až klient. Texty viditelné ve světě (cedulky u stolů, stany na ostrůvcích, nadpisy tabule se žebříčkem a jméno postavy počítače) SHALL každý hráč vidět ve svém jazyce.

#### Scenario: Dva jazyky u stolu
- **WHEN** hráč na `Seat1` hraje česky, hráč na `Seat2` anglicky a `Seat2` vystřelí 12 do vody
- **THEN** `Seat1` vidí „Soupeř vystřelil číslo 12. Jen voda. Jsi na tahu!“ a `Seat2` anglickou zprávu o svém výstřelu

#### Scenario: Cedulka
- **WHEN** u stolu sedí jeden hráč a čeká a kolem jde hráč s angličtinou a hráč s češtinou
- **THEN** jeden vidí na cedulce anglický text, druhý „Čeká hráč. Přisedni si!“

#### Scenario: Postava počítače
- **WHEN** za stranu hraje počítač s českým jménem „Kapitán Kosatka (AI)“
- **THEN** hráč s angličtinou vidí nad postavou anglické jméno s „(AI)“

### Requirement: Úplný překlad
Oba jazyky SHALL mít stejnou sadu textů a žádný MUST NOT chybět ani být prázdný. To platí i pro množná čísla, názvy stolů, vzácnosti karet, objevy, barvy moře, chybové zprávy a vysvětlení čísla mimo tabulku. Anglické texty MUST být krátké a nikdy nehodnotit dítě. Žádný text MUST NOT obsahovat zápis se dvěma rovnítky.

#### Scenario: Množné číslo
- **WHEN** hráč v angličtině zasáhne jedním výstřelem jedno a pak dvě políčka
- **THEN** zprávy znějí „You fired number 24. 1 hit!“ a „You fired number 30. 2 hits!“

#### Scenario: Číslo mimo tabulku
- **WHEN** hráč v angličtině napíše 13 na středním stole
- **THEN** hra vysvětlí anglicky, že 13 jde složit jen jako 1 × 13, bez hodnocení

#### Scenario: Kontrola sad
- **WHEN** se spustí `lune run tests/run`
- **THEN** test ověří, že čeština a angličtina mají stejné klíče a typy a žádný text není prázdný
