# Tasks

## 1. Pravidla (src/shared)

- [x] 1.1 `ComputerCaptain.luau`: seznam aspoň 8 jmen, `pick(random)` a `display(name)` s „(AI)“ na konci.
- [x] 1.2 `TableMatch`: když strana dostane `bot = true` (nová hra s počítačem, odchod v souboji, třetí propadnutí), vybere se jí jméno a uloží do `sides[side].name`.
- [x] 1.3 `TableSign`: pole `bots` a `names` ve stavu, `computerSeats(status)` i v podpisu. `TableMatch.publish` pole vyplní: fáze `placing` nebo `battle`, strana je počítač a hráč na ní nesedí.
- [x] 1.4 `tests/scenare.json` (`cedulka`): ke stavům přidat `postava` a nové stavy: odchod v souboji dvou hráčů, za hráče hraje počítač a hráč sedí, konec partie. Ověřit v `tests/lobby.luau`.

## 2. Simulace

- [x] 2.1 `tests/sim/World.luau`: sedadlo s postavou počítače nejde obsadit, jako v Robloxu.
- [x] 2.2 `tests/simulace.luau`: průchody ze scénářů specifikace:
  - hra s počítačem, postava na `Seat2`, jiný hráč si nesedne;
  - odchod v souboji dvou hráčů, postava na odešlém sedadle;
  - zrušení při rozmísťování;
  - konec partie bez postavy;
  - třetí propadnutí: postava až po odchodu;
  - jméno se během partie nemění;
  - posazení postavy nevyvolá další změnu stavu.

## 3. Server

- [x] 3.1 `TableService`: šablona postavy (R15 z `HumanoidDescription`, jen barvy) a `setStatus` podle `computerSeats` posadí, pojmenuje a odstraní postavy. Animace sezení, díly bez kolizí. Když šablona selže, `Seat.Disabled`.
- [x] 3.2 Po každé skupině `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 4. Ruční zkouška ve Studiu

- [x] 4.1 Jeden hráč: Hrát s počítačem, postava se jménem s „(AI)“ sedí naproti a deska je celá vidět. Po konci partie postava zmizí. Při odchodu během rozmísťování zmizí taky.
- [x] 4.2 3 Players: dva hrají spolu a jeden v souboji odejde. Na jeho místě sedí postava a odešlý ani třetí hráč si tam nesedne. Po konci partie je sedadlo volné.
- [x] 4.3 Device Simulator 667 × 375 na šířku i na výšku (přeneseno z lobby): plynulá chůze přes lávku, cedulky a jméno postavy čitelné, u stolu se nic nezměnilo.
