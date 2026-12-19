## funkce `polygon2kvadratickymoment.jl`
## soubor `polygon2kvadratickymoment.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá kvadratické momenty průřezu obecného polygonu vůči hlavním osám těžiště. Podporuje jednoduchý obrys i průřez složený z vnějšího obrysu a jednoho nebo více vnitřních otvorů.
## Vzor:
I = polygon2kvadratickymoment(body;
                              include_centroid=false,
                              include_rings=false)
## Vstupní proměnné:
- `body` - jeden z podporovaných tvarů průřezu:
   - vektor bodů polygonu `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - matice `Nx2`,
   - pojmenovaná struktura `(obrys = ..., otvory = ...)`.
- `include_centroid` - při hodnotě `true` přidá souřadnice těžiště `cx` a `cy` (nepovinné, výchozí hodnota `false`).
- `include_rings` - při hodnotě `true` přidá normalizované obrysy a otvory jako položku `rings` (nepovinné, výchozí hodnota `false`).

Položka `otvory` může být jeden polygon, vektor polygonů nebo `Tuple` polygonů. Souřadnice mohou být číselné nebo jednotkové hodnoty `Unitful`.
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
I = polygon2kvadratickymoment(body)
# I.Ix = 9.0
# I.Iy = 16.0

body_s_otvorem = (
    obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
    otvory = [[(3, 3), (7, 3), (7, 7), (3, 7)]],
)
I = polygon2kvadratickymoment(body_s_otvorem;
                              include_centroid=true,
                              include_rings=true)
# I.Ix = 812.0
# I.Iy = 812.0
```
