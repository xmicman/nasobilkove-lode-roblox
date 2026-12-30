# Design

## Context
Dnes se od stolu odchází třemi cestami a všechny skončí v `TableService`, který sleduje `Seat.Occupant`:
- tlačítko Odejít volá v `Main.client` funkci `leaveSeat`, která nastaví `Humanoid.Sit = false` a `Humanoid.Jump = true`,
- skok z mezerníku nebo z tlačítka skoku na telefonu, kdy Roblox hráče sám zvedne,
- obnovení postavy nebo odpojení, kdy `TableService.release` zničí `SeatWeld`.

Když se sedadlo uvolní, `MatchService` partii zruší. Specifikace `hraci-stul` dnes uvádí vyskočení jako platný odchod a `prubeh-partie` ho má ve scénáři zrušení.

## Goals / Non-Goals

**Goals:**
- Skok u stolu nikdy neukončí partii, na počítači ani na telefonu.
- Jediný úmyslný odchod je Odejít, během partie s potvrzením.
- Po odchodu se skok vždy vrátí, i po obnovení postavy a odpojení.

**Non-Goals:**
- Změna kamery, rozvržení obrazovky a průběhu partie.
- Ochrana proti tomu, aby hráče od stolu odstrčila jiná postava. Sedadlo drží `SeatWeld`.

## Decisions

**Skok vypíná server.** `TableService` při obsazení sedadla nastaví humanoidovi `JumpHeight` i `JumpPower` na 0 a původní hodnoty si uloží do atributů humanoida. Při uvolnění sedadla je vrátí, pokud humanoid ještě existuje. S nulovým skokem Roblox na telefonu tlačítko skoku sám schová a mezerník hráče nezvedne. Hodnoty humanoida server replikuje, takže to platí i pro klienta. Obnovená postava má nového humanoida s výchozím skokem, a nic se proto vracet nemusí.

Alternativa: na klientovi přes `ContextActionService` přebít akci skoku. Zamítnuto, protože tlačítko skoku na telefonu by zůstalo vidět a nedělalo by nic.

Riziko: pokud by nulový skok nestačil k tomu, aby `Humanoid.Jump` hráče nezvedl, klient navíc vypne stav `Jumping` přes `Humanoid:SetStateEnabled` a při odchodu ho zapne. Ověří se hned v prvním úkolu.

**Odchod řeší server.** Odejít pošle novou akci `leave` přes stávající `MatchAction`. Server ověří, že hráč u stolu sedí, a zničí jeho `SeatWeld` stejnou cestou jako dnes `release` při obnovení postavy. Akce spadá pod stávající `ACTION_COOLDOWN`. `leaveSeat` v `Main.client` přestane nastavovat `Humanoid.Jump`, protože se nulovým skokem nic nestane, a jen pošle `leave`.

**Potvrzení je na klientovi.** Je to jen otázka pro hráče, server o ní neví. `BoardFlat` dostane malý dialog nad panelem se dvěma tlačítky: Odejít vlevo a Zůstat vpravo, Zůstat je výraznější. Dialog se ukáže, když je fáze `placing` nebo `battle`. Ve fázi `idle` a `finished` Odejít odejde hned. Když během otevřené otázky partie skončí nebo přijde nový stav, otázka zůstane a platí pro nový stav: při potvrzení po konci partie se prostě odejde.

**Texty** v `Texts.luau`: `LEAVE_CONFIRM = "Opravdu odejít? Partie skončí."`, `LEAVE_YES = "Odejít"`, `LEAVE_NO = "Zůstat"`. Nehodnotí dítě a nestraší.

## Risks / Trade-offs
- **Nulový skok nemusí stačit.** Viz rozhodnutí výše, druhá pojistka je na klientovi.
- **Ručně postavený stůl** nemusí mít sedadla typu `Seat`. Dnešní kód s tím už počítá, změna se ho netýká.
- **Hráč může zůstat sedět i bez partie** a nemá jak skočit. To je v pořádku, Odejít je vždy vidět.
