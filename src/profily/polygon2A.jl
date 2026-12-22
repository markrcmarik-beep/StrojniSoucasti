## ver: 2026-12-18
# Funkce: polygon2A()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2A.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics(), polygon4test(), polygon4prunik()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2A.md"), String))
"""
function polygon2A(body)
    body === nothing && return nothing
    if polygon4test(body, 2) == false
        throw(ArgumentError("`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory)."))
    elseif polygon4prunik(body) == false
        throw(ArgumentError("Polygon je prunikovy, tj. obsahuje prunikove body."))
    end

    is_point(p) = (p isa Tuple || p isa AbstractVector) && length(p) == 2
    is_polygon(p) =
        p isa AbstractMatrix ||
        ((p isa AbstractVector || p isa Tuple) && length(p) >= 3 && all(is_point, p))
    to_polygon(p) = p isa Tuple ? collect(p) : p

    polygons = is_polygon(body) ? (body,) : body
    S = polygon_metrics(to_polygon(first(polygons))).S
    for otvor in Iterators.drop(polygons, 1)
        S -= polygon_metrics(to_polygon(otvor)).S
    end
    return S
end
