# Proposal

## Why
Hra se zkoušela ve webové verzi Robloxu a ukázaly se čtyři chyby:
- okno chatu zakrývá tlačítka Odejít a Album a bere jim klepnutí;
- nadpisové písmo FredokaOne nemá česká písmena s háčkem a kroužkem, takže „ř“, „ě“, „ů“, „č“, „Č“, „Ř“ a „Ť“ vypadají jako z jiného písma;
- po zásahu nejsou vidět výbuch ani plameny;
- prázdný stůl má místo moře dvě bílé desky.

Ve Studiu jsem ověřil:
- chat je zapnutý;
- písmu FredokaOne česká písmena opravdu chybí;
- plameny, jiskry i kouř jsou v aplikaci vidět.

Efekty berou textury i zvuky ze souborů, které má jen nainstalovaná aplikace (`rbxasset://`). Webová verze je nejspíš nemá. Chat navíc odporuje zásadě „Žádný chat“.

## What Changes
- **Bez chatu:** ve hře není okno chatu, pole pro psaní ani bubliny nad hlavou. Tlačítka v rozích jdou vždy stisknout.
- **Česká písma:** nadpisy, tlačítka, okraje desek, tabule žebříčku a nápis „Super-bomba!“ dostanou písmo Nunito (nejsilnější řez). Má všechna česká písmena a je stejně zaoblené. Ostatní texty zůstanou v dnešním písmu, které česká písmena má.
- **Efekty všude:** výbuch, plameny, kouř a zvuky se načítají z obsahu nahraného na Roblox (`rbxassetid://`). Tak fungují v aplikaci, na telefonu i v prohlížeči. Vypadají stejně jako dnes.
- **Moře na prázdném stole:** u stolu, kde hráč nesedí, ukazují obě desky prázdné moře podoby toho stolu (živé moře nebo radar). Nejsou na něm lodě, značky ani čísla na políčkách. Okraj s čísly 1 až 10 zůstává.

Do změny nepatří:
- jiné písmo pro běžný text (Gotham, tedy Montserrat, česká písmena má);
- nové efekty nebo zvuky;
- sledování cizí partie od vedlejšího stolu.

## Capabilities

### New Capabilities
- `rozhrani`: obrazovka bez chatu a písmo, které umí česky.

### Modified Capabilities
- `hraci-stul`: moře na prázdném stole, efekty a zvuky viditelné a slyšitelné na všech zařízeních.

## Impact
- **Projekt:** `default.project.json` nastaví `TextChatService` (bez okna, pole pro psaní a výchozích kanálů).
- **Sdílené:** v `Config` budou písmo nadpisů a čísla obsahu efektů (textury, zvuky).
- **Klient:** `AlbumView`, `BoardFlat`, `MatchPanel`, `SeaSurface`, `ShotFx`, `EndBanner` a `Board3D` vezmou písmo a textury z `Config`. Nový `IdleSea` ukáže moře na stolech, kde hráč nesedí.
- **Server:** `LeaderboardService` dostane písmo z `Config`.
- **Testy:** Lune hlídá, že ve zdrojích není FredokaOne ani `rbxasset://` a že všechny efekty mají číslo obsahu.
