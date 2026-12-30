# Design

## Context
Změna `strely-a-dopady` přidala efekt výstřelu:
- `ShotTimeline` počítá časy dopadů;
- `ShotFx` řídí střely, vodu, výbuchy a nápis;
- `Main.client` spravuje efekt a postupně odkrývá políčka.

Z podkladu `docs/more-a-efekty.md` zbývá záblesk úhlopříčky, mlha, zvuky a „Méně efektů“. Čáru zrcadla z podkladu člověk po zkoušce zamítl: probliknutí dítě nestihne pochopit. Model `Assets.mlha` (několik bílých koulí) a `Assets.zrcadlo` už v projektu jsou. Přepínač pohledu na telefonu už ukazuje, jak držet volbu do zavření hry: proměnná klienta mimo partii.

## Goals / Non-Goals

**Goals:**
- Záblesk políčka na úhlopříčce při jeho dopadu.
- Mlha při rozmísťování a její rozestoupení na začátku souboje.
- Zvuky všech událostí z podkladu s časy z jednoho čistého modulu, aby šly otestovat v Lune.
- Přepínače Zvuk a Efekty na počítači i na telefonu.

**Non-Goals:**
- Výroba zvukových souborů.
- Hudba na pozadí a nastavení hlasitosti.
- Ukládání voleb mezi spuštěními hry.
- Změna časů dopadů nebo prodlevy počítače.

## Decisions

### Server a klient
Server se nemění a klient dostává pořád jen `GameLogic.view` a události `start`, `shot`, `placed` a `error`. Všechno nové běží na klientovi a vychází z toho, co už má:
- zvuk výstřelu z čísla, `hit`, `sunk` a `superBomb` posledního výstřelu;
- houkačka z události `start`;
- neutrální tón z události `error` a z místní kontroly použitého čísla;
- znělka z přechodu do fáze `finished` a z `payload.won`.

Nic z toho neprozradí víc, než klient už ví.

### Zvuky v `ShotTimeline`
Přibyde čistá funkce:
- `sounds(shot, reduced)` vrátí seznam `{ sound, at }` seřazený podle času.
  - `sound` je klíč z `Config.SOUNDS`.
  - Odpal je v 0 s.
  - Dopad každého políčka zazní v jeho čase podle `impacts`. Zásah je `boom` nebo `boom_big`, voda `splash` nebo `splash_big` podle super-bomby.
  - Fanfára zazní při prvním dopadu super-bomby, potopení při posledním dopadu, pokud výstřel něco potopil.
  - Při `reduced` není odpal a všechny dopady i potopení mají čas 0.

Pravidlo „nejvýš dva stejné najednou“ je čistá funkce `SoundPlan.allow(playing)` v `src/shared`. Počítá s `Config.SOUND_MAX_SAME = 2`, takže jde otestovat. Kolik zvuků skutečně hraje, si drží `SoundFx`.

Alternativa byla nechat časy jen v `SoundFx`. Pak by ale nešly testovat a mohly by se rozejít s dopady.

### `SoundFx` na klientovi
`SoundFx.new()` vytvoří ve `SoundService` u hráče složku `Sound` objektů podle `Config.SOUNDS`. Klíč s prázdným id se nevytvoří a `play(key)` ho tiše přeskočí.

- **Přehrání:** `play(key)` udělá z šablony kopii, spustí ji a po `Ended` ji smaže. Před tím se zeptá `SoundPlan.allow` na počet běžících kopií stejného klíče.
- **Lokálnost:** zvuky jsou jen na klientovi, protože `SoundService` lokálního hráče se nereplikuje. Ostatní hráči na serveru je proto neslyší.
- **Vypnutí:** `setEnabled(false)` zastaví běžící kopie a nové nespustí.
- **Plán výstřelu:** `Main.client` při `startEffect` naplánuje `sounds(...)` přes `task.delay` se stejnou generací efektu jako dopady. Při přeskočení efektu se zbylé zvuky nespustí.

Zástupné id pro šplouchnutí a výbuch jsou `rbxasset://sounds/impact_water.mp3` a `rbxasset://sounds/impact_explosion_03.mp3`. Jsou součástí instalace Studia i klienta, takže jdou použít bez nahrávání. Super-bomba se zatím odliší jen nižším `PlaybackSpeed` (0,8 proti 1), uloženým v `Config.SOUNDS` u položky. Ostatní klíče mají prázdné id, dokud člověk nenahraje vlastní zvuky.

### Záblesk v `ShotFx`
- **Záblesk:** políčko s `a == b` dostane při dopadu krátký `PointLight` a bílý čtverec, který zmizí za `DIAGONAL_FLASH` (0,3 s).
- **Úklid:** ruší se v `cancel()` jako ostatní části efektu.

### Mlha v `Board3D`
`Board3D` dostane `setFog(state)` se stavy `"on"`, `"clear"` a `"off"`:
- **`on`:** nad mořem soupeře se postaví kopie `Assets.mlha` rozložené v mřížce 3 × 3, aby zakryly celou desku.
- **`clear`:** kopie se za `FOG_CLEAR` (1,2 s) rozjedou tweenem do stran (levá polovina doleva, pravá doprava), zprůhlední a pak se smažou.
- **`off`:** mlha zmizí hned.

`Main.client` volá:
- `on` ve fázi `placing`;
- `clear` při události `start`;
- `off` v ostatních případech, při „méně efektů“ a při novém usednutí během souboje.

Mlha je jen na 3D stole. Plochá mřížka při rozmísťování moře soupeře neukazuje.

### Přepínače a režim „méně efektů“
`Main.client` drží dvě proměnné, `soundOn` a `fewerEffects`, ve stejném rozsahu jako `standardView`, takže přežijí odchod od stolu.

`BoardFlat` dostane dvě malá tlačítka s callbacky `onSound` a `onEffects`. Popisky jsou v `Texts` a říkají, co platí teď: „Zvuk: ano“ a „Zvuk: ne“, „Efekty: vše“ a „Efekty: méně“.
- **Na telefonu** jsou nahoře v panelu vlevo od přepínače pohledu. Vedle Odejít není místo: na šířku se tam nevejde ani štítek obtížnosti (zbývá kolem 74 bodů).
- **Na počítači** jsou v horní řadě za štítkem obtížnosti.

Při `fewerEffects`:
- `startEffect` nevolá `fx:play` ani mlhu, takže nejsou ani záblesky;
- efekt má nulovou délku a `shownShots` vrátí rovnou celý výstřel;
- zpráva se nastaví hned a zvuky se naplánují s `reduced = true`;
- kamera dál dodrží `CAMERA_HOLD` na moři, kam se střílelo, aby hráč viděl výsledek, a na telefonu se proto na tu chvíli ukáže 3D stůl;
- otřes kamery se nevolá.

### Nápis na konci partie
Nový klientský modul `EndBanner` (ScreenGui nad `BoardFlat`):
- **Kdy:** `Main.client` ho ukáže ve chvíli, kdy je fáze `finished` vidět, tedy po konci efektu posledního výstřelu (tam, kde hraje znělka), a schová ho při jiné fázi nebo při odchodu od stolu. Data: `payload.won` a počty výstřelů, které klient už má.
- **Vzhled:** karta nahoře uprostřed, nadpis písmem `FredokaOne` (výhra žlutě, prohra světle modře), pod ním `Texts.shotCount`. Výška nejvýš 22 % obrazovky, na telefonu na šířku jen nad mřížkou vlevo, aby nezakryla moře soupeře ani panel. Vyskočí přes `UIScale` 0,4 → 1 (Back).
- **Konfety:** jen při výhře, 40 barevných `Frame` padajících z horního okraje s mírným otáčením, 3 s (`Config.CONFETTI_SECONDS`), pak se smažou. Kreslí se ve stejném ScreenGui, takže je vidí jen hráč.
- **Méně efektů:** nápis bez vyskočení a bez konfet.

## Risks / Trade-offs
- **Telefon na šířku:** řada nad panelem je těsná → popisky přepínačů jsou krátké a písmo se zmenší nejvýš na 9 bodů. Ověří se v Device Simulator 667 × 375.
- **Zástupné zvuky:** zní stejně pro raketu i super-bombu, liší se jen výškou → stačí na zkoušku časování, kvalitu přinesou vlastní zvuky.
- **Moderace:** nahrané zvuky musí projít moderací Robloxu a patřit účtu nebo skupině, která vlastní hru → id se doplní až po schválení, prázdné id hru nerozbije.
- **Starší Studio:** zástupné `rbxasset://` cesty závisí na obsahu instalace → když soubor chybí, `Sound` jen nezahraje a v konzoli bude varování.

## Open Questions
- Ikony místo textu na přepínačích (reproduktor, hvězdička)? Zatím text, protože ikony by se musely nahrát jako obrázky.
