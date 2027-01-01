## Context

- **Server:** `TableMatch.publish` po každé změně partie pošle stav stolu (`TableSign.Status`) přes `env.onStatus`. `TableService.setStatus` z něj přes `TableSign.computerSeats` zjistí, kde má sedět postava počítače, a postavu posadí nebo odebere.
- **Dnešní chování:** `computerSeats` vrací jméno jen ve fázi `placing` a `battle`. Jakmile partie skončí (`finished`), postava zmizí.
- **Klient:** let rakety trvá `SHOT_FLIGHT` (1 s), efekt doběhne nejpozději za `SHOT_END` (2,2 s), pak se ukáže zpráva o konci.

## Goals / Non-Goals

**Goals:**
- Postava sedí, dokud nedoběhne efekt posledního výstřelu, pak zmizí.

**Non-Goals:**
- Reakce postavy na zásah, animace, změna cedulky nebo efektů.
- Zdržení konce partie: partie skončí hned, mince a postup se uloží hned jako dnes.

## Decisions

- **Server drží postavu o `CAPTAIN_STAY` déle.** `TableMatch` si při konci partie zapíše čas konce. Dokud neuplyne `Config.CAPTAIN_STAY` (3 s), posílá stav s `stays = true` a přes `env.delay(CAPTAIN_STAY)` pak pošle nový stav bez něj. `TableSign.computerSeats` ve fázi `finished` vrátí jména postav jen se `stays`.
- **Proč 3 s:** efekt končí nejpozději za `SHOT_END` 2,2 s, postava má sedět i chvíli po dopadu. `CAPTAIN_STAY` MUST být větší než `SHOT_END`, hlídá to test.
- **Sedadlo zůstane blokované.** `TableService` postavu odebere až podle stavu bez `stays`, takže do té doby na sedadle sedí a nikdo si tam nesedne. Kód `TableService` se nemění.
- **Nová hra během 3 s:** nová partie má vlastní stav, odložené zveřejnění staré partie se porovná s aktuální partií stolu a nic nezmění (stejně jako dnešní kontrola `generation`).
- **Cedulka:** kód cedulky (`TableSign.code`) se podle `stays` nemění. Cedulka po konci ukazuje stejný text jako dnes.

### Co dostane klient

Nic nového. Postava je objekt ve světě, klient ji vidí jako dnes. Stav stolu (`Status`) na klienta nejde.

### Invarianty

- **F2:** `Status` dostane jen příznak `stays`, žádné lodě ani čísla. Pohled hráče (`GameLogic.view`) se nemění.
- **F3:** o tom, kdy postava zmizí, rozhoduje server.
- **M1 až M8, F1, U1 až U4:** pravidla, tahy, mince ani texty se nemění.

## Risks / Trade-offs

- **Hráč chce hned přesednout na místo počítače.** Počká 3 s. Je to krátké a postava u stolu během efektu dává smysl.
- **Efekty „méně“:** efekt skončí hned, postava přesto sedí 3 s. Drobnost, nestojí za rozlišování.
