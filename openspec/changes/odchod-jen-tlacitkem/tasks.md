# Tasks

## 1. Server
- [x] 1.1 `TableService`: při obsazení sedadla uložit a vynulovat `JumpHeight` a `JumpPower`, při uvolnění je vrátit. Hned ve Studiu ověřit, že mezerník hráče nezvedne a na telefonu zmizí tlačítko skoku. Kdyby nestačilo, doplnit pojistku na klientovi podle design.md.
- [x] 1.2 `MatchService`: akce `leave`, ověření, že hráč sedí, zničení `SeatWeld` jako v `release`, omezení četnosti stávajícím `ACTION_COOLDOWN`

## 2. Klient
- [x] 2.1 `Main.client`: `leaveSeat` bez `Humanoid.Jump`, jen akce `leave`
- [x] 2.2 `BoardFlat`: dialog „Opravdu odejít? Partie skončí.“ s tlačítky Odejít a Zůstat, ukázat jen ve fázi `placing` a `battle`
- [x] 2.3 `Texts`: texty dialogu, rozšířit `tests/texts.luau`

## 3. Zkouška
- [x] 3.1 `lune run tests/run`, `rojo build -o build.rbxl` a `openspec validate --all --strict` bez chyb
- [x] 3.2 Studio, počítač: mezerník u stolu před partií, při rozmísťování i v souboji, hráč zůstane sedět
- [x] 3.3 Studio: Odejít před partií a po konci partie odejde hned, během rozmísťování a souboje se zeptá, Zůstat nic nezmění, Odejít partii zruší
- [x] 3.4 Studio: po odchodu, po obnovení postavy (Reset) i po novém připojení hráč normálně skáče
- [x] 3.5 Skutečný telefon: tlačítko skoku u stolu není vidět, po odchodu je zase zpátky
