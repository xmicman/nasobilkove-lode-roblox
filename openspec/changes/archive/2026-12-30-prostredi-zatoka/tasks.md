# Tasks

## 1. Model a server
- [x] 1.1 Zkontrolovat, že `assets/models/zatoka.model.json` je v projektu a `rojo build` projde; `CanQuery` vypnuté ve skupinách `Drobnosti` a `Strom`, kolize zůstává
- [x] 1.2 Zjistit, jestli je ve `Workspace` ve Studiu ručně postavený `GameTable`: není, stůl staví server
- [x] 1.3 Nová čísla do `Config.luau`
- [x] 1.4 `EnvironmentService`: postavit zátoku, vypnout cizí `SpawnLocation`, spustit v `Main.server` před stolem

## 2. Klient
- [x] 2.1 `EnvironmentController`: den, noc, přechod a zrušení rozjetého přechodu, `setFewerEffects` (bez přechodu a bez pohybu)
- [x] 2.2 Napojit v `Main.client`: noc podle `payload.tableLevel` (bez pohledu den, během `placing` a `battle` beze změny), den po odchodu a obnovení postavy, přepínač Efekty
- [x] 2.3 Lampiony a světlo majáku v noci
- [x] 2.4 Pomalý pohyb mraků a lampionů, zastavit, když hráč sedí

## 3. Zkouška
- [x] 3.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 3.2 Studio, počítač:
  - začátek na písku: postava se objeví na `Start` a dopadne na písek, nepropadne;
  - dojít k oběma židlím, obejít celý okraj i se skákáním;
  - sednout na obě strany při `Level` 1, 2 a 3;
  - na zvednutém stole sedí kamera, let střel, plameny i mlha a funguje i Hrát znovu;
  - změna `Level` během souboje den a noc nepřepne;
  - v noci jsou lodě, vraky, plameny a mlha dobře vidět;
  - „Efekty: méně“: nic se nehýbe, noc a den hned, lampiony a maják svítí, platí i po odchodu
- [x] 3.3 Studio, dva hráči (Test, 2 Players): jeden u těžkého stolu vidí noc, druhý na ostrůvku den
- [x] 3.4 Device Simulator 667 × 375 na šířku i na výšku: plochá mřížka i 3D stůl, ve dne i v noci
- [x] 3.5 Skutečný telefon: plynulost proti předchozí verzi a čitelnost noci při polovičním jasu
