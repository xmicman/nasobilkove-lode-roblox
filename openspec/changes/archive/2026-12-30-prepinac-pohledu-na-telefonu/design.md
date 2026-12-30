# Design

## Context
`Main.client.luau` dnes podle `isPhone()` rozhoduje dvě věci: na telefonu se klepnutí na 3D stůl ignoruje a plochá mřížka má režim `own`, `enemy` nebo `hidden` podle fáze. V režimu `hidden` už `BoardFlat` umí telefonní rozvržení bez mřížky: panel vpravo nebo dole a ve volné části obrazovky 3D stůl, kam ho zarámuje `CameraController`. Standardní pohled tedy znamená mít `hidden` po celou dobu a pustit klepnutí na 3D stůl.

## Goals / Non-Goals
**Goals:** přepínat pohled na telefonu bez nového rozvržení a bez změny serveru.

**Non-Goals:** ukládání volby, úpravy kamery a velikosti políček na 3D stole, rozvržení z počítače na telefonu.

## Decisions

**Server a klient.** Server se nemění a klient dostává stejný `MatchState`. Volba pohledu žije jen na klientovi a server se o ní nedozví.

**Kde je volba uložená.** Proměnná na úrovni modulu `Main.client.luau`, mimo jedno sezení u stolu. Skript ve `StarterPlayerScripts` se při obnovení postavy nespouští znovu, takže volba přežije odchod od stolu i novou postavu a zmizí až se zavřením hry. Alternativa: atribut hráče. Zamítnuto, server by ho viděl a nic by z toho neměl.

**Pohled ovlivňuje dvě místa:**
- Režim mřížky: ve standardním pohledu je vždy `hidden`, v kompaktním jako dnes.
- Vstup: klepnutí na 3D stůl se zpracuje na počítači a na telefonu ve standardním pohledu. Kamera rámuje moře soupeře nebo vlastní moře do `freeRect()` stejně jako dnes.

**Tlačítko.** `BoardFlat` dostane tlačítko nahoře v panelu, zarovnané vpravo, vysoké 36 bodů. Panel se o tuto výšku zkrátí. Místo vedle Odejít nestačí: na šířku tam je štítek obtížnosti a vpravo dole tlačítko Robloxu pro skok. Popisek ukazuje, kam se přepne: v kompaktním pohledu „3D stůl“, ve standardním „Mřížka“. Na počítači je tlačítko schované. Klepnutí volá nový callback `onView`, `Main` přepne volbu a znovu vykreslí.

**Zachování míření.** Míření je v `BoardModel` a nezávisí na pohledu, takže při přepnutí zůstane.

## Risks / Trade-offs
- [Políčka na 3D stole jsou na telefonu malá, na šířku asi 20 bodů u bližšího okraje a méně u vzdálenějšího.] → Je to experiment a uživatel si pohled porovná. `pick` bere nejbližší políčko, takže klepnutí do mezery netrefí vedlejší řádek.
- [Klepnutí na 3D stůl pod panelem.] → `InputBegan` s `processed` už ignoruje klepnutí, která zachytilo GUI. Panel má pozadí a je `Active`, ověří se při zkoušce.
