## Context

`Main.client.luau` (řádek ~517) počítá `result` pro příklady: známý výsledek z `BoardModel.cell(aim, row, col).text`, jinak `typed`, jinak nil („?“). `BoardFlat.render(aim, result)` ho dosadí do `Texts.equation(a, b, result)`. 3D stůl příklady neukazuje. Tlačítko výstřelu už ukazuje `Texts.fireNumber(typed)`.

## Goals / Non-Goals

**Goals:**
- V příkladu nikdy není napsané číslo, jen „?“ nebo známý pravdivý výsledek.
- Test U1 to hlídá bez výjimky.

**Non-Goals:**
- Měnit klávesnici, tlačítko výstřelu, zprávy o chybě nebo lehký stůl. Lehký stůl nic nepíše, číslo je na tlačítku.
- Přidat zvýraznění rozepsaného čísla. Číslo už je na tlačítku.

## Decisions

- **Výsledek v příkladu je čistá funkce v `BoardModel`.** `BoardModel.equationResult(state): string?` vrátí známý výsledek zamířeného políčka, jinak nil. Napsané číslo vůbec nedostane jako parametr, takže ho do příkladu dosadit nemůže. `Main` ji jen zavolá. Alternativa „smazat `typed` z výrazu v Main“ je jednodušší, ale netestovatelná bez Roblox API.
- **Test U1 ověří dosazení.** Pro všech 100 zamířených políček s odkrytými i neodkrytými čísly musí `Texts.equation(a, b, BoardModel.equationResult(state))` dát pravdivý zápis nebo „?“. Kontrola zdroje navíc ověří, že `Main` do `flat:render` posílá jen výsledek z `equationResult`.
- **Spec okna Nastavení se upraví.** Scénář „panel dál ukazuje 6 × 5 = 3“ byl postavený na dosazení. Nově panel ukazuje „6 × 5 = ?“ a tlačítko „Vystřelit 3“. Smysl scénáře, že rozepsané číslo zůstane, se nemění.

### Invarianty

- **U1:** změna ho naplní beze zbytku. Otevřená otázka zmizí, test se zpřísní, invariant se nemění.
- **M1 až M8:** známý výsledek je hodnota políčka (a × b), pravdivost hlídají M1 a M2.
- **F1 až F3:** klient nedostane nic nového, server se nemění.
- **U2 až U4:** chybné číslo dál nic nestojí, texty ani střílení se nemění.

## Risks / Trade-offs

- [Dítě ztratí okamžitou vazbu „6 × 5 = 30“ při psaní] → číslo vidí na tlačítku hned vedle a pravdivý zápis po výstřelu ve výpisu výstřelů. Pokud to při zkoušce bude chybět, dá se číslo u příkladu ukázat jako samostatný štítek mimo zápis.
