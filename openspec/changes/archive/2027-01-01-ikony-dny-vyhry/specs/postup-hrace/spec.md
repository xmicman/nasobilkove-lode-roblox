## ADDED Requirements

### Requirement: Dny a výhry jako štítky v albu
Album SHALL ukázat splněné dny a výhry jako dva štítky vedle sebe: ikonu, velké číslo a krátký popisek. Splněné dny MUST mít modrý štítek s kalendářem se zaškrtnutím, výhry zlatý štítek s pohárem. Číslo MUST mít oddělené tisíce jako mince (česky „1 250“, anglicky „1,250“). Na telefonu na šířku 667 × 375 MUST být oba štítky celé vidět bez posouvání.

#### Scenario: Album s dny a výhrami
- **WHEN** hráč se 4 splněnými dny a 12 výhrami otevře album v češtině
- **THEN** vidí modrý štítek s kalendářem, číslem 4 a popiskem „splněné dny“ a vedle něj zlatý štítek s pohárem, číslem 12 a popiskem „výhry“

#### Scenario: Velké číslo a angličtina
- **WHEN** hráč s 1250 výhrami má zvolenou angličtinu
- **THEN** zlatý štítek ukazuje „1,250“ a popisek „wins“

#### Scenario: Telefon
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** oba štítky jsou celé vidět vedle sebe pod denním úkolem a nepřekrývají ho

## MODIFIED Requirements

### Requirement: Vysvětlení v albu
Záložka Album SHALL mít nahoře větu, jak kartu získat, s počtem karet hráče. Vysvětlivka vzácností MUST NOT v albu být, důvod vzácnosti ukazuje detail karty. Karty MUST jít otevřít klepnutím a mít na telefonu dotykovou plochu aspoň 44 × 44 bodů včetně mezery. Celé album MUST zůstat vidět bez posouvání.

#### Scenario: Úvodní věta a vzácnosti
- **WHEN** hráč se 3 kartami otevře album
- **THEN** nahoře vidí „Tref loď číslem a získáš jeho kartu. Máš 3 ze 42.“ a žádné štítky „běžná: 4 místa“ ani jiné vzácnosti s počtem míst

#### Scenario: Dotyk karty na telefonu
- **WHEN** hráč na telefonu na šířku 667 × 375 otevře album
- **THEN** každá karta má dotykovou plochu aspoň 44 × 44 bodů včetně mezery a úvodní věta i všech 42 karet je vidět bez posouvání
