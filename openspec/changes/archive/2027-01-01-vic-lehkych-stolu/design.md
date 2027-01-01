## Kontext

- Zátoku staví server podle `LobbyLayout.build()`: ostrůvky (`EnvironmentService`, zvětšená kopie prostředního ostrůvku přes `ScaleTo(islet.scale)`) a stoly s moly a cedulkami (`TableService.buildLobby`). V místě ve Studiu žádné ručně postavené stoly nejsou (ověřeno v režimu úprav), takže se nic nemusí přesouvat ručně.
- Dnes má každý ostrůvek dva stoly na `x = ±tableX` (13,5) a `z = 0` v místních souřadnicích ostrůvku. Lávka přichází od `+Z`, chodník vede po ose `x = 0`, židle stojí na `z = ±CHAIR_DISTANCE` (8,8) a cesta ke každé židli má dva úseky: po chodníku a napříč. Mola stojí vně stolů na písku (`x = ±moloX`, 24,5), tabule obtížnosti na `z = boardZ` (−23).
- Paluba má poloměr `deckRadius · scale` (19,9), písek s ohradou `ring.radius · scale` (32,5). Na palubě dnes za dvojicí stolů už není místo pro další stůl s židlemi.
- `tests/lobby.luau` hlídá počty, překryvy, paluby, mola a cesty. Simulace plné zátoky (`tests/simulace.luau`) hraje 6 partií s 12 hráči a na počtu stolů v zátoce nezávisí.

## Cíle a mimo rozsah

**Cíle:**
- Tři lehké stoly na Lehkém ostrůvku, splněné stávající požadavky na mola, cedulky, cesty, tabuli a pohled od stolu.
- Střední a Těžký ostrůvek přesně jako dnes, včetně čísel.
- Počet stolů na ostrůvku řízený z `Config.LOBBY`, aby šel později změnit bez přepisování `LobbyLayout`.

**Mimo rozsah:**
- Jiný vzhled nebo rozměr stolu, mol, cedulek a tabulí.
- Zvýšení limitu hráčů, míst pro příchod (12) nebo změna simulace plné zátoky.

## Rozhodnutí

### 1. Třetí stůl za dvojicí stolů, natočený napříč
`StulLehky3` stojí na ose ostrůvku za dnešními dvěma stoly, tedy dál od lávky, natočený o 90°: jeho židle jsou vlevo a vpravo od osy. Jeho mola stojí za ním (dál od lávky), každé naproti polovině desky s mořem své strany. Tím platí požadavek „Molo s loděmi“ beze změny: molo je za stolem na straně dál od chodníku.

Cesta k jeho židlím: po chodníku až před stůl, napříč ke sloupci židle a podél k židli (dvě zatáčky). Proto delta `lobby` dovoluje nejvýš dvě zatáčky.

Zvažované a zamítnuté možnosti:
- **Tři stoly vedle sebe napříč ostrůvkem:** prostřední stůl by neměl kam dát mola „za stolem na straně dál od chodníku“, protože chodníky by vedly po obou jeho stranách. Musel by se změnit požadavek na mola.
- **Třetí stůl vedle jednoho ze dvou dnešních:** ostrůvek by byl nesouměrný a k nejvzdálenější židli by se chodilo nejdál. Tabule obtížnosti by nestála proti středu.
- **Stůl na prostředním ostrůvku:** lehké stoly by nebyly u sebe a rozcestník by neplatil.

### 2. Lehký ostrůvek se zvětší a posune
Záznam ostrůvku v `Config.LOBBY.islets` dostane volitelné `scale` a `tables` (výchozí je dnešní `LOBBY.scale` a 2). Lehký ostrůvek dostane větší měřítko. Odhad je kolem 1,8, tedy paluba o poloměru asi 25,5 studu. Přesné číslo určí test rozložení. Stejným měřítkem se u Lehkého posunou mola (`moloX`), tabule (`boardZ`) a ohrada. Vzdálenost ostrůvku od středu zátoky (`distance`) se u Lehkého zvětší tak, aby se ohrady nepřekrývaly a lávka měla kladnou délku.

Alternativa „stejná velikost, menší rozestupy“ nejde: dnešní dvojice stolů s cestami zabírá palubu až k okraji.

### 3. Rozložení je dál čistá funkce v `src/shared`
`LobbyLayout.build()` i `seatPaths()` počítají stoly ze záznamu ostrůvku. Stoly 1 a 2 zůstávají na `x = ±tableX`, stůl 3 dostane vlastní polohu za nimi. `seatPaths()` umí pro stůl 3 tři úseky cesty. Bez Roblox API, takže vše ověří Lune testy.

### 4. Server, klient a co klient dostane
- **Server:** `TableService` a `EnvironmentService` staví podle rozložení jako dnes, nový stůl vznikne sám. Cedulka, molo a partie u `StulLehky3` používají stejný kód jako ostatní stoly.
- **Klient:** nic nového. Dostává stav jen své partie (`GameLogic.view`) a cedulky ve světě. Šipka tutoriálu k nejbližšímu volnému stolu (`Config.TUTORIAL.tableRefresh`) hledá mezi všemi stoly, třetí lehký stůl tedy najde sama. Ověřit při úkolech.
- **Síť a výkon:** +1 stůl, +2 mola a +1 cedulka. Cizí stoly klient nevykresluje s efekty (požadavek „Cizí stoly nezatěžují“), zátěž telefonu se prakticky nezmění.

### 5. Testy
- `tests/lobby.luau`:
  - 7 stolů, počty 3 / 2 / 2 a jména včetně `StulLehky3`;
  - 14 mol a 7 cedulek;
  - stoly a židle na palubě;
  - mola na písku a za stolem;
  - nic se nepřekrývá;
  - cesty ke 14 sedadlům nejvýš ve třech úsecích;
  - tabule mimo cesty;
  - Střední a Těžký ostrůvek mají stejná čísla jako před změnou.
- `tests/scenare.json` se nemění: obsahuje pravidla partie, rozložení zátoky do něj nepatří.
- Simulace plné zátoky zůstává (6 partií u 6 stolů, 12 hráčů).

## Invarianty

- **M1 až M8 (matematika):** změna nesahá na mřížku, výstřely, flotily ani vzácnost.
- **F1 (stejná pravidla):** všechny lehké stoly mají stejnou konfiguraci z `Config.TABLES`, třetí stůl nedává jiné pravidlo ani odměnu.
- **F2 (žádné lodě soupeře u klienta):** klient nedostane nic nového, cedulka u `StulLehky3` ukazuje jen stav stolu jako ostatní cedulky. **F3:** o partii dál rozhoduje server.
- **U1 až U4 (učení):** texty, příklady ani střelba se nemění.

## Rizika a kompromisy

- [Na větším ostrůvku se k zadnímu stolu chodí dál] → cesta je rovná, nejvýš se dvěma zatáčkami. Šipka k volnému stolu dítě dovede. Vyzkoušet na telefonu.
- [Tabule Lehký se vzdálí a hůř se čte ze středního ostrůvku] → požadavek na čitelnost tabulí platí jen pro Střední. U Lehkého se ve Studiu ověří, že nápis nezakrývá stůl ani molo.
- [Zadní stůl může být vidět v pohledu od předních stolů] → ověřit scénář „Pohled od stolu“ u všech 7 stolů. Při potřebě posunout stůl 3 dál.
- [Větší ostrůvek mění vzhled zátoky v marketingových záběrech] → kampaň používá hlavně záběry stolu zblízka. Záběry zátoky se natočí znovu až po změně.
- [Někde v kódu nebo textech může být natvrdo „6 stolů“] → najít a opravit komentáře, `docs/publikovani.md` a `docs/zadani.md`.

## Nasazení

- V místě nejsou uložené stoly, stačí nová verze kódu.
- Pro hráče se změna projeví po publikování a restartu serverů (poznámka v `docs/publikovani.md`).
- Návrat zpět: vrátit `Config.LOBBY` u Lehkého ostrůvku na `tables = 2` a dnešní měřítko.
