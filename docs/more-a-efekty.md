# Efekty

Podklad pro změny `strely-a-dopady` a `zrcadlo-mlha-zvuky`. Doplňuje `docs/zadani.md`, kde se liší, platí tenhle dokument. Vzhled moře a lehký stůl popisují změny `more-misto-bublin` a `lehky-stul-bez-pocitani`. Dopad ukazuje `reference/06-dopad.png`, jen bez čísel u vody.

## Výstřel krok za krokem
| Čas | Co se děje |
|---|---|
| 0,0 s | server vyhodnotí výstřel a oběma pošle výsledek, z kraje stolu střílejícího vyletí střely |
| 0,0 až 1,0 s | let obloukem přes stůl, za střelou stopa kouře |
| 1,0 s | dopad na políčka nad zrcadlem, tedy a × b, kde a je nejvýš b |
| 1,4 až 1,9 s | dopad na zrcadlová políčka b × a |
| nejpozději 2,2 s | hladina ukáže konečný stav, zpráva s výsledkem |

U čísla se dvěma dvojicemi, třeba 24, dopadají obě dvojice současně, druhá o 0,2 s později.

## Jednotlivé efekty
- **Raketa** (`Assets.raketa`): číslo s jedním nebo dvěma výskyty. Na každé políčko letí jedna.
- **Super-bomba** (`Assets.bomba`): číslo aspoň se třemi výskyty. Na každé políčko letí jedna a při dopadu se nad stolem krátce ukáže nápis „Super-bomba!“. Ve zprávě s výsledkem není: od změny `lehky-stul-bez-pocitani` ho zprávy na žádném stole nepíšou.
- **Vedle:** sloupec vody a dva rozbíhající se kruhy, pak políčko ztmavne.
- **Zásah:** výbuch z hranatých úlomků a jisker, otřes kamery 0,2 s. Na políčku pak hoří malé plameny, dokud se loď nepotopí.
- **Potopení:** loď se nakloní, začne kouřit a klesne na hladinu jako vrak.
- **Druhá mocnina** (36 na [6,6]): políčko leží na zrcadle, neodráží se, jen se na něm zableskne.
- **Mlha** (`Assets.mlha`): při rozmísťování zakrývá soupeřovo moře, na začátku souboje se za 1,2 s rozestoupí do stran.
- **Zvuky:** viz samostatná část níže.

## Zvuky
Každý zvuk hraje přesně v okamžiku efektu, ke kterému patří (časy z `ShotTimeline`). Zvuk se ozve jen u toho, kdo efekt vidí, ostatní hráči na serveru ho neslyší.

| Kdy | Zvuk |
|---|---|
| odpal rakety | krátké zasyčení |
| odpal super-bomby | hlubší „bum“ z děla |
| dopad rakety do vody | šplouchnutí |
| dopad super-bomby do vody | větší, hlubší šplouchnutí |
| zásah raketou | krátký výbuch |
| zásah super-bombou | silnější výbuch s dozvukem |
| potopení lodi | praskání trupu a bublání |
| nápis „Super-bomba!“ | krátká fanfára |
| klepnutí na políčko (míření, položení lodi) | jemné ťuknutí |
| neplatný výstřel, třeba použité číslo | neutrální tón, nikdy ne „chybový“ bzučák |
| začátek souboje | lodní houkačka |
| výhra | veselá znělka |
| prohra | klidná, laskavá znělka, ne smutná |

- U čísla s více dopady, třeba 24, zní každý dopad zvlášť ve svém čase. Stejný zvuk se nepřekrývá víckrát najednou než dvakrát, ať to nepřebije ostatní.
- Hlasitost zvuků řídí nabídka Robloxu, vlastní vypínač zvuků hra nemá (změna `nastaveni`). Hudbu jde vypnout v Nastavení (změna `hudba`).
- „Méně efektů“ zvuky nevypíná, jen zkrátí to, co se ukazuje.
- Zvuky budou vygenerované (Suno nebo jiný generátor) a nahrané do Robloxu jako vlastní audio, případně z Creator Store s licencí pro Roblox. Licence generátoru musí dovolit použití ve hře. Id zvuků patří do `Config.luau`.

## Pravidla
- Efekty jsou jen na klientovi. Na výsledek nemají vliv a nic neprozradí dřív, než to poslal server.
- `Board3D.render` dnes ukáže výsledek hned. Během letu se proto vykreslí stav před výstřelem a nový až po dopadu.
- `Config.BOT_DELAY` je 1,5 s, efekt trvá 2,2 s. Prodlevu je potřeba prodloužit aspoň na 3 s, jinak počítač vystřelí do běžícího efektu.
- Když během efektu přijde další stav, efekt se přeskočí a ukáže se nejnovější stav.
- Tlačítko Vystřelit je během efektu neaktivní.
- Nastavení „Méně efektů“ vynechá let, otřes a záblesky a nechá jen změnu políček.
- Na telefonu se při letu ukáže 3D stůl a po dopadu se vrátí plochá mřížka.
- Všechny časy patří do `Config.luau`.

## Rozdělení
1. `strely-a-dopady`: rakety, bomby, voda, výbuch, plameny, potopení, časování a prodleva počítače
2. `zrcadlo-mlha-zvuky`: záblesk na úhlopříčce, mlha, zvuky a „Méně efektů“. Světlou čáru zrcadla přes mřížku jsme po zkoušce zamítli: problikne a dítě nestihne pochopit, proč tam je. Let raket stačí.
