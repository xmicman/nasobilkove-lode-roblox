# Proposal

## Why
Výstřel už má let, dopad a výsledek (změna `strely-a-dopady`). Hra je ale bez zvuku a soupeřovo moře je při rozmísťování vidět jako prázdná voda. Někomu zase mohou být efekty moc a potřebuje je ztlumit. Podklad je v `docs/more-a-efekty.md`.

## What Changes
- **Záblesk na úhlopříčce:** políčko na úhlopříčce, třeba [6,6] u 36, se při dopadu krátce zableskne. Světlá čára zrcadla přes mřížku z podkladu se nedělá: probliknutí by dítě nestihlo pochopit a let raket stačí.
- **Mlha:** při rozmísťování zakrývá moře soupeře mlha z modelu `Assets.mlha`. Na začátku souboje se za 1,2 sekundy rozestoupí do stran a zmizí. Po návratu ke stolu během souboje už mlha není.
- **Zvuky:**
  - odpal rakety a super-bomby;
  - šplouchnutí a výbuch, každý v okamžiku svého dopadu;
  - potopení a fanfára k nápisu „Super-bomba!“;
  - ťuknutí při míření a pokládání lodi;
  - neutrální tón u neplatného výstřelu;
  - houkačka na začátku souboje;
  - znělka při výhře a laskavá znělka při prohře.
  
  Stejný zvuk nehraje najednou víckrát než dvakrát. Zvuky slyší jen hráč u stolu.
- **Dva přepínače** „Zvuk“ a „Efekty“: na počítači vedle tlačítka Odejít, na telefonu nahoře v panelu vedle přepínače pohledu. Volba platí, dokud hráč hru nezavře, i po odchodu od stolu.
  - **Zvuk vypnutý:** hra nehraje žádný zvuk.
  - **Efekty „méně“:** nevyletí žádné střely, neotřese se kamera, nic se nezableskne a mlha se neukazuje. Políčka se změní hned po výstřelu a zpráva s výsledkem se ukáže hned. Zvuky dál hrají, protože „Méně efektů“ je nevypíná.
- **Výrazný konec partie:** po dopadu posledního výstřelu vyskočí nahoře uprostřed velký nápis s výsledkem a počtem výstřelů. Zůstane, dokud hráč neklepne na Hrát znovu nebo Odejít, a nezakryje moře soupeře se zbylými loděmi. Při výhře 3 sekundy padají konfety, prohra má klidný nápis bez konfet. Dnes si konce hráč všimne jen podle změny tlačítka na Hrát znovu.
- **Kde se vezmou zvuky:** id zvuků jsou v `Config.luau`.
  - Šplouchnutí a výbuch mají hned zástupné zvuky, které jsou součástí Roblox Studia (`rbxasset://sounds/impact_water.mp3`, `impact_explosion_03.mp3`).
  - Ostatní zvuky jsou zatím prázdné a hra je přeskočí. Doplní se, až je člověk vygeneruje (Suno nebo jiný generátor) a nahraje do Robloxu.
  - Prázdné id nesmí nic rozbít.

Do změny nepatří:
- výroba a nahrávání zvukových souborů, to dělá člověk mimo kód;
- hudba na pozadí;
- hlasitost po krocích;
- ukládání nastavení mezi spuštěními hry (to patří do `ukladani-a-odmeny`).

Nemění se pravidla, časy dopadů ani prodleva počítače.

## Capabilities

### New Capabilities
- (žádné)

### Modified Capabilities
- `hraci-stul`: nové požadavky na záblesk na úhlopříčce, mlhu, zvuky a přepínače Zvuk a Efekty.
- `prubeh-partie`: výsledek výstřelu se při „méně efektů“ ukáže hned (upravený požadavek „Výsledek až po dopadu“), velký nápis na konci partie (upravený „Konec partie a odveta“ a nový „Výrazný konec partie“).

## Impact
- **Sdílené:**
  - `ShotTimeline` dostane seznam zvuků výstřelu s časy, otestovaný v Lune.
  - Nová čísla v `Config.luau`: záblesk a čas mlhy, id zvuků a nejvýš dva stejné zvuky najednou.
- **Klient:**
  - nový modul `SoundFx`;
  - úpravy v `ShotFx` (záblesk úhlopříčky), `Board3D` (mlha), `Main.client` (přepínače a režim „méně efektů“), `BoardFlat` (tlačítka přepínačů) a `Texts`;
  - model `Assets.mlha` už v projektu je.
- **Server:** beze změny.
- **Riziko:** na telefonu na šířku je panel úzký (kolem 300 bodů), přepínače se musí vejít do řady s přepínačem pohledu.
