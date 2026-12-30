# Design

## Context
Hotová jsou jen pravidla v `src/shared`. Míření je v téhle změně místní věc hráče, partie ještě neběží. Vzhled ukazují `reference/02-mireni.png` a `reference/prototyp.html`.

## Goals / Non-Goals

**Goals:**
- Ověřit trefitelnost políček na skutečném telefonu.
- Položit základ serveru a klienta, na který naváže partie.

**Non-Goals:**
- Výstřely, lodě, klávesnice, efekty, zvuky a ukládání.

## Decisions

**Server jen přiděluje místa.** `TableService` hlídá `Seat.Occupant` a hráči u stolu nastaví atributy `TableId` a `Side` (1 nebo 2). Klient z nich pozná, že sedí. Vlastní vzdálené události zatím nejsou potřeba.

**Míření zůstává na klientovi.** Soupeř ho nevidí a server ho nepotřebuje. Server později dostane jen vystřelené číslo.

**Jeden model stavu pro dvě zobrazení.** `BoardModel` drží zamířené políčko a vypočte, co má které políčko ukazovat. `Board3D` a `BoardFlat` ho jen vykreslují. Díky tomu se nerozejdou a jde mezi nimi přepínat.

**Klepnutí ve 3D přes jeden raycast** na desku a výpočet políčka ze souřadnic, ne 200 `ClickDetector`ů. Je to rychlejší a klepnutí mezi bubliny se přiřadí nejbližší.

**Strana 2 vidí stůl otočeně.** Čísla na mřížce proto vykresluje klient podle své strany. Server proto z modelu stolu odstraní díly `Popisek`.

**Desky stolu jsou souměrné.** Každá deska má kolem 10 × 10 políček volný pruh pro čísla na všech čtyřech okrajích (12 kroků po 0,55 studu). Strana 1 má čísla nahoře a vlevo, strana 2 na protějších okrajích, takže obě vidí čísla na desce a pruh vede od čísla k políčku. Původní model měl místo jen na jedné straně a čísla strany 2 ležela na provazu a přes okraj stolu (zjištěno ve Studiu).

**Modely jsou jen vzhled.** Židle neobsahuje `Seat`. Server do ní vloží neviditelné sedadlo pojmenované `Seat1` nebo `Seat2`.

**Obrazovka vzniká v kódu**, rozměry se počítají z `ViewportSize` a bezpečné oblasti. Telefon se pozná podle `UserInputService.TouchEnabled` a kratší strany pod 500 bodů.

Rozdělení souborů:
- `src/server/Main.server.luau`, `src/server/TableService.luau`
- `src/client/Main.client.luau`, `CameraController.luau`, `BoardModel.luau`, `Board3D.luau`, `BoardFlat.luau`, `Texts.luau`

## Risks / Trade-offs
- Políčka na malém telefonu mají jen kolem 26 bodů, méně než doporučených 44. Pomáhá přiřazení nejbližšímu políčku a zrušení druhým klepnutím. Jestli to nestačí, přidá se lupa nad prstem.
- Šikmá kamera se může zaseknout o okolí. Během sezení je proto `CameraType` nastavený na `Scriptable`.
- Natočení textu na horní straně dílu je potřeba ověřit ve Studiu, modely vznikly mimo něj.
