# Proposal

## Why

Když za počítač hraje prázdné sedadlo, není ze zátoky poznat, kdo u stolu hraje. Hráč si na to sedadlo může sednout a dostane se do matoucího stavu: vidí prázdné moře, může klepat, ale hrát nemůže. Stává se to hlavně po odchodu jednoho ze dvou hráčů během souboje, kdy za něj dohrává počítač. Zjistilo se to při zkoušce lobby se třemi hráči.

## What Changes

- Na sedadle, za které hraje počítač, sedí postava počítače se jménem nad hlavou, například „Kapitán Kosatka (AI)“. Jméno se vybere náhodně ze seznamu na začátku partie a do jejího konce se nemění.
- Postava si sedne při začátku hry s počítačem, po odchodu hráče v souboji dvou hráčů a po odchodu hráče, za kterého už po třetím propadnutí tahu hraje počítač. Zmizí, když partie skončí nebo se zruší.
- Dokud postava sedí, na její sedadlo si nikdo nesedne.
- Přisednutí k rozehrané partii s počítačem tím přestává být možné. Požadavek „Přisednutí k rozehrané partii“ se odstraňuje.
- Do změny nepatří: postava se nehýbe ani nemluví, žádný chat, žádné oblečení z katalogu. Texty ve zprávách dál mluví o „počítači“ a cedulka dál ukazuje „Hraje s počítačem“.

## Capabilities

### New Capabilities
- `pocitac-u-stolu`: postava počítače na jeho sedadle, její jméno a kdy sedí.

### Modified Capabilities
- `prubeh-partie`: odstraňuje se „Přisednutí k rozehrané partii“, protože sedadlo počítače je obsazené.

## Impact

- `src/shared/TableSign.luau` a `src/shared/TableMatch.luau`: stav stolu navíc říká, za kterou stranu hraje počítač a jak se jmenuje.
- Nový `src/shared/ComputerCaptain.luau`: seznam jmen a výběr jména.
- `src/server/TableService.luau`: postaví a posadí postavu počítače, po konci ji odstraní, postavu nepovažuje za hráče.
- `tests/scenare.json`, `tests/lobby.luau`, `tests/simulace.luau`, `tests/sim/World.luau`: nové stavy a průchody.
