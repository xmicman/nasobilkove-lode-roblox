# Proposal

## Why
Výstřel se dnes ukáže okamžitě: políčka se přebarví a hotovo. Dítě nevidí, kam číslo dopadlo ani že jedno číslo zasáhne víc míst najednou, a výsledek soupeřova tahu snadno přehlédne. Podle `docs/more-a-efekty.md` má každý výstřel krátký, čitelný průběh: let, dopad a výsledek.

## What Changes
- Po výstřelu vyletí z kraje stolu střílejícího jedna střela na každé políčko čísla a obloukem za 1 sekundu doletí. Číslo s jedním nebo dvěma políčky střílí raketou, číslo se třemi a více políčky super-bombou.
- Nejdřív dopadnou políčka a × b, kde a je nejvýš b, o 0,4 sekundy později zrcadlová b × a. U čísla se dvěma dvojicemi, třeba 24, dopadá druhá dvojice o 0,2 sekundy později. Druhá mocnina, třeba 36 na [6,6], má jen jeden dopad.
- **Vedle:** sloupec vody a dva rozbíhající se kruhy, pak políčko ztmavne jako dnes.
- **Zásah:** výbuch z úlomků a jisker a otřes kamery 0,2 sekundy. Na políčku pak hoří malé plameny, dokud se loď nepotopí.
- **Potopení:** loď se nakloní, kouří a klesne do polohy vraku.
- **Super-bomba:** při dopadu se nad stolem na chvíli ukáže nápis „Super-bomba!“.
- Během letu je vidět stav před výstřelem. Každé políčko se změní až při svém dopadu. Zpráva s výsledkem se ukáže nejpozději 2,2 sekundy po výstřelu.
- Během efektu je tlačítko Vystřelit neaktivní. Když mezitím přijde další stav ze serveru, efekt se přeskočí a ukáže se nejnovější stav.
- Kamera během efektu míří na moře, kam se střílí, a zůstane na něm ještě 1 sekundu po konci efektu, aby hráč stihl vidět, kam střely dopadly. Na telefonu v kompaktním pohledu se při letu ukáže 3D stůl a po dopadu se vrátí plochá mřížka.
- Počítač vystřelí nejdřív 4 sekundy po předání tahu, ne po 1,5 sekundy, aby nestřílel do běžícího efektu ani do přesunu kamery.

- Na lehkém stole se dosah čísla a tlačítko výstřelu sloučí do jednoho tlačítka: „Vystřelit 24“ a pod tím „zasáhne 4 pole“. Výzva „Vyber políčko“ je na něm jen tehdy, když hráč může střílet.

Do změny nepatří: světlá čára zrcadla, mlha, zvuky a nastavení „Méně efektů“ (změna `zrcadlo-mlha-zvuky`). Nemění se ani pravidla, mince a vzhled moře.

## Capabilities

### New Capabilities
- (žádné)

### Modified Capabilities
- `hraci-stul`: nové požadavky na let střel, dopady, plameny, potopení a nápis „Super-bomba!“.
- `prubeh-partie`: jedno tlačítko výstřelu na lehkém stole, výsledek se ukáže až po dopadu, Vystřelit je během efektu neaktivní a prodleva počítače se mění z 1,5 na 4 sekundy.

## Impact
- Navazuje na `lehky-stul-bez-pocitani`, která ještě není archivovaná a mění stejný požadavek „Střídání tahů“. Archivovat se musí jako první.
- **Sdílené:** nový čistý modul `ShotTimeline` (kdy dopadne které políčko) s testy v Lune. Časy jsou v `Config.luau`.
- **Klient:** nový `ShotFx` (střely, dopady, plameny, nápis), dále `Main.client`, `Board3D`, `BoardModel`, `CameraController` a `Texts`. Modely `Assets.raketa` a `Assets.bomba` už v projektu jsou.
- **Server:** jen delší `Config.BOT_DELAY`. Server dál posílá stav hned po výstřelu.
