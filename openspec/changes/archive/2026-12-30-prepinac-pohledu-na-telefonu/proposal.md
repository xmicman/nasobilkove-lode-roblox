# Proposal

## Why
Na telefonu se dnes míří a rozmisťuje jen na ploché mřížce, 3D stůl je vidět jen během tahu soupeře. Chceme vyzkoušet, jak se na telefonu hraje přímo na 3D stole, a porovnat to s kompaktním pohledem, než se rozhodne, který zůstane.

## What Changes
- Na telefonu přibude tlačítko, které přepíná mezi kompaktním a standardním pohledem.
- **Kompaktní pohled** je dnešní chování a zůstává výchozí: plochá mřížka přes část obrazovky.
- **Standardní pohled:** plochá mřížka se neukazuje, hráč míří i rozmisťuje lodě klepnutím na 3D stůl jako na počítači. Panel s příkladem, zprávou, klávesnicí a Odejít zůstává rozvržený pro telefon: na šířku vpravo, na výšku dole. Kamera zarámuje desku do volné části obrazovky.
- Volba platí, dokud hráč hru nezavře, i když mezitím odejde od stolu a znovu si sedne. Nikde se neukládá.
- Na počítači se nic nemění a tlačítko tam není.

Do změny nepatří: ukládání volby mezi návštěvami (přijde se změnou `ukladani-a-odmeny`), jiné rozvržení panelu, změna kamery na počítači a rozhodnutí, který pohled zůstane natrvalo.

## Capabilities

### New Capabilities
- (žádné)

### Modified Capabilities
- `hraci-stul`: „Plochá mřížka na telefonu“ platí jen v kompaktním pohledu a přibude požadavek „Přepínač pohledu na telefonu“.

## Impact
- **Klient:** `Main.client.luau` (volba pohledu, klepnutí na 3D stůl i na telefonu), `BoardFlat.luau` (tlačítko a rozvržení bez mřížky), `Texts.luau` (popisky tlačítka).
- **Server:** beze změny, volba pohledu je jen na klientovi.
- **Testy:** nové texty v `tests/texts.luau`.
