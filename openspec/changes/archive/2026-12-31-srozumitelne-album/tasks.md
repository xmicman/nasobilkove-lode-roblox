## 1. Texty a testy

- [x] 1.1 `Texts`: `albumIntro`, `places`, `rarityReason`, `cardWhy`, `cardLocked` a nová karta v `rewards` s důvodem.
- [x] 1.2 `tests/scenare.json` sekce `album`: úvodní věta, 4 důvody vzácností, věty pro 49, 24, 36 a 27, výzva pro nezískanou kartu, souhrn s novou kartou 49 a 24, příklady pro 24.
- [x] 1.3 `tests/texts.luau` a `tests/messages.luau`:
  - případy ze `scenare.json`;
  - pro všech 42 čísel `cardWhy` odpovídá `MathUtils.rarity` a `#cellsFor` a žádný text nemá dvě „=“;
  - úprava očekávaného souhrnu „Nová karta: 49, legendární (jen 1 místo)“.
- [x] 1.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 2. Album a detail

- [x] 2.1 `AlbumView`:
  - úvodní věta pod záložkami;
  - legenda s důvody;
  - karty jako tlačítka s rozšířenou dotykovou plochou;
  - rozložení 9 × 5 na šířku a legenda 2 × 2 v pravém sloupci, na výšku 7 × 6.
- [x] 2.2 `src/client/CardDetail.luau`:
  - okno s číslem, vzácností, tabulkou 10 × 10 a větou;
  - příklady zvlášť;
  - verze pro nezískanou kartu;
  - zavření křížkem i mimo okno.
- [x] 2.3 Napojení: klepnutí na kartu otevře detail. Zavření alba nebo usednutí ke stolu zavře i detail.
- [x] 2.4 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb.

## 3. Zkouška v Roblox Studiu

- [x] 3.1 Album na počítači: úvodní věta s počtem karet a vzácnosti s důvodem. Klepnutí na získanou a nezískanou kartu ukáže správný detail.
- [x] 3.2 Detail 49 a 24: vyznačená políčka odpovídají tabulce. Zavření křížkem i klepnutím mimo detail.
- [x] 3.3 Telefon 667 × 375 na šířku a 375 × 667 na výšku: vše bez posouvání, karty aspoň 44 × 44 s mezerou a odznaky objevů čitelné.
- [x] 3.4 Konec partie s novou kartou ukáže důvod vzácnosti.
