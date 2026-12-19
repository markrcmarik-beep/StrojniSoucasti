## ver: 2026-12-18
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

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) && length(point) == 2

    normalize_openings(openings) = begin
        if openings isa AbstractMatrix
            return (openings,)
        elseif openings isa AbstractVector || openings isa Tuple
            isempty(openings) && return ()
            is_point(first(openings)) && return (openings,)
            for opening in openings
                if !(opening isa AbstractVector || opening isa AbstractMatrix || opening isa Tuple)
                    throw(ArgumentError(
                        "Kazdy otvor musi byt polygon (vektor bodu nebo matice Nx2).",
                    ))
                end
            end
            return openings
        end
        throw(ArgumentError("`otvory` musi byt polygon nebo kolekce polygonu."))
    end

    if body isa AbstractVector || body isa AbstractMatrix
        metrics = polygon_metrics(body)
        return metrics.cx, metrics.cy
    elseif body isa NamedTuple{(:obrys, :otvory)}
        outer = polygon_metrics(body.obrys)
        area = outer.S
        x_moment = outer.S * outer.cx
        y_moment = outer.S * outer.cy

        for opening in normalize_openings(body.otvory)
            opening_metrics = polygon_metrics(opening)
            area -= opening_metrics.S
            x_moment -= opening_metrics.S * opening_metrics.cx
            y_moment -= opening_metrics.S * opening_metrics.cy
        end

        area > zero(area) || throw(ArgumentError(
            "Neplatny prurez: plocha obrysu musi byt vetsi nez soucet ploch otvoru.",
        ))
        return x_moment / area, y_moment / area
    end

    throw(ArgumentError(
        "`body` musi byt polygon nebo NamedTuple s polozkami `obrys` a `otvory`.",
    ))
end
