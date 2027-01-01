## ADDED Requirements

### Requirement: Simulace plné zátoky
Simulace v Lune SHALL rozehrát 6 partií u 6 stolů najednou s 12 hráči a střídat jejich úkony. V jedné partii soupeř uprostřed souboje odejde. Test MUST ověřit, že ostatní partie doběhnou do konce, každý hráč dostal jen stav svého stolu a v žádném pohledu nejsou nezasažené lodě soupeře.

#### Scenario: Šest partií se střídáním
- **WHEN** simulace střídá výstřely 12 hráčů u 6 stolů a u T4 soupeř odejde po 5 výstřelech
- **THEN** u T4 vyhraje ten, kdo zůstal, 5 dalších partií má vítěze a žádný hráč nedostal stav cizího stolu

#### Scenario: Místa pro příchod
- **WHEN** se rozestaví 12 postav na místa pro příchod
- **THEN** všech 12 míst je na prostředním ostrůvku uvnitř ohrady a každá dvě jsou od sebe aspoň 3 study
