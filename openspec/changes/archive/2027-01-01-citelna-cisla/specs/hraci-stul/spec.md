## ADDED Requirements

### Requirement: Čitelná čísla na moři
Číslo na políčku moře SHALL mít proti svému políčku kontrast aspoň 4,5 včetně zesvětlení podle dosahu, a to ve všech barvách moře, na 3D stole i na ploché mřížce. Na zesvětleném políčku MUST být tmavé číslo se světlým obrysem, pokud je čitelnější než bílé. Číslo MUST zabrat aspoň 70 % výšky políčka. Deska u stolu MUST vyplnit celou volnou část obrazovky a čísla na okrajích mřížky MUST zůstat vidět celá.

#### Scenario: Nejsvětlejší zesvětlení v moři Bonbony
- **WHEN** hráč s mořem Bonbony vidí na lehkém stole políčko 24 s nejvyšším stupněm zesvětlení
- **THEN** číslo 24 je tmavé se světlým obrysem a kontrast proti políčku je aspoň 4,5 (bílé by mělo 1,4)

#### Scenario: Políčko bez zesvětlení
- **WHEN** políčko 49 na lehkém stole nemá zesvětlení
- **THEN** číslo 49 zůstane bílé s tmavým obrysem jako dnes

#### Scenario: Usednutí na počítači
- **WHEN** hráč usedne ke stolu na obrazovce 1920 × 1080
- **THEN** deska vyplní volnou část obrazovky na šířku nebo na výšku (dnes 90 %) a čísla 1 až 10 na okrajích jsou vidět celá
