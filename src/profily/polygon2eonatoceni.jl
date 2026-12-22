## ver: 2026-12-18
# Funkce: polygon2eonatoceni()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2eonatoceni.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics(), polygon2I()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2eonatoceni.md"), String))
"""
function polygon2eonatoceni(body, natoceni=0)
    body === nothing && return nothing
    if polygon4test(body, 2) == false
        throw(ArgumentError("`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory)."))
    elseif polygon4prunik(body) == false
        throw(ArgumentError("Polygon je prunikovy, tj. obsahuje prunikove body."))
    end

    max_eo(points, cx, cy, angle) = begin
        sa = sin(angle)
        ca = cos(angle)
        x1, y1 = points[1]
        max_projection = abs((x1 - cx) * sa + (y1 - cy) * ca)
        for (x, y) in Iterators.drop(points, 1)
            vzdalenost = abs((x - cx) * sa + (y - cy) * ca)
            vzdalenost > max_projection && (max_projection = vzdalenost)
        end
        max_projection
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

    angle = mod(natoceni, 2*pi)
    if length(polygons) == 1
        metrics = polygon_metrics(to_polygon(first(polygons)); include_points=true)
        eo = max_eo(metrics.points, metrics.cx, metrics.cy, angle)
    else
        metrics = polygon2I(
            body;
            include_centroid=true,
            include_rings=true,
        )
        cx, cy = metrics.cx, metrics.cy
        outer_points = polygon_metrics(first(metrics.rings); include_points=true).points
        eo = max_eo(outer_points, cx, cy, angle)
        for ring in Iterators.drop(metrics.rings, 1)
            ring_points = polygon_metrics(ring; include_points=true).points
            eo_ring = max_eo(ring_points, cx, cy, angle)
            eo_ring > eo && (eo = eo_ring)
        end
    end

    iszero(eo) && throw(ArgumentError(
        "Nelze urcit eo: vzdalenost krajniho vlakna je nulova.",
    ))
    return eo
end
