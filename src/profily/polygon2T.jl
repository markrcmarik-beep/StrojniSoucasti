## ver: 2026-12-22
# Funkce: polygon2T()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2T.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2T.md"), String))
"""
function polygon2T(body)
    body === nothing && return nothing
    if polygon4test(body, 2) == false
        throw(ArgumentError("`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory)."))
    elseif polygon4prunik(body) == false
        throw(ArgumentError("Polygon je prunikovy, tj. obsahuje prunikove body."))
    end

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) && length(point) == 2
    is_polygon(polygon) =
        polygon isa AbstractMatrix ||
        ((polygon isa AbstractVector || polygon isa Tuple) &&
         length(polygon) >= 3 && all(is_point, polygon))
    to_polygon(polygon) = polygon isa Tuple ? collect(polygon) : polygon

    if !(body isa AbstractVector || body isa AbstractMatrix || body isa Tuple) || isempty(body)
        throw(ArgumentError(
            "`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory).",
        ))
    end

    polygons = is_polygon(body) ? (body,) : body
    for ring in polygons
        is_polygon(ring) || throw(ArgumentError(
            "Kazdy polygon musi byt vektor bodu, tuple bodu nebo matice Nx2.",
        ))
    end

    outer = polygon_metrics(to_polygon(first(polygons)))
    if length(polygons) == 1
        return outer.cx, outer.cy
    end

    area = outer.S
    x_moment = outer.S * outer.cx
    y_moment = outer.S * outer.cy

    for opening in Iterators.drop(polygons, 1)
        opening_metrics = polygon_metrics(to_polygon(opening))
        area -= opening_metrics.S
        x_moment -= opening_metrics.S * opening_metrics.cx
        y_moment -= opening_metrics.S * opening_metrics.cy
    end

    area > zero(area) || throw(ArgumentError(
        "Neplatny prurez: plocha obrysu musi byt vetsi nez soucet ploch otvoru.",
    ))
    return x_moment / area, y_moment / area
end
