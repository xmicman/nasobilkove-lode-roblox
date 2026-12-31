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
Každý text ve hře SHALL mít všechna písmena ve stejném písmu, včetně á, č, ď, é, ě, í, ň, ó, ř, š, ť, ú, ů, ý, ž a jejich velkých tvarů. Nadpisy a tlačítka MUST zůstat zaoblené a silné, aby se dobře četly dětem.

#### Scenario: Slova s háčkem a kroužkem
- **WHEN** hráč uvidí tlačítka Vystřelit, Náhodně a Zůstat, nápis Čtverec a text s „políčko“
- **THEN** „ř“, „ě“, „ů“, „Č“ a „č“ mají stejnou tloušťku a tvar jako ostatní písmena slova

#### Scenario: Tabule žebříčku
- **WHEN** na tabuli v zátoce je nadpis „Žebříček“
- **THEN** „Ž“ a „ř“ jsou ve stejném písmu jako zbytek nadpisu
