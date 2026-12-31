# Proposal

## Why

Zadání říká, že každý objev má svůj odznak. Dnes je objev v albu jen řádek s názvem a vysvětlením a na konci partie jen slovo v souhrnu. Dítě tak nemá co „sbírat“ očima. 31. 12. 2026 padlo rozhodnutí: odznaky zatím jen ve hře, ne odznaky Robloxu v Creator Hubu (viz `docs/plan.md`).

## What Changes

- Každý ze šesti objevů má vlastní odznak: barevnou kulatou medaili se značkou, která připomíná, o co v objevu jde:
  - **Zrcadlo:** dvě políčka souměrná podle úhlopříčky;
  - **Čtverec:** čtverec na úhlopříčce;
  - **Trojice:** tři tečky;
  - **Proužek:** jeden svislý proužek;
  - **Soused:** dvě políčka vedle sebe;
  - **Dvojitý zásah:** dva zásahy.
- **Album:** u každého objevu je vlevo jeho odznak. Nezískaný objev má šedou medaili s otazníkem.
- **Velký nápis na konci partie:** pod souhrnem se ukážou odznaky objevů, které hráč v této partii získal (nejvýš šest). Text souhrnu zůstává.
- Odznaky jsou nakreslené z prvků rozhraní Robloxu (kruhy, čtverce, čáry). Nic se nenahrává na Roblox a nic se nezakládá v Creator Hubu. Na telefonu i na webu vypadají stejně.
- Ukládání se nemění. Odznak má hráč právě tehdy, když má objev.
- **Mimo rozsah:**
  - odznaky Robloxu na profilu hráče (BadgeService), ty jde přidat později ke stejným objevům;
  - zvuky a animace odznaku;
  - nové objevy.

## Capabilities

### New Capabilities
<!-- žádné -->

### Modified Capabilities
- `postup-hrace`: „Album mimo stůl“ (odznak u objevu) a „Souhrn na konci partie“ (odznaky nových objevů).

## Impact

- Nový `src/shared/FindBadges.luau`: pořadí objevů a podoba odznaků jako data (barva, značka), bez Roblox API, testuje se v Lune.
- Nový `src/client/BadgeView.luau`: nakreslí odznak z dat do zadaného rámečku.
- `src/client/AlbumView.luau`: odznak v řádku objevu.
- `src/client/EndBanner.luau` a `src/client/MatchMessages.luau`: řada odznaků nových objevů pod souhrnem.
- `tests/`: data odznaků a seznam odznaků na konci partie.
- Server, ukládání a `GameLogic` se nemění.
