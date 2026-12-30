# Tasks

## 1. Texty
- [x] 1.1 Do `Texts.luau` přidat `VIEW_3D = "3D stůl"` a `VIEW_GRID = "Mřížka"` a ověřit je v `tests/texts.luau`; `lune run tests/run` bez chyb

## 2. Přepínač
- [x] 2.1 `BoardFlat`: tlačítko nahoře v panelu jen na telefonu, panel o něj kratší, callback `onView` a `setView(standard)` pro popisek; `rojo build` projde
- [x] 2.2 `Main.client.luau`: volba pohledu na úrovni modulu (výchozí kompaktní), ve standardním pohledu režim mřížky `hidden` a klepnutí na 3D stůl i na telefonu; `rojo build` projde

## 3. Zkouška
- [x] 3.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 3.2 Studio, počítač: tlačítko pro přepnutí pohledu se neukazuje, hra se ovládá jako dřív
- [x] 3.3 Device Simulator 667 × 375 na šířku i na výšku: přepnutí tam a zpět zachová míření, ve standardním pohledu jde mířit i rozmisťovat lodě klepnutím na 3D stůl, klepnutí na panel nemíří
- [x] 3.4 Device Simulator: po přepnutí na 3D stůl Odejít a znovu usednout, pohled zůstane standardní
