## 1. Panel

- [x] 1.1 `MatchPanel`: Clear a Undo mají `Visible` podle `anyShip` (leží aspoň jedna loď a hráč neklepl na Hotovo), místo zůstane prázdné, mřížka ani výška panelu se nemění. Platí při rozmísťování i před startem.
- [x] 1.2 `MatchMessages.buttons`: `shipButtons` přidá `clear` a `undo` jen když `anyShip`, jinak je vynechá.

## 2. Testy

- [x] 2.1 `tests/simulace.luau` a `tests/messages.luau`: očekávané seznamy tlačítek bez „Začít znovu (neaktivní)“ a „Vzít loď zpátky (neaktivní)“. Scénáře: bez lodí, první loď, poslední loď zpátky, Začít znovu před startem, Hotovo.
- [x] 2.2 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Sednout k lehkému stolu: vidět jsou jen Otočit, Náhodně, Odejít a Hrát s počítačem.
- [x] 3.2 Položit loď: objeví se Začít znovu a Vzít loď zpátky, ostatní tlačítka se neposunou. Vzít loď zpátky u poslední lodi je zase schová.
- [x] 3.3 Hrát s počítačem bez lodí: rozmísťování ukazuje Otočit, Náhodně, Hotovo a odpočet. Po Náhodně a Hotovo tlačítka zmizí.
- [x] 3.4 Totéž v emulátoru telefonu na šířku.
