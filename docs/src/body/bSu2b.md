## funkce `bSu2b.jl`
## soubor `bSu2b.jl`
## Funkce Julia v1.12
###############################################################
## Popis funkce:
Rotuje body zadané jako souřadnicové dvojice o úhel `[rad]` kolem zadaného středu. Výchozím středem rotace je bod `(0, 0)`. Rotace probíhá proti směru hodinových ručiček pro kladný úhel a po směru hodinových ručiček pro záporný úhel.
## Vzor:
```julia
rotovane_body = bSu2b(body, natoceni)
rotovane_body = bSu2b(body, natoceni; S=(sx, sy))
```
## Vstupní proměnné:
- `body::Vector{<:Tuple{<:Real, <:Real}}` – vektor bodů ve formátu `[(x1, y1), (x2, y2), ...]`.
- `natoceni::Real` – úhel rotace. Rotace probíhá proti směru hodinových ručiček pro kladný úhel a po směru hodinových ručiček pro záporný úhel. [rad]
- `S::Tuple{<:Real, <:Real}` – střed rotace; výchozí hodnota je `(0, 0)`.
## Výstupní proměnné:
- `rotovane_body::Vector{Tuple{Float64, Float64}}` – vektor souřadnic rotovaných bodů ve stejném pořadí jako vstupní body.
## Příklad:
```julia
using StrojniSoucasti

body = [(1, 0), (0, 1), (-1, 0)]
rotovane_body = StrojniSoucasti.bSu2b(body, pi / 2)
# [(0.0, 1.0), (-1.0, 0.0), (0.0, -1.0)]

rotovane_body_kolem_stredu = StrojniSoucasti.bSu2b(
    [(2, 1), (3, 1), (3, 2)],
    pi / 2;
    S=(1, 1),
)
# [(1.0, 2.0), (1.0, 3.0), (0.0, 3.0)]
```