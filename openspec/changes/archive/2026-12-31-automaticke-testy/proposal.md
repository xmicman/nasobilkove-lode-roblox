# Proposal

## Why
Každou změnu dnes ověřuje člověk ve Studiu tak, že dohraje partii do konce, často ve dvou oknech. Je to pomalé a chyby v průběhu partie se najdou pozdě. Příklady:
- po usednutí se nevykreslilo rozhraní;
- po Hotovo se nic nezměnilo;
- nebylo poznat, že za soupeře hraje počítač.

Testy v Lune dnes pokrývají jen pravidla. Server a to, co hráč vidí, netestují.

## What Changes
- **Simulace partie v Lune:** `lune run tests/run` nově spustí i celé partie. Skutečný serverový kód partie a postupu poběží s náhražkami Robloxu:
  - hráči a sedadla;
  - posílání zpráv mezi serverem a klientem;
  - úložiště, které umí i selhat;
  - hodiny, které jde posunout dopředu.
  
  Simulovaní hráči posílají stejné úkony jako klient a test kontroluje, co jim server pošle.
- **Co hráč vidí, bez vykreslování:** texty v infu a popisky tlačítek se počítají v čistém modulu `MatchMessages` místo uvnitř `Main.client`. Simulace tak může ověřit, že hráč po Hotovo vidí „Lodě jsou schované. Za chvilku začneme.“ a tlačítko Hotovo je neaktivní.
- **Sada průchodů:**
  - partie s počítačem a ve dvou až do výhry a prohry;
  - odměny a ukládání;
  - odveta a Hrát spolu;
  - odchody v každé fázi;
  - limit na tah;
  - výpadek úložiště;
  - podvržené a příliš časté požadavky.
- **Chování hry se nemění:** `MatchService` a `ProfileService` zůstanou jako tenké vrstvy nad Robloxem a logiku převezmou čisté moduly. Ruční zkouška ve Studiu je jen krátká kontrola, že se nic nerozbilo.

Do změny nepatří:
- testy, které klikají ve Studiu (Studio MCP), a snímky obrazovky (pozdější změna, až bude Studio MCP připojené);
- kontrola vzhledu a rozložení;
- výkon a víc serverů.

## Capabilities

### New Capabilities
- `automaticke-testy`: co simulace pokrývá, jak se spouští a co hlásí.

### Modified Capabilities
- (žádné, chování hry zůstává)

## Impact
- **Sdílené:**
  - nové čisté moduly `src/shared/TableMatch.luau` (dnešní logika `MatchService`) a `src/shared/ProfileCore.luau` (logika `ProfileService`);
  - oba dostanou prostředí (`Env`) s hodinami, plánovačem, náhodou, sedadly, posíláním a úložištěm.
- **Server:** `MatchService` a `ProfileService` jen propojí `TableMatch` a `ProfileCore` s Robloxem: `Players`, `RemoteEvent`, `DataStoreService`, `task`, `os.clock` a `Random`.
- **Klient:** nový čistý `src/client/MatchMessages.luau` (výzva, zpráva k události, řádky infa, popisky a stav tlačítek). `Main.client` ho volá místo vlastních funkcí.
- **Testy:**
  - nové `tests/sim/` (náhražky, virtuální hodiny, simulovaný hráč) a `tests/simulace.luau` s průchody;
  - `tests/run.luau` je spustí;
  - celý běh do 10 sekund.
