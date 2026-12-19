## ver: 2026-12-18
# Funkce: polygon2kvadratickymoment()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2kvadratickymoment.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2kvadratickymoment.md"), String))
"""

function polygon2kvadratickymoment(
    body;
    include_centroid::Bool=false,
    include_rings::Bool=false,
)
    body === nothing && return nothing

    is_point(p) = (p isa Tuple || p isa AbstractVector) && length(p) == 2

    normalize_openings(otvory) = begin
        if otvory isa AbstractMatrix
            return (otvory,)
        elseif otvory isa AbstractVector || otvory isa Tuple
            isempty(otvory) && return ()
            is_point(first(otvory)) && return (otvory,)
            for otvor in otvory
                if !(otvor isa AbstractVector || otvor isa AbstractMatrix || otvor isa Tuple)
                    throw(ArgumentError(
                        "Kazdy otvor musi byt polygon (vektor bodu nebo matice Nx2).",
                    ))
                end
            end
            return otvory
        end
        throw(ArgumentError("`otvory` musi byt polygon nebo kolekce polygonu."))
    end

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

    sums, rings = if body isa NamedTuple{(:obrys, :otvory)}
        total = ring_sums(body.obrys, +1)
        openings = normalize_openings(body.otvory)
        for otvor in openings
            total = combine_sums(total, ring_sums(otvor, -1))
        end
        total, (body.obrys, openings...)
    elseif body isa AbstractVector || body isa AbstractMatrix
        ring_sums(body, +1), (body,)
    else
        throw(MethodError(polygon2kvadratickymoment, (body,)))
    end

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
