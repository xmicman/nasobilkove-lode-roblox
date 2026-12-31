## Context

`MatchPanel` kreslí při rozmísťování mřížku 3 × 2: Otočit, Náhodně, Začít znovu / Vzít loď zpátky, Hotovo, odpočet. Před startem místo Hotovo a odpočtu nic. Tlačítka Clear a Undo jsou dnes jen neaktivní (`setEnabled(..., anyShip)`). `MatchMessages.buttons` popisuje stejná tlačítka pro testy a simulaci a k neaktivním přidává „(neaktivní)“.

## Goals / Non-Goals

**Goals:**
- Bez položené lodi a po Hotovo nejsou Začít znovu a Vzít loď zpátky vidět.
- Nic jiného se na panelu neposune.

**Non-Goals:**
- Schovávat jiná neaktivní tlačítka (Hotovo, Otočit bez lodi, Vystřelit). Hotovo zůstává vidět, protože ukazuje cíl rozmísťování.
- Měnit server.

## Decisions

- **Místo zůstane prázdné.** `Visible = false` u Clear a Undo, mřížka se nepřepočítá. Kdyby se tlačítka přeskupila, první položená loď by pod prstem posunula Hotovo. Alternativa „přeskupit“ je zamítnutá.
- **Pravidlo je jedno pro klienta i testy.** `anyShip = shipsPlaced > 0 and not placingDone` se už počítá v `MatchPanel` i `MatchMessages`. Z „aktivní“ se stává „vidět“: `MatchMessages.buttons` tlačítka vynechá, místo aby je značil neaktivní.
- **Server beze změny.** `TableMatch` úkony `clear` a `undo` bez lodí nic neudělá a po Hotovo je odmítá. Podvržené úkony hlídají stávající testy.

### Invarianty

Změna se týká jen viditelnosti dvou tlačítek. Matematiky (M1 až M8) se nedotkne. Férovosti (F1 až F3) také ne: server dál rozhoduje a klient nedostane nic nového. Z učení se týká U3 a U4 jen nepřímo: žádný nový text a střílení se nemění.

## Risks / Trade-offs

- [Dítě nemusí vědět, že jde loď vrátit] → tlačítka se objeví hned s první lodí, kdy už dávají smysl. Klepnutí na loď ji zvedne i bez nich.
- [Prázdné místo v panelu vypadá jako díra] → panel má i dnes volná místa před startem. Kdyby vadilo, řeší se v ruční zkoušce.
