# Proposal

## Why
Stůl dnes stojí na prázdné šedé desce. Hra o lodích má být u moře. Těžký stůl má být na první pohled jiný než ostatní a okolí nesmí odvádět pozornost od mřížky.

## What Changes
- Kolem stolu je malý ostrůvek: písek, vybledlá dřevěná paluba, strom s lampiony, převrácený člun, pár kamenů a keřů, na obzoru maják. Vzhled ukazuje `reference/07-zatoka-den.png`.
- U lehkého a středního stolu je den. Kdo si sedne k těžkému stolu, uvidí noc s rozsvícenými lampiony a otáčejícím se světlem majáku (`reference/08-zatoka-noc.png`). Ostatním zůstane den. Obtížnost se pozná z pohledu, který posílá server. Dokud nepřijde, je den, během rozehrané partie se den a noc nepřepne a po odchodu od stolu je vždy den.
- Vlastní lodě, vraky, plameny a mlha jsou v noci dobře vidět a mlha neoslňuje.
- Hráč začíná na písku kousek od stolu a z ostrůvku nespadne.
- Mraky a lampiony se pomalu pohybují. S přepínačem „Efekty: méně“ se mraky, lampiony ani světlo majáku nehýbou a den a noc se přepnou hned, bez přechodu.
- Do změny nepatří: víc stolů, stany a molo (změna `lobby`). Pravidla, ovládání ani obrazovka se nemění.

## Capabilities

### New Capabilities
- `prostredi`: okolí stolu, den a noc a pohyb hráče po ostrůvku

### Modified Capabilities
Žádné.

## Impact
- **Model:** nový `assets/models/zatoka.model.json`, 204 dílů. Díly ve skupinách `Drobnosti` a `Strom` mají vypnuté `CanQuery`, kolize zůstává.
- **Server:** nový `EnvironmentService`, spouští se před `TableService`.
- **Klient:** nový `EnvironmentController`. `Main.client` ho volá podle `payload.tableLevel`, při odchodu a při přepnutí Efektů.
- **Sdílené:** nová čísla v `Config.luau`.
