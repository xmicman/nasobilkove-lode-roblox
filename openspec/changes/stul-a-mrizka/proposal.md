# Proposal

## Why
Největší neznámá projektu je, jestli dítě na telefonu pohodlně trefí jedno ze 100 políček. Než se postaví zbytek hry, potřebujeme to vyzkoušet přímo v Robloxu.

## What Changes
- Po spuštění stojí ve světě jeden stůl se dvěma židlemi a dvěma mřížkami. Když ho někdo postavil ručně, použije se ten jeho.
- Hráč si sedne, kamera plynule najede nad stůl a po odchodu se vrátí.
- Klepnutím na políčko v moři soupeře hráč zamíří: zvýrazní se pruhy a ukáže se příklad v obou pořadích.
- Na telefonu se míří na ploché mřížce přes obrazovku, na počítači přímo na 3D stole.
- Do změny nepatří výstřely, lodě, počítač, odměny ani lobby s více stoly.

## Capabilities

### New Capabilities
- `hraci-stul`: stůl ve světě, usednutí a odchod, kamera, mřížka a míření na políčko

### Modified Capabilities
Žádné.

## Impact
- Nové složky `src/server` a `src/client`, dosud prázdné.
- Používá modely `stul`, `zidle`, `policko`, `mireni` a `mezisoucet` z `ReplicatedStorage.Assets`.
- Pravidla v `src/shared` se nemění.
