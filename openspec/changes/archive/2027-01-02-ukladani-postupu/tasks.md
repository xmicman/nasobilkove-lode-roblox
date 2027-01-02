# Tasks

## 1. Testy napřed

- [x] 1.1 `tests/sim/Store.luau`: háček, který během `get` nebo `update` spustí zadanou funkci (souběh načtení a uložení), a počítadlo zápisů pro jeden klíč.
- [x] 1.2 `tests/simulace.luau`: scénáře ze spec `postup-hrace` (pole od novějšího serveru, vypínání s výpadkem, hráč odešel těsně před vypnutím, limit vypínání, denní úkol splněný už dříve, denní úkol dokončený po načtení, karta, kterou už má, nová karta během výpadku, načtení během ukládání) a ze spec `barvy-more` (opakovaná volba nic nezapíše). Ověřit, že `lune run tests/run` teď na nových scénářích selže.
- [x] 1.3 `tests/scenare.json`, sekce `postup`: spojení s neznámým polem a dokončení denního úkolu spojením s novějším dnem (ověřitelné bez simulace).

## 2. Progress

- [x] 2.1 `Progress.FIELDS` (seznam známých polí) a funkce, která k spojenému stavu přidá neznámá pole z uložených dat a ponechá vyšší `version`.
- [x] 2.2 `Progress.shot` s parametrem `known`: před načtením jen zapamatovat číslo dnešní řady, úkol nevyhodnotit, karty a objevy zapsat do stavu, ale ve vráceném zisku je neohlásit. `Progress.track` zapíše karty a objevy do delty i v tomto případě.
- [x] 2.3 `Progress.merge`: dokončit denní úkol spojením i tehdy, když změny přinesou novější den s aspoň `DAILY_SHOTS` čísly a úkol není splněný.
- [x] 2.4 `lune run tests/run` a `rojo build -o build.rbxl`.

## 3. ProfileCore a ProfileService

- [x] 3.1 `Config`: `PROFILE_CLOSE_RETRY = 2` a `PROFILE_CLOSE_SECONDS = 25` s komentářem.
- [x] 3.2 `ProfileCore`: zápis zachová neznámá pole (úkol 2.1 uvnitř `store.update`).
- [x] 3.3 `ProfileCore`: příznaky `loading` a `loadAgain`, načtení a uložení jednoho hráče se nepřekrývají.
- [x] 3.4 `ProfileCore`: seznam `unsaved` pro hráče, kteří odešli s neuloženými změnami, stav `closing` v `saveAll`, při vypínání pokus za `PROFILE_CLOSE_RETRY` bez limitu pokusů, `core.pending()` místo `core.inFlight()`.
- [x] 3.5 `ProfileCore`: `shot` předá `known = entry.loaded`, volba už zvolené barvy nic nezapíše a změněná volba se ukládá přes `scheduleSave`.
- [x] 3.6 `ProfileService`: `BindToClose` čeká na `pending()` nejdéle `Config.PROFILE_CLOSE_SECONDS`.
- [x] 3.7 `lune run tests/run` (všechny nové scénáře projdou, invarianty beze změny), `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 4. Dokumenty

- [x] 4.1 `docs/plan.md`: řádek `13ze | ukladani-postupu` před `publikovani`.

## 5. Ruční zkouška ve Studiu

- [x] 5.1 Na počítači se zapnutým přístupem k API: odehrát partii, odejít a znovu přijít, mince, karty a denní úkol sedí.
- [x] 5.2 V albu několikrát rychle klepnout na Použít u už zvolené barvy: nic se nezmění a ve výstupu není chyba. Zvolit jinou barvu, odejít a znovu přijít: barva zůstala.
- [x] 5.3 Vypnout hru uprostřed partie (Stop) a znovu spustit: získané mince z partie jsou uložené.
- [x] 5.4 Bez přístupu k API: partie i souhrn na konci fungují, ve výstupu je jen upozornění pro vývojáře. (Ve Studiu přeskočeno, ověřuje simulace „Bez úložiště“ v `tests/simulace.luau`.)
- [x] 5.5 V emulátoru telefonu: album, volba barvy a souhrn na konci partie vypadají jako před změnou.
