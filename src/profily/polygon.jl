## ver: 2026-12-21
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
function polygon(body::Tuple, args::String...)
    if body === nothing
        return nothing
    elseif !(body isa Tuple)
        throw(ArgumentError("Neplatný vstup: $body. Očekává se tuple polygonu."))
    elseif polygon4test(body,2) == false # ověření, zda je vstupní tuple platným polygonem
        throw(ArgumentError("Neplatný polygon: $body."))
    elseif polynom4prunik(body) == false # ověření, zda polygon je průnikem
        throw(ArgumentError("Polygon je průnikem: $body."))
    end


    vlastnosti = ["A","T", "I", "Ix", "Iy", "Ixy", "Imin", "Imax", "J", "Jp", "Jt", 
    "rmax", "i", "ix", "iy", "Sx", "Wo", "Wx", "Wy", "Wk", "Wt"]
    for arg in args
        if !(arg in vlastnosti)
            throw(ArgumentError(
                "Neplatny argument: $arg. Povolené hodnoty: $(join(vlastnosti, ", "))",
            ))
        end
    end
    obrys = body[1]
    if length(body) > 1
        otvory = body[2:end]
    else
        otvory = []
    end
if args == "A"
    hodn_A = StrojniSoucasti.polygon2A(obrys, otvory)
    return hodn_A
elseif args == "T"
    hodn_T = StrojniSoucasti.polygon2T(obrys, otvory)
    return hodn_T
end

end
