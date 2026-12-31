## ADDED Requirements

### Requirement: Pohled na vlastní moře
V souboji na vlastním tahu SHALL být v panelu tlačítko „Moje moře“, na telefonu i na počítači. Po klepnutí se MUST ukázat vlastní moře: v kompaktním pohledu telefonu na ploché mřížce, jinak kamerou na 3D stole. Tlačítko se MUST změnit na „Zpět na střelbu“. Vidět MUST být vlastní lodě, zásahy, vraky, voda a zvýrazněný poslední výstřel soupeře. Během letu střel a mimo vlastní tah se tlačítko MUST NOT ukazovat.

#### Scenario: Prohlížení na telefonu
- **WHEN** hráč v kompaktním pohledu telefonu je na tahu, zamíří na [6,5] a klepne na „Moje moře“
- **THEN** plochá mřížka ukáže jeho moře s loděmi, panel nabízí „Zpět na střelbu“ a tlačítko výstřelu ani klávesnice nejsou vidět

#### Scenario: Prohlížení na počítači
- **WHEN** hráč na počítači s oknem 1280 × 720 bodů je na tahu a klikne na „Moje moře“
- **THEN** kamera do 1 sekundy přejede na jeho moře a tlačítko se změní na „Zpět na střelbu“

#### Scenario: Co je vidět
- **WHEN** soupeř předtím vystřelil 12 a zasáhl loď hráče na [3,4] a hráč klepne na „Moje moře“
- **THEN** na [3,4] je zásah, políčka čísla 12 jsou zvýrazněná fialově a lodě hráče jsou vidět

### Requirement: Prohlížení vlastního moře je jen dívání
Při prohlížení vlastního moře MUST NOT klepnutí na vlastní moře mířit, střílet ani pokládat loď. Tlačítko výstřelu ani klávesnice se MUST NOT ukazovat a klávesy čísel a Enter MUST NOT nic dělat. Po návratu MUST zůstat zamířené políčko i rozepsané číslo.

#### Scenario: Klepnutí při prohlížení
- **WHEN** hráč při prohlížení klepne na políčko [2,3] svého moře nebo stiskne 2, 4 a Enter
- **THEN** nic se nezamíří, nevystřelí ani nepoloží a tah má dál

#### Scenario: Návrat ke střelbě
- **WHEN** hráč zamíří na [6,5], napíše 3, klepne na „Moje moře“ a pak na „Zpět na střelbu“
- **THEN** je zase vidět moře soupeře se zamířeným [6,5] a tlačítko „Vystřelit 3“

### Requirement: Konec prohlížení vlastního moře
Po 10 sekundách prohlížení se MUST hra sama vrátit na střelbu, stejně jako po klepnutí na „Zpět na střelbu“. Prohlížení se MUST vypnout i tehdy, když tah nebo partie skončí, takže každý nový tah začíná mořem soupeře. Limit na tah MUST běžet beze změny.

#### Scenario: Návrat po 10 sekundách
- **WHEN** hráč zamíří na [6,5], klepne na „Moje moře“ a 10 sekund nic neudělá
- **THEN** kamera i panel se vrátí na střelbu se zamířeným [6,5] a tlačítkem „Moje moře“, po 9,9 sekundy ještě prohlíží

#### Scenario: Limit na tah při prohlížení
- **WHEN** hráč v partii dvou hráčů klepne na „Moje moře“ 55 sekund od začátku tahu
- **THEN** v 60. sekundě uvidí „Jsi na tahu. Vyber políčko a vystřel.“ bez odpočtu a v 65. sekundě je zpět na střelbě

#### Scenario: Další tah
- **WHEN** hráč prohlíží své moře, tah propadne a soupeř vystřelí
- **THEN** na začátku dalšího tahu hráč vidí moře soupeře a tlačítko „Moje moře“

#### Scenario: Mimo vlastní tah
- **WHEN** střílí soupeř nebo letí střela hráče
- **THEN** tlačítko „Moje moře“ se neukazuje
