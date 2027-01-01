# Násobilkové lodě pro Roblox

Hra na Robloxu, veřejně pod názvem **Math Fleet**: lodě na násobilkové tabulce, kde se nestřílí na políčko, ale na číslo.

## Spuštění
1. Nainstaluj [Rokit](https://github.com/rojo-rbx/rokit), Node.js 22.20 nebo novější a v této složce spusť:
   ```bash
   rokit install
   npm install -g @fission-ai/openspec@2.5.0
   lune run tests/run
   ```
2. Spusť `rojo serve`. V Roblox Studiu otevři místo hry, v pluginu Rojo klikni na Connect.
3. Spusť `claude`. Postup práce je v `CLAUDE.md`.

## Stav
Hra je hratelná a je v uzavřeném testování. Hotové chování popisuje `openspec/specs/`, pořadí změn a to, co zbývá, je v `docs/plan.md`.
