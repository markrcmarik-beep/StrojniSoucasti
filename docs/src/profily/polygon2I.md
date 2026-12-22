## funkce `polygon2I.jl`
## soubor `polygon2I.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá kvadratické momenty průřezu obecného polygonu vůči hlavním osám těžiště. Podporuje jednoduchý obrys i průřez složený z vnějšího obrysu a jednoho nebo více vnitřních otvorů.
## Vzor:
I = polygon2I(body;
                              include_centroid=false,
                              include_rings=false)
## Vstupní proměnné:
- `body` - jeden nebo více polygonů (skupin bodů):
   - vektor bodů polygonu `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - `Tuple` bodů `( (x1, y1), (x2, y2), ... )`,
   - matice `Nx2`,
   - `Tuple` nebo vektor více skupin bodů `(obrys, otvor1, otvor2, ...)` nebo `[obrys, otvor1, otvor2, ...]`, kde první skupina je vnější obrys a případné další skupiny jsou vnitřní otvory.
- `include_centroid` - při hodnotě `true` přidá souřadnice těžiště `cx` a `cy` (nepovinné, výchozí hodnota `false`).
- `include_rings` - při hodnotě `true` přidá normalizované obrysy a otvory jako položku `rings` (nepovinné, výchozí hodnota `false`).

Souřadnice mohou být číselné nebo jednotkové hodnoty `Unitful`.
## Výstupní proměnné:
Výstupem je pojmenovaná struktura `NamedTuple` s položkami:
- `Ix` - kvadratický moment průřezu vůči ose x v těžišti `[délka⁴]`.
- `Iy` - kvadratický moment průřezu vůči ose y v těžišti `[délka⁴]`.
- `cx` - souřadnice `x` těžiště; přidá se volbou `include_centroid=true`.
- `cy` - souřadnice `y` těžiště; přidá se volbou `include_centroid=true`.
- `rings` - tuple vnějšího obrysu a otvorů; přidá se volbou `include_rings=true`.

Pro vstup `nothing` funkce vrátí `nothing`.
## Příklad:
```julia
body = [(0, 0), (4, 0), (4, 3), (0, 3)]
I = polygon2I(body)
# I.Ix = 9.0
# I.Iy = 16.0

body_s_otvorem = (
    [(0, 0), (10, 0), (10, 10), (0, 10)],
    [(3, 3), (7, 3), (7, 7), (3, 7)],
)
I = polygon2I(body_s_otvorem;
                              include_centroid=true,
                              include_rings=true)
# I.Ix = 812.0
# I.Iy = 812.0
```
