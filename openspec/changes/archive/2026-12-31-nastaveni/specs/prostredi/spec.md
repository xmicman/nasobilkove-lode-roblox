## MODIFIED Requirements

### Requirement: Okolí s méně efekty
S Efekty nastavenými v Nastavení na „méně“ se mraky, lampiony ani světlo majáku MUST NOT hýbat a den a noc se MUST přepnout hned, bez přechodu. Lampiony a maják v noci dál svítí. Volba platí i po odchodu od stolu a příště.

#### Scenario: Těžký stůl s méně efekty
- **WHEN** hráč má Efekty na „méně“ a posadí se k těžkému stolu
- **THEN** noc nastane hned, lampiony a maják svítí, ale světlo majáku se neotáčí a lampiony se nehoupou

#### Scenario: Po odchodu
- **WHEN** hráč s Efekty na „méně“ odejde od stolu a stojí na ostrůvku
- **THEN** je hned den a mraky ani lampiony se nehýbou

#### Scenario: Příští hra
- **WHEN** hráč nastaví Efekty na „méně“ a druhý den se připojí znovu
- **THEN** na ostrůvku se mraky ani lampiony nehýbou hned od připojení
