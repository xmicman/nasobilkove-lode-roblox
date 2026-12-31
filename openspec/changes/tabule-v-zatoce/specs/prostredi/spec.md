## ADDED Requirements

### Requirement: Tabule jednoho stylu
Tabule obtížností, žebříček a cedulky u stolů SHALL mít jeden styl: oranžový dřevěný rám se zaoblenou horní lištou, žluté rohy, modré patky, plochu 173a5c a bílé tučné písmo s obrysem 14182a jako `UiTheme`. Velké tabule MUST mít nahoře kulatý žlutý medailon s ikonou. Text MUST být stejně jasný ve dne i v noci a MUST NOT se lesknout. Nápisy MUST skládat klient z `Texts`, server posílá jen kódy a čísla.

#### Scenario: Den a noc
- **WHEN** hráč usedne k těžkému stolu a v zátoce je noc
- **THEN** nápisy na tabulích mají stejnou bílou barvu jako ve dne

#### Scenario: Angličtina
- **WHEN** hráč s angličtinou přijde k tabuli Lehký
- **THEN** vidí „Easy“ a „× 1“, hráč s češtinou na stejné tabuli „Lehký“ a „× 1“

#### Scenario: Telefon
- **WHEN** hráč na telefonu chodí po zátoce se všemi tabulemi
- **THEN** tabule přidají dohromady nejvýš 200 dílů a 24 SurfaceGui

#### Scenario: Ručně postavená zátoka
- **WHEN** ve `Workspace` už je ručně postavená zátoka `Zatoka`
- **THEN** server do ní tabule nestaví a nic v ní nemění
