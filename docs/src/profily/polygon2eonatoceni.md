## funkce `polygon2eonatoceni.jl`
## soubor `polygon2eonatoceni.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočítá vzdálenost nejvzdálenějšího bodu obrysu nebo vnitřního otvoru od neutrální osy průřezu pro zadané natočení. Vzdálenost se měří od těžiště průřezu a může být použita při výpočtu průřezového modulu v ohybu.
## Vzor:
eo = polygon2eonatoceni(body, natoceni)
## Vstupní proměnné:
- `body` - jeden nebo více polygonů (skupin bodů):
   - vektor bodů polygonu `[ (x1, y1), (x2, y2), ... ]`,
   - vektor vektorů `[ [x1, y1], [x2, y2], ... ]`,
   - `Tuple` bodů `( (x1, y1), (x2, y2), ... )`,
   - matice `Nx2`,
   - `Tuple` nebo vektor více skupin bodů `(obrys, otvor1, otvor2, ...)` nebo `[obrys, otvor1, otvor2, ...]`, kde první skupina je obrys a případné další skupiny jsou otvory.
- `natoceni` - úhel natočení neutrální osy [rad] (nepovinné, výchozí hodnota 0).

Úhel se normalizuje do rozsahu `[0, 2π)`. U obrysu s otvory se těžiště počítá z celého průřezu a souřadnice všech bodů obrysu i otvorů se berou v potaz při určení maximální vzdálenosti.
## Výstupní proměnné:
- `eo` - vzdálenost nejvzdálenějšího vlákna od neutrální osy [délková jednotka].

Pro vstup `nothing` funkce vrátí `nothing`.
## Příklad:
```julia
body = [(0, 0), (4, 0), (4, 3), (0, 3)]

eo_x = polygon2eonatoceni(body, 0)       # 1.5
eo_y = polygon2eonatoceni(body, pi/2)   # 2.0
eo_45 = polygon2eonatoceni(body, pi/4)  # 3.5 / sqrt(2)

body_s_otvorem = (
    [(0, 0), (10, 0), (10, 10), (0, 10)],
    [(7, 4), (9, 4), (9, 6), (7, 6)],
)
eo = polygon2eonatoceni(body_s_otvorem, 0)
```
