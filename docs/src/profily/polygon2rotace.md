## funkce `polygon2rotace.jl`
## soubor `polygon2rotace.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Rotuje polygon zadaný body obrysu kolem zadaného bodu o úhel `[rad]`.
Funkce podporuje jednoduchý polygon i těžištěový průřez složený z vnějšího obrysu a jednoho nebo více vnitřních otvorů.
## Vzor:
rotovany = polygon2rotace(body, natoceni; S=(sx, sy))
## Vstupní proměnné:
- `body` - jeden z podporovaných tvarů:
   - vektor bodů polygonu `[(x1, y1), (x2, y2), ...]`,
   - vektor vektorů `[[x1, y1], [x2, y2], ...]`,
   - matice `Nx2`,
   - tuple bodů polygonu,
   - pojmenovaná struktura `(obrys = ..., otvory = ...)`.
- `natoceni` - úhel rotace v radiánech.
- `S` - střed rotace; výchozí hodnota je `(0, 0)`.
## Výstupní proměnné:
- `rotovany` - polygon se stejnou reprezentací bodů jako vstupní obrys.

Pro vstup `nothing` funkce vrátí `nothing`.
## Příklad:
```julia
rotovany = polygon2rotace(
    [(0, 0), (4, 0), (4, 3), (0, 3)],
    pi / 2,
)
# [(0.0, 0.0), (0.0, 4.0), (-3.0, 4.0), (-3.0, 0.0)]

rotovany = polygon2rotace(
    [(2, 1), (3, 1), (3, 2)],
    pi / 2,
    S=(1, 1),
)
```