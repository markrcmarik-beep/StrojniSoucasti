## ver: 2026-12-18
# Funkce: polygon2eonatoceni()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2eonatoceni.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics(), polygon2kvadratickymoment()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2eonatoceni.md"), String))
"""
function polygon2eonatoceni(body, natoceni=0)
    body === nothing && return nothing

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

    if body isa AbstractVector || body isa AbstractMatrix
        metrics = polygon_metrics(body; include_points=true)
        angle = mod(natoceni, 2*pi)
        eo = max_eo(metrics.points, metrics.cx, metrics.cy, angle)
    elseif body isa NamedTuple{(:obrys, :otvory)}
        metrics = polygon2kvadratickymoment(
            body;
            include_centroid=true,
            include_rings=true,
        )
        cx, cy = metrics.cx, metrics.cy
        angle = mod(natoceni, 2*pi)
        outer_points = polygon_metrics(first(metrics.rings); include_points=true).points
        eo = max_eo(outer_points, cx, cy, angle)
        for ring in Iterators.drop(metrics.rings, 1)
            ring_points = polygon_metrics(ring; include_points=true).points
            eo_ring = max_eo(ring_points, cx, cy, angle)
            eo_ring > eo && (eo = eo_ring)
        end
    else
        throw(ArgumentError(
            "`body` musi byt polygon (vektor bodu nebo matice Nx2) nebo NamedTuple (obrys, otvory).",
        ))
    end

    iszero(eo) && throw(ArgumentError(
        "Nelze urcit eo: vzdalenost krajniho vlakna je nulova.",
    ))
    return eo
end
