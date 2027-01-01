## Context

- **Zvuky hry:** `SoundFx` pouští krátké zvuky přes `Sound` v `SoundService` klienta, id jsou v `Config.SOUNDS`. Prázdné id se tiše přeskočí.
- **Doporučení Robloxu (best practices 2026-12):** nové audio přes `AudioPlayer` (vlastnost `Asset`) napojený `Wire` na `AudioDeviceOutput` (2D). `Sound` není zastaralý, stávající zvuky zůstanou.
- **Nastavení:** `Progress.Settings { effects, view, language }` ověřuje `Progress.sanitizeSettings` (přesný počet klíčů, povolené hodnoty) a ukládá ho `ProfileCore` s limitem četnosti. Okno `SettingsView` má řádky voleb se dvěma tlačítky.
- **Efekt výstřelu:** `Main.client` (`startEffect`, `finishEffect`) ví, kdy raketa letí a kdy dopadla.

## Goals / Non-Goals

**Goals:**
- Hudba jen na klientovi, řízená čistým `MusicPlan`, který jde testovat v Lune.
- Vypínač uložený v postupu, zpětně kompatibilní se starým nastavením.

**Non-Goals:**
- Jiná skladba v noci, zvuky prostředí, výběr skladby hráčem, 3D zvuk.

## Decisions

- **`MusicPlan.target(state)`:** vstup je `{ seated, effect, music, victory }`, výstup `{ track = "bay" | "table" | "win" | nil, volume }`.
  - `victory` má přednost před skladbou stolu: hraje `win` na `Config.MUSIC.winVolume` (0,45), ostatní ztichnou.
  - `music == "off"` dává `track = nil`.
  - Hlasitost je `Config.MUSIC.volume`, při efektu krát `Config.MUSIC.duck` (0,5).
- **`Music` na klientovi:**
  - dva `AudioPlayer` (zátoka, stůl) ve smyčce, oba přes `Wire` na jeden `AudioDeviceOutput` v `SoundService`;
  - prolnutí tweenem `Volume` za `Config.MUSIC.fade` (1,5 s). Přehrávač, který má hlasitost 0, se zastaví;
  - prázdné id nevytvoří přehrávač, chyba načtení se zapíše jednou přes `warn`.
- **Vítězná písnička:**
  - `Music` má třetí `AudioPlayer` `win` bez smyčky. Před každým spuštěním se přetočí na začátek (`TimePosition = 0`).
  - Při `AudioPlayer.Ended` zavolá `onWinEnded` a `Main.client` nastaví `victory = false`.
  - `Main.client` zapne `victory` ve stejném okamžiku jako dnešní zvuk `win` (`endingSound`, po dopadu poslední rakety), jen při `payload.won`.
  - Vypne ji při změně fáze z `finished` (Hrát znovu), při odchodu od stolu a po konci skladby.
  - Zvuk `win` v `Config.SOUNDS` zůstane prázdný, aby nehrály dvě věci naráz.
- **Nastavení `music`:**
  - `Progress.SETTINGS_VALUES.music = { "on", "off" }`;
  - `sanitizeSettings` přijme 2 až 4 klíče: `effects` a `view` povinné, `language` a `music` volitelné. Chybějící `music` je "on".
  - Podvržená hodnota zahodí celé nastavení jako dnes.
- **Volba v okně:** `SettingsView` dostane řádek „Hudba“ a callback `onMusic(on)`. Na telefonu na šířku (výška 331) se s odpočtem okno se čtyřmi řádky nevejde, proto se mezery mezi řádky zúží z 12 na 6 bodů a řádky zůstanou aspoň 40 bodů vysoké. `Main.client` ji předá `Music` a odešle přes stávající `SettingsSync`.
- **Výběr skladeb:**
  - Při programování najdu v Creator Store (`search_asset`, kategorie Audio, hudba s licencí Robloxu) 3 až 4 kandidáty na každou skladbu.
  - Vybereš je poslechem ve Studiu a id se zapíšou do `Config.MUSIC`.
  - Dokud vybrané nejsou, id jsou prázdná a hra hraje bez hudby.

### Co dostane klient

Nic nového ze serveru kromě uloženého nastavení `music` v souhrnu postupu. Hudbu řídí jen klient.

### Invarianty

Hudba nemění pravidla, výpočty, tahy ani texty partie. Nové texty („Hudba“, „Zapnutá“, „Vypnutá“) nehodnotí dítě (U3). Server dál ověřuje nastavení od klienta, včetně typů a četnosti (F3). M1 až M8, F1, F2, U1, U2 a U4 se nemění.

## Risks / Trade-offs

- **Skladba se nemusí líbit nebo může omrzet.** Vybereš ji poslechem a dá se vyměnit jen změnou id v `Config`.
- **Na telefonu hudba přidá zátěž.** Dva přehrávače hrají nejvýš oba během prolnutí, jinak jeden.
- **Dítě ve škole:** výchozí je zapnutá. Celou hru ztiší nabídka Robloxu a hudbu samotnou vypínač v Nastavení.
