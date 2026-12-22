## ver: 2026-12-21
# Funkce: polygon4test()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon4test.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon4test.md"), String))
"""
function polygon4test(body, rozmer::Int=2)
    rozmer > 0 || return false

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) &&
        length(point) == rozmer &&
        all(coordinate -> coordinate isa Number, point)

    is_polygon(polygon) = begin
        if polygon isa AbstractMatrix
            return size(polygon, 1) >= 3 &&
                   size(polygon, 2) == rozmer &&
                   all(coordinate -> coordinate isa Number, polygon)
        elseif polygon isa AbstractVector || polygon isa Tuple
            return length(polygon) >= 3 && all(is_point, polygon)
        end
        false
    end

    is_polygon(body) && return true
    (body isa AbstractVector || body isa Tuple) &&
        !isempty(body) &&
        all(is_polygon, body)
end
