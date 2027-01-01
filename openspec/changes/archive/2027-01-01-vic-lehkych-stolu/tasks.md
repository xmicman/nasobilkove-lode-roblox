## 1. Testy rozložení napřed

- [x] 1.1 V `tests/lobby.luau` uložit čísla Středního a Těžkého ostrůvku před změnou (stoly, mola, cedulky, tabule, lávky) jako očekávané hodnoty, aby se nezměnily.
- [x] 1.2 Upravit očekávání: 7 stolů, počty 3 / 2 / 2, jména včetně `StulLehky3`, 14 mol, 7 cedulek. Ověřit, že `lune run tests/run` teď selže na počtech.

## 2. Konfigurace a rozložení

- [x] 2.1 V `Config.LOBBY.islets` přidat volitelné `scale`, `distance` a `tables`, u Lehkého `tables = 3` a větší měřítko. Komentáře s „6 stolů“ a „12 židlí“ opravit.
- [x] 2.2 `LobbyLayout.build()`: stoly, mola a cedulky podle `tables` ostrůvku. Stůl 3 na ose za dvojicí stolů, natočený o 90°, mola za ním naproti polovinám desky. Tabule, ohrada a mola Lehkého podle jeho měřítka, lávka podle jeho vzdálenosti.
- [x] 2.3 `LobbyLayout.seatPaths()`: cesta ke stolu 3 ve třech úsecích (chodník, napříč, podél k židli), ke stolům 1 a 2 beze změny.
- [x] 2.4 Doladit měřítko a vzdálenost Lehkého ostrůvku, aby prošly kontroly paluby, písku, ohrady, překryvů, cest a tabule. Spustit `lune run tests/run` a `rojo build -o build.rbxl`.

## 3. Server a zbytek kódu

- [x] 3.1 Najít v `src/` natvrdo zapsaný počet stolů nebo židlí (např. 6, 12 nebo seznam jmen stolů) a nahradit ho údajem z rozložení.
- [x] 3.2 Ověřit, že `TableService.buildLobby` postaví `StulLehky3` s molem a cedulkou a `EnvironmentService` postaví větší Lehký ostrůvek a posunutou lávku bez úprav, případně je upravit.
- [x] 3.3 Ověřit, že šipka tutoriálu k nejbližšímu volnému stolu počítá i se `StulLehky3`.
- [x] 3.4 `lune run tests/run` a `rojo build -o build.rbxl` bez chyb, `openspec validate --all --strict` bez chyb.

## 4. Dokumenty

- [x] 4.1 `docs/publikovani.md`: limit serveru 12 hráčů při 7 stolech a 14 místech.
- [x] 4.2 `docs/zadani.md`: počet stolů v části Rozhodnuto (3 lehké, 2 střední, 2 těžké).

## 5. Ruční zkouška ve Studiu

- [x] 5.1 Na počítači: ze startu dojít po lávce na Lehký ostrůvek, vidět tabuli „Lehký“ a tři stoly, sednout si na `Seat1` i `Seat2` u `StulLehky3` bez skákání a bez obcházení mola.
- [x] 5.2 U každého lehkého stolu si sednout a ověřit, že tabule ani jiný stůl nezakrývá desku a klepnutí na [6,5] zamíří na [6,5].
- [x] 5.3 Odehrát partii s počítačem u `StulLehky3`: mola ubývají a doplní se, cedulka ukazuje „Hraje s počítačem“ a po odchodu „Volno“.
- [x] 5.4 Střední a Těžký ostrůvek vypadají jako před změnou, rozcestník míří k lávce Lehký.
- [x] 5.5 V emulátoru telefonu: cesta k zadnímu stolu, usednutí a míření na `StulLehky3` na výšku i na šířku.
- [x] 5.6 Se dvěma hráči (Studio Test, 2 hráči): jeden u `StulLehky3`, druhý u `StulLehky1`, výstřel u jednoho stolu druhý nevidí ani neslyší.
