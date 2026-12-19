## funkce `polygon2A.jl`
## soubor `polygon2A.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá plochu obecného průřezu zadaného body obrysu polygonu. Funkce podporuje jednoduchý polygon i těžištěový průřez složený z vnějšího obrysu a jednoho nebo více vnitřních otvorů.
## Vzor:
S = polygon2A(body)
## Vstupní proměnné:
- `body` - jeden z podporovaných tvarů:
   - vektor bodů polygonu `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - matice `Nx2`,
   - pojmenovaná struktura `(obrys = ..., otvory = ...)`.
- položka `obrys` obsahuje body vnějšího obrysu.
- položka `otvory` obsahuje jeden polygon, vektor polygonů nebo `Tuple` polygonů.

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
    obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
    otvory = [
        [(3, 3), (7, 3), (7, 7), (3, 7)],
    ],
)
S = polygon2A(body)
# S = 84.0

S = polygon2A([(0u"mm", 0u"mm"), (4u"mm", 0u"mm"),
                    (4u"mm", 3u"mm"), (0u"mm", 3u"mm")])
# S = 12.0 mm²
```
