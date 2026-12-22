## funkce `polygon2A.jl`
## soubor `polygon2A.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá plochu obecného průřezu zadaného body obrysu polygonu. Funkce podporuje jednoduchý polygon i těžištěový průřez složený z vnějšího obrysu a jednoho nebo více vnitřních otvorů.
## Vzor:
S = polygon2A(body)
## Vstupní proměnné:
- `body` - jeden nebo více polygonů (skupin bodů):
   - vektor bodů polygonu `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - `Tuple` bodů `( (x1, y1), (x2, y2), ... )`,
   - matice `Nx2`,
   - `Tuple` nebo vektor více skupin bodů `(obrys, otvor1, otvor2, ...)` nebo `[obrys, otvor1, otvor2, ...]`, kde první skupina je vnější obrys a případné další skupiny jsou vnitřní otvory.

Plocha se počítá pomocí funkce `polygon_metrics`. Plochy vnitřních otvorů se odečítají od plochy vnějšího obrysu. Směr obcházení obrysu nemusí být předem sjednocen.

Souřadnice mohou být číselné nebo jednotkové hodnoty `Unitful`. Pokud jsou zadány jednotky, výsledek obsahuje příslušnou jednotku plocha, například `mm²`.
## Výstupní proměnné:
- `S` - absolutní plocha polygonu nebo netto plocha obrysu po odečtení otvorů.

Pro vstup `nothing` funkce vrátí `nothing`.
## Příklad:
```julia
S = polygon2A([(0, 0), (4, 0), (4, 3), (0, 3)])
# S = 12.0

body = (
    [(0, 0), (10, 0), (10, 10), (0, 10)],
    [(1, 1), (3, 1), (3, 3), (1, 3)],
    [(5, 5), (9, 5), (9, 9), (5, 9)],
)
S = polygon2A(body)
# S = 80.0

S = polygon2A([(0u"mm", 0u"mm"), (4u"mm", 0u"mm"),
                    (4u"mm", 3u"mm"), (0u"mm", 3u"mm")])
# S = 12.0 mm²
```
