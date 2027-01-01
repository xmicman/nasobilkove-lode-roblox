## Context

`Leaderboard.COINS` je jméno hodnoty v `leaderstats`, podle kterého Roblox pojmenuje sloupec v seznamu hráčů. Klient ho čte pro zelený řádek na tabuli (`WorldTexts`) a text skládá `boardMine` v `cs` a `en`. Emoji 🪙 (Unicode 13) písmo Robloxu nemá, 🏆 (Unicode 6) ano.

## Goals / Non-Goals

**Goals:** ikona mincí je na tabuli i v seznamu hráčů vidět.

**Non-Goals:** jiné ikony, vzhled tabule, ukládání.

## Decisions

- **💰 (Unicode 6) místo 🪙:** je ze stejně staré sady jako 🏆, které se na tabuli kreslí dobře. Kreslená mince z tvarů by v seznamu hráčů Robloxu nešla, tam je jen text.
- **Nic se nepřejmenovává:** server vytváří hodnoty v `leaderstats` při vstupu hráče, nový server je rovnou pojmenuje 💰. Úložiště používá vlastní klíče, ne jméno sloupce.

- **Dva labely na sloupec:** jeden víceřádkový text nejde zarovnat na dvě strany. Server vytvoří vedle `Vyhry` a `Mince` label `VyhryCisla` a `MinceCisla` (šířka 0,42 tabule, zarovnání doprava), jména mají šířku 0,3 a zkrátí se na konci. Stejná výška písma 20, takže řádky sedí. Ruční tabuli server labely jen doplní, nic nemaže.
- **Bez „Ty:“ a bez tečky:** řádek je zelený a dole, oslovení nic nepřidá. Výhry a mince odděluje jen mezera, ikony stačí.
- **Vyšší pruh:** 14 % výšky tabule od 0,81, `UIPadding` nahoře 20 % a dole 12 %, protože `TextScaled` nechává místo pod řádkem a text pak působí nalepený nahoru. Sloupce jmen mají výšku 0,5 (10 řádků po 20 bodech se vejde).

## Server a klient

Server mění jméno hodnoty v `leaderstats` (přes sdílený `Leaderboard.COINS`) a přidá labely pro čísla. Klient skládá jména a čísla do dvou labelů a řádek hráče. Atribut `Rows` se nemění, nic nového se neposílá.

## Invarianty

Netýká se matematiky ani férovosti. Texty dál nehodnotí dítě a ukazují jen to, co seznam hráčů už ukazuje.

## Risks / Trade-offs

- Na některém zařízení by 💰 mohlo chybět taky. Zmírnění: ruční zkouška na počítači i v emulátoru telefonu.
