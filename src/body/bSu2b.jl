## ver: 2026-12-20
# Funkce: bSu2b()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/body/bSu2b.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "body", "bSu2b.md"), String))
"""
function bSu2b(body::Vector{<:Tuple{<:Real, <:Real}}, natoceni::Real; S::Tuple{<:Real, <:Real}=(0, 0))
    rotovane_body = Vector{Tuple{Float64, Float64}}(undef, length(body))
    sx, sy = S
    for i in eachindex(body)
        x, y = body[i]
        x_rel = x - sx
        y_rel = y - sy
        x_rot = x_rel * cos(natoceni) - y_rel * sin(natoceni) + sx
        y_rot = x_rel * sin(natoceni) + y_rel * cos(natoceni) + sy
        rotovane_body[i] = (x_rot, y_rot)
    end
    return rotovane_body
    
end
