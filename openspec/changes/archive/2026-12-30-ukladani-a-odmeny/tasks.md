# Tasks

## 1. Pravidla postupu
- [x] 1.1 `Config`: `PROFILE_STORE` „Progress_v1“, `PROFILE_SAVE_SECONDS` 60, `PROFILE_RETRY` 10. `lune run tests/run` projde.
- [x] 1.2 `src/shared/Progress.luau`: `new`, `shot`, `win`, `addGain`, `merge`, `sanitize`. Scénáře do nové části `postup` v `tests/scenare.json`:
  - zásah 24 na středním stole za 40 mincí a karta 24;
  - voda 49 bez karty;
  - opakovaná karta a objev;
  - výhra na těžkém stole za 150;
  - denní úkol 15, 15, 40, 50 a 15, 40, 21;
  - splnění podruhé týž den;
  - nový den;
  - sloučení 500 + 40;
  - sanitizace poškozených dat.
  
  Testy projdou.
- [x] 1.3 `MatchView`: `extras.rewards` jen ve fázi `finished`, bez odměn soupeře. Rozšířit `tests/matchview.luau`. Testy projdou.

## 2. Server
- [x] 2.1 `src/server/ProfileService.luau`:
  - načtení s opakováním;
  - `delta` do načtení;
  - uložení přes `UpdateAsync` s `merge`;
  - průběžné uložení, `PlayerRemoving` a `BindToClose`;
  - jedno `warn` bez přístupu k API.
  
  `Main.server` ji spustí. `rojo build` projde.
- [x] 2.2 `Remotes.Progress` a `Remotes.ProgressRequest` s limitem četnosti. Posílá se stav jen danému hráči. `rojo build` projde.
- [x] 2.3 `MatchService`:
  - po výstřelu člověka `ProfileService.shot` a souhrn do `match.gains[side]`;
  - výhra člověka bez náhrady počítačem přes `ProfileService.win`;
  - uložení po konci partie;
  - `rewards` v pohledu.
  
  Výstřely počítače se nezapočítávají. `rojo build` projde.

## 3. Klient
- [x] 3.1 `Texts` a `tests/texts.luau`:
  - objevy s popisy;
  - vzácnosti;
  - mince se skloňováním (1 mince, 2 mince, 5 mincí);
  - řádek souhrnu;
  - denní úkol, splněné dny, výhry, Album, Zavřít.
  
  Testy projdou.
- [x] 3.2 `EndBanner`: řádek s odměnami, zalomení na telefonu. `rojo build` projde.
- [x] 3.3 `src/client/AlbumView.luau`:
  - tlačítko s mincemi;
  - okno s 42 kartami, objevy, denním úkolem, dny a výhrami;
  - rozložení na šířku pro telefon;
  - zavření tlačítkem i při usednutí.
  
  `Main.client` ho ukáže jen mimo stůl. `rojo build` projde.

## 4. Zkouška
- [x] 4.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.
- [ ] 4.2 Studio bez přístupu k API: partie i souhrn fungují, ve výstupu je jen jedno upozornění, dítě nic nevidí. Odloženo: ověří změna `automaticke-testy`, vzhled na telefonu ruční kontrola později.
- [x] 4.3 Studio s Enable Studio Access to API Services:
  - partie s počítačem, souhrn s mincemi, novou kartou a objevem;
  - album po odchodu od stolu;
  - zastavit test, spustit znovu a postup zůstane.
- [ ] 4.4 Studio, 2 Players: každý vidí v souhrnu jen své odměny. Při odchodu soupeře a výhře dohrané počítačem za odešlého nemá nikdo nic navíc. Odloženo: ověří změna `automaticke-testy`, vzhled na telefonu ruční kontrola později.
- [x] 4.5 Denní úkol: tři čísla dnešní řady splní úkol jednou, souhrn ukáže +100 mincí a album „Dnešní úkol je splněný.“
- [ ] 4.6 Device Simulator 667 × 375 a skutečný telefon (po Publish): album bez posouvání, tlačítka jdou trefit, souhrn se vejde. Odloženo: ověří změna `automaticke-testy`, vzhled na telefonu ruční kontrola později.
