## funkce `polygon_metrics.jl`
## soubor `polygon_metrics.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá základní geometrické charakteristiky jedné oblasti omezené body polygonu. Funkce vrací plochu, souřadnice těžiště a polární moment průřezu vzhledem k těžišti. Dále může vrátit maximální vzdálenost bodů od zvoleného nebo těžišťového středu, původní body a pomocné součtové veličiny.
## Vzor:
metrics = polygon_metrics(body; center=nothing, include_rmax=false,
                           include_points=false, include_sums=false)
## Vstupní proměnné:
- `body` - obrys polygonu jako:
   - vektor bodů `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - matice `Nx2`, kde první sloupec obsahuje souřadnice `x` a druhý souřadnice `y`.
- `center` - volitelný bod `(x, y)`, vůči němuž se počítá maximální poloměr `rmax` (výchozí hodnota je těžiště).
- `include_rmax` - při hodnotě `true` přidá výstupní položku `rmax` (nepovinné, výchozí hodnota `false`).
- `include_points` - při hodnotě `true` přidá normalizované body polygonu jako položku `points` (nepovinné, výchozí hodnota `false`).
- `include_sums` - při hodnotě `true` přidá pomocné součtové veličiny jako položku `sums` (nepovinné, výchozí hodnota `false`).

Polygon musí mít alespoň 3 body a nenulovou plochu. Pořadí bodů může být proti nebo po směru hodinových ručiček.
## Výstupní proměnné:
Výstupem je pojmenovaná struktura `NamedTuple` s položkami:
- `S` - absolutní plocha polygonu.
- `cx` - souřadnice `x` těžiště.
- `cy` - souřadnice `y` těžiště.
- `Jp` - polární moment plochy vzhledem k těžišti.
- `rmax` - maximální vzdálenost bodů od těžiště nebo bodu `center`; položka se přidá volbami `include_rmax=true` nebo `center != nothing`.
- `points` - normalizované body polygonu ve formátu `[(x, y), ...]`; přidá se volbou `include_points=true`.
- `sums` - pojmenovaná struktura pomocných součtů `sum_cross`, `sum_cx`, `sum_cy`, `sum_ix0`, `sum_iy0`; přidá se volbou `include_sums=true`.

Pro vstup `nothing` funkce vrátí `nothing`.
## Příklad:
```julia
body = [(0, 0), (4, 0), (4, 3), (0, 3)]

metrics = polygon_metrics(body)
metrics.S   # 12.0
metrics.cx  # 2.0
metrics.cy  # 1.5
metrics.Jp  # 25.0

metrics = polygon_metrics(body; include_rmax=true)
metrics.rmax  # 2.5

body_matrix = [0 0; 4 0; 4 3; 0 3]
polygon_metrics(body_matrix; include_points=true).points
```
