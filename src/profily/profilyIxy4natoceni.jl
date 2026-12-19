## ver: 2026-12-17
# Funkce: profilyIxy4natoceni()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyIxy4natoceni.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyIxy4natoceni.md"), String))
"""
function profilyIxy4natoceni(Ix=nothing, Iy=nothing, Ixy=nothing, natoceni=0, text::Bool=false)
    if Ix === nothing || Iy === nothing || Ixy === nothing
        error("Musí být zadány hodnoty Ix, Iy a Ixy.")
    end
    angle = mod(natoceni, 2*pi) # Normalizace natočení do rozsahu [0, 2π)
    Ixyalfa = (Ix - Iy)/2 * sin(2*angle) + Ixy * cos(2*angle)
    if text
        vzorec = "(Ix - Iy)/2 * sin(2*angle) + Ixy * cos(2*angle)"
        return Ixyalfa, vzorec
    else
        return Ixyalfa
    end
end
