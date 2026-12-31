# rozhrani Specification

## Purpose

Obrazovka hry bez chatu a s písmem, které umí všechna česká písmena, aby šly texty dětem číst a tlačítka vždy stisknout.

## Requirements

### Requirement: Bez chatu
Hra MUST NOT ukazovat okno chatu, pole pro psaní zpráv ani bubliny nad postavami. Na všech zařízeních MUST jít stisknout každé tlačítko hry, i v levém horním rohu obrazovky.

#### Scenario: Tlačítka v rohu
- **WHEN** hráč sedí u stolu a klepne na Odejít v levém horním rohu
- **THEN** odejde od stolu a nad tlačítkem není žádné okno chatu

#### Scenario: Klávesa pro chat
- **WHEN** hráč na počítači stiskne klávesu `/`
- **THEN** neotevře se pole pro psaní zprávy

### Requirement: Česká písmena
Každý text ve hře SHALL mít všechna písmena ve stejném písmu, včetně á, č, ď, é, ě, í, ň, ó, ř, š, ť, ú, ů, ý, ž a jejich velkých tvarů. Nadpisy a tlačítka MUST mít silné písmo s obrysem, aby se dobře četla dětem. Když hlavní písmo některý znak nebo řez nemá ve Studiu nebo ve webové verzi, MUST se použít písmo z `Config.FONT_TITLE`.

#### Scenario: Slova s háčkem a kroužkem
- **WHEN** hráč uvidí tlačítka Vystřelit, Náhodně a Zůstat, nápis Čtverec a text s „políčko“
- **THEN** „ř“, „ě“, „ů“, „Č“ a „č“ mají stejnou tloušťku a tvar jako ostatní písmena slova

#### Scenario: Tabule žebříčku
- **WHEN** na tabuli v zátoce je nadpis „Žebříček“
- **THEN** „Ž“ a „ř“ jsou ve stejném písmu jako zbytek nadpisu

#### Scenario: Všechna písmena s háčkem
- **WHEN** se ve Studiu a ve webové verzi zobrazí tlačítko s textem „ěščřžůťďň ĚŠČŘŽŮŤĎŇ“
- **THEN** všechna písmena jsou ve stejném tučném písmu a žádné není nahrazené jiným písmem ani čtverečkem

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
