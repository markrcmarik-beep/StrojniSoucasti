# StrojniSoucasti

`StrojniSoucasti` je balíček v jazyce Julia pro technické výpočty ve strojírenství.
Zaměřuje se hlavně na:

- výpočty namáhání strojních součástí (tah, tlak, krut, střih, ohyb, kombinované namáhání),
- výběr materiálů a výpočet dovolených napětí,
- výpočet průřezových charakteristik průřezů a profilů,
- práci se závity, tolerancemi a geometrickými body,
- ukládání textových výstupů a výpočtů hřídele.

## Instalace

Balíček lze nainstalovat přes správce balíčků Julia:

```julia
using Pkg
Pkg.add(url="https://github.com/markrcmarik-beep/StrojniSoucasti")
```

## Rychlý start

```julia
using StrojniSoucasti
using Unitful

mat = materialy("S235")
sigma_dov = dovoleneNapeti("tah", "statický"; mat=mat)

VV, text = namahanitah(
    F = 10u"kN",
    S = 100u"mm^2",
    sigmaDt = sigma_dov,
)
```

Jednotky se zadávají pomocí balíčku `Unitful`. Volitelně lze výsledky ukládat funkcí `ulozvypis`.

## Hlavní exportované funkce

- `hridel` - výpočet rozměrů a kontrol namáhání hřídele.
- `ulozvypis` - uloží textový výpis do souboru.

### Geometrické body

- `bddb2b` - určí bod podle souřadnic, vzdálenosti a směru.
- `bdu2b` - určí bod ze dvou bodů a úhlu.
- `brsb2body` - vytvoří body po sobě jdoucího oblouku.
- `burub2body` - vytvoří body oblouku spojujícího dvě přímky.
- `buub2b` - určí bod ze dvou úhlů a známého bodu.
- `bux2b` - určí bod ve směru osy x ze vzdálenosti a úhlu.
- `bdv2b` - posune soubor bodů o zadanou vzdálenost ve směru vektoru.
- `bSu2b` - otočí body kolem zadaného počátku.
- `ubru2bb` - určí dva body ze vstupního bodu, úhlů a vzdáleností.
- `uu2u` - vypočítá přechodový úhel mezi dvěma úhly.

### Materiály

- `materialy` - vyhledá vlastnosti materiálu ve vestavěných databázích.
- `dovoleneNapeti` - vypočítá dovolené napětí podle způsobu zatížení a materiálu.
- `mezUnavy` - určí mez únavy podle materiálu a parametrů zatížení.

### Namáhání

- `namahanitah` - kontrola a výpočet namáhání tahem.
- `namahanitlak` - kontrola a výpočet namáhání tlakem.
- `namahanikrut` - kontrola a výpočet namáhání krutem.
- `namahanistrih` - kontrola a výpočet namáhání střihem.
- `namahaniohyb` - kontrola a výpočet namáhání ohybem.
- `namahaniotl` - kontrola a výpočet namáhání otlačením.
- `namahanikombinovane` - kontrola kombinovaného namáhání.

Výsledky typicky obsahují číselné hodnoty napětí, porovnání s dovolenými limity a příslušný textový výpis.

### Profily

- `profily` - parsuje označení profilu a vypočítá požadované průřezové charakteristiky.
- `profiltvary` - vytvoří rozměry a definici volného nebo standardního tvaru profilu.
- `profilyvlcn` - vypočítá jednu zadanou charakteristiku volného tvaru profilu.
- `profilyvlcnS` - vypočítá plochu průřezu.
- `profilyvlcnJ` - vypočítá polární nebo torzní konstantu průřezu.
- `profilyvlcnI` - vypočítá kvadratické momenty průřezu.
- `profilyI4natoceni` - transformuje kvadratický moment na obecně natočenou osu.
- `profilyIxy4natoceni` - transformuje deviační kvadratický moment na obecně natočený systém.
- `profilyIminmax` - vypočítá hlavní minimální a maximální kvadratické momenty.
- `profilyvlcnixy` - vypočítá poloměry setrvačnosti `ix`, `iy` nebo `i`.
- `profilyvlcneo` - vypočítá vzdálenost krajního vlákna od těžiště.
- `profilyvlcnWo` - vypočítá průřezový modul v ohybu.
- `profilyvlcnWk` - vypočítá průřezové moduly v krutu.
- `profilyvlcnrmax` - vypočítá maximální poloměr průřezu.

Tyto pomocné a výpočetní funkce jsou dostupné přes jmenný prostor `StrojniSoucasti`, i když nejsou uvedeny v exportním seznamu balíčku.

### Tolerance a závity

- `tolerance` - vypočítá přípustné odchylky a mezní rozměry pro zápis tolerančního pole.
- `zavity` - vyhledá geometrické parametry standardizovaného závitu.

## Další nápovědy

- [Použití balíčku](pouziti.md)
- [API](api.md)
- [Materiály](materialy/materialy.md)
- [Profily](profily/profily.md)

```@autodocs
Modules = [StrojniSoucasti]
Private = true
Order = [:module, :function, :type, :constant]
```
