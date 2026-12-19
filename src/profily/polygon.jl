## ver: 2026-12-18
# Funkce: polygon()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon.md"), String))
"""
function polygon(body, vlastnost)
    if body === nothing
        return nothing
    end
    if vlastnost === nothing
        return nothing
    end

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
        return (
            obrys = body.obrys,
            otvory = normalize_openings(body.otvory),
        )
    elseif body isa AbstractVector || body isa AbstractMatrix
        return (
            obrys = body,
            otvory = (),
        )
    end

    throw(ArgumentError(
        "`body` musi byt polygon nebo NamedTuple s polozkami `obrys` a `otvory`.",
    ))
end