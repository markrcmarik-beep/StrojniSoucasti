## ver: 2026-12-18
# Funkce: polygon2A()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2A.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2A.md"), String))
"""
function polygon2A(body)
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

    if body isa NamedTuple{(:obrys, :otvory)}
        S = polygon_metrics(body.obrys).S
        for otvor in normalize_openings(body.otvory)
            S -= polygon_metrics(otvor).S
        end
        return S
    elseif body isa AbstractVector || body isa AbstractMatrix
        return polygon_metrics(body).S
    end

    throw(ArgumentError(
        "`body` musi byt polygon nebo NamedTuple s polozkami `obrys` a `otvory`.",
    ))
end
