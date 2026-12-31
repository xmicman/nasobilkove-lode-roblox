## MODIFIED Requirements

### Requirement: Vzhled ve stylu Robloxu
Rozhraní SHALL mít bílé tučné písmo s tmavým obrysem, tlačítka se svislým přechodem, tmavým obrysem, světlou vnitřní linkou a zaoblením a tmavě modrá okna s nadpisem přes horní okraj. Barva tlačítka MUST odpovídat druhu: hlavní akce zelená, pomocná modrá, odejít a zavřít červená, nevybráno a Nastavení šedá, mince žlutá. Neaktivní tlačítko je tmavě šedé se šedým textem. Vybraná volba MUST mít bílý rámeček. Barvy moře a zásahů se nemění.

#### Scenario: Tlačítka při rozmísťování
- **WHEN** hráč rozmísťuje lodě a ještě nemá všechny
- **THEN** Náhodně je šedé s bílým textem, otočení lodě modré, Hotovo tmavě šedé se šedým textem, Odejít červené a všechny texty jsou bílé nebo šedé s tmavým obrysem

#### Scenario: Vybraná volba
- **WHEN** hráč otevře Nastavení s Efekty „vše“
- **THEN** „vše“ je zelené s bílým rámečkem a „méně“ šedé bez rámečku, okno je tmavě modré s nadpisem „Nastavení“ přes horní okraj a „Efekty“ je žlutě

#### Scenario: Stisk
- **WHEN** hráč stiskne tlačítko Vystřelit a drží ho
- **THEN** tlačítko je o kousek menší a po puštění má zase plnou velikost

#### Scenario: Obrys malého písma na telefonu
- **WHEN** hráč na telefonu 667 × 331 bodů čte výpis výstřelů s písmem menším než 14 bodů
- **THEN** obrys má nejvýš 1 bod a písmena „ě“ a „ř“ jsou čitelná a nesplývají

#### Scenario: Šedé Nastavení
- **WHEN** hráč sedí u stolu
- **THEN** tlačítko s ozubeným kolem je šedé (727a8c nahoře, 4a5164 dole) s bílým kolem a Odejít červené
