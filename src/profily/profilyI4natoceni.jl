## ver: 2026-12-17
# Funkce: profilyI4natoceni()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyI4natoceni.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyI4natoceni.md"), String))
"""
function profilyI4natoceni(Ix=nothing, Iy=nothing, Ixy=nothing, natoceni=0, text::Bool=false)
    if Ix === nothing || Iy === nothing || Ixy === nothing
        error("Musí být zadány hodnoty Ix, Iy, Ixy.")
    end
    angle = mod(natoceni, 2*pi) # Normalizace natočení do rozsahu [0, 2π)
    Ialfa = (Ix + Iy)/2 + (Ix - Iy)/2 * cos(2*angle) + Ixy * sin(2*angle)
    if text
        vzorec = "(Ix + Iy)/2 + (Ix - Iy)/2 * cos(2*angle) + Ixy * sin(2*angle)"
        return Ialfa, vzorec
    else
        return Ialfa
    end
end
