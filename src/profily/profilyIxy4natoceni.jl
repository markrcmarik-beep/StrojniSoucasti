## ver: 2026-12-22
# Funkce: profilyIxy4natoceni()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyIxy4natoceni.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyIxy4natoceni.md"), String))
"""
function profilyIxy4natoceni(Ix=nothing, Iy=nothing, Ixy=nothing, natoceni=0, text::Bool=false)
    if Ix === nothing || Iy === nothing || Ixy === nothing
        error("Musí být zadány hodnoty Ix, Iy a Ixy.")
    end
    angle = mod(natoceni, 2*pi) # Normalizace natočení do rozsahu [0, 2π)

    section = "OBECNE"
    formula_key = "Ixy_(Ix,Iy,Ixy,angle)"
    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_sekce = get(profily_vzorce, section, nothing)
    vzorec_sekce isa AbstractDict ||
        error("V profilyvlcn.toml chybí sekce [$section].")

    formula = get(vzorec_sekce, formula_key, nothing)
    formula isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_key v sekci [$section].")

    data = Dict{Symbol,Any}(
        :Ix => Ix,
        :Iy => Iy,
        :Ixy => Ixy,
        :angle => angle,
    )
    Ixyalfa = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)

    if text
        text_key = "$(formula_key)_text"
        vzorec = get(vzorec_sekce, text_key, nothing)
        vzorec isa AbstractString ||
            error("V profilyvlcn.toml chybí text vzorce $text_key v sekci [$section].")
        return Ixyalfa, String(vzorec)
    else
        return Ixyalfa
    end
end
