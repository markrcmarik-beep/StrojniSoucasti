## ver: 2026-12-20
# Funkce: polygon2I()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2I.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2I.md"), String))
"""

function polygon2I(
    body;
    include_centroid::Bool=false,
    include_rings::Bool=false,
)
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

    ring_sums(ring, role_sign::Int) = begin
        raw = polygon_metrics(ring; include_sums=true).sums
        sign_raw = sign(raw.sum_cross)
        iszero(sign_raw) && throw(ArgumentError(
            "Degenerovany polygon: plocha vychazi nulova.",
        ))
        factor = role_sign * sign_raw
        (
            sum_cross = factor * raw.sum_cross,
            sum_ix0 = factor * raw.sum_ix0,
            sum_iy0 = factor * raw.sum_iy0,
        )
    end

    combine_sums(a, b) = (
        sum_cross = a.sum_cross + b.sum_cross,
        sum_ix0 = a.sum_ix0 + b.sum_ix0,
        sum_iy0 = a.sum_iy0 + b.sum_iy0,
    )

    isempty(body) && throw(ArgumentError(
        "`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory).",
    ))

    polygons = is_polygon(body) ? (body,) : body
    for ring in polygons
        is_polygon(ring) || throw(ArgumentError(
            "Kazdy polygon musi byt vektor bodu, tuple bodu nebo matice Nx2.",
        ))
    end
    rings = Tuple(to_polygon(ring) for ring in polygons)

    total = ring_sums(first(rings), +1)
    for otvor in Iterators.drop(rings, 1)
        total = combine_sums(total, ring_sums(otvor, -1))
    end
    sums = total

    iszero(sums.sum_cross) && throw(ArgumentError(
        "Degenerovany prurez: plocha vychazi nulova.",
    ))
    s_signed = sums.sum_cross / 2
    s_signed > zero(s_signed) || throw(ArgumentError(
        "Neplatny prurez: plocha obrysu musi byt vetsi nez soucet ploch otvoru."
    ))

    cx, cy = polygon2T(body)
    ix0 = sums.sum_ix0 / 12
    iy0 = sums.sum_iy0 / 12
    Ix = ix0 - s_signed * cy^2
    Iy = iy0 - s_signed * cx^2
    result = (Ix = abs(Ix), Iy = abs(Iy))
    include_centroid && (result = merge(result, (cx = cx, cy = cy)))
    include_rings && (result = merge(result, (rings = rings,)))
    return result
end
