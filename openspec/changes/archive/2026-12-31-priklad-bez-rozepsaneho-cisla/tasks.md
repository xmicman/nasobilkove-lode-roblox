## 1. Kód

- [x] 1.1 `BoardModel.equationResult(state)`: známý výsledek zamířeného políčka, jinak nil. Napsané číslo nedostane.
- [x] 1.2 `Main.client.luau`: `result` pro `flat:render` jen z `BoardModel.equationResult(aim)`, komentář upravit.

## 2. Testy a dokumenty

- [x] 2.1 `tests/board.luau`: [6,5] neodkryté → nil, po výstřelu 30 → „30“.
- [x] 2.2 `tests/invarianty.luau` U1: všech 100 zamířených políček, odkrytých i neodkrytých, dá přes `equationResult` pravdivý příklad nebo „?“. Kontrola zdroje, že `Main` do příkladu nedosazuje `typed`. Původní kontrolu hotových příkladů nechat.
- [x] 2.3 `docs/invarianty.md`: odstranit otevřenou otázku U1, u U1 doplnit test dosazení.
- [x] 2.4 `lune run tests/run`, `rojo build -o build.rbxl`, `openspec validate --all --strict`.

## 3. Ruční zkouška ve Studiu

- [x] 3.1 Střední stůl na počítači: zamířit na [6,5], napsat 3 a pak 35. Příklady zůstanou 6 × 5 = ? a 5 × 6 = ?, tlačítko ukazuje „Vystřelit 3“ a „Vystřelit 35“.
- [ ] 3.2 Vystřelit 30 a znovu zamířit na [6,5]: příklad ukazuje 6 × 5 = 30.
- [ ] 3.3 Otevřít Nastavení s rozepsaným 3 a zavřít: číslo 3 na tlačítku zůstane.
