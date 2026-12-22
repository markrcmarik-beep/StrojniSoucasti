## Funkce Julia v1.12
###############################################################
## Popis funkce:
# Výpočet minimálního a maximálního kvadratického momentu Ialfa pro dané natočení profilu 
# z jeho kvadratických momentů Ix, Iy a Ixy.
# ver: 2026-06-22
## Funkce: profilyIminmax()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyIminmax.jl
#
## Vzor:
## vystupni_promenne = profilyIminmax(vstupni_promenne)
## Vstupní proměnné:
# Ix – kvadratický moment pro osu x [mm⁴]
# Iy – kvadratický moment pro osu y [mm⁴]
# Ixy – kvadratický moment součinitele [mm⁴] (volitelný, výchozí hodnota 0)
# text – boolean, zda vrátit i vzorec jako text (volitelný, výchozí hodnota false)
## Výstupní proměnné:
# Imin – minimální kvadratický moment pro dané natočení [mm⁴]
# Imax – maximální kvadratický moment pro dané natočení [mm⁴]
# vzorec – string s použitým vzorcem pro výpočet
# text – boolean, zda vrátit i vzorec jako text (volitelný, výchozí hodnota false)
## Použité balíčky:
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz()
## Příklad:
# Ix = 1000.0
# Iy = 500.0
# Ixy = 200.0
# Imin, Imax, vzorecmin, vzorecmax = profilyIminmax(Ix, Iy, Ixy, true)
# println("Imin: ", Imin, " mm^4, Imax: ", Imax, " mm^4")
# println("Vzorec pro Imin: ", vzorecmin)
# println("Vzorec pro Imax: ", vzorecmax)
#
###############################################################
## Použité proměnné vnitřní:
#
using TOML
function profilyIminmax(Ix=nothing, Iy=nothing, Ixy=nothing, text::Bool=false)
    if Ix === nothing || Iy === nothing || Ixy === nothing
        error("Musí být zadány hodnoty Ix, Iy, Ixy.")
    end

    section = "OBECNE"
    formula_min_key = "Imin_(Ix,Iy,Ixy)"
    formula_max_key = "Imax_(Ix,Iy,Ixy)"
    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_sekce = get(profily_vzorce, section, nothing)
    vzorec_sekce isa AbstractDict ||
        error("V profilyvlcn.toml chybí sekce [$section].")

    formula_min = get(vzorec_sekce, formula_min_key, nothing)
    formula_min isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_min_key v sekci [$section].")
    formula_max = get(vzorec_sekce, formula_max_key, nothing)
    formula_max isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_max_key v sekci [$section].")

    data = Dict{Symbol,Any}(
        :Ix => Ix,
        :Iy => Iy,
        :Ixy => Ixy,
    )
    Imin = StrojniSoucasti.vyhodnot_vyraz(String(formula_min), data)
    Imax = StrojniSoucasti.vyhodnot_vyraz(String(formula_max), data)

    if text
        text_min_key = "$(formula_min_key)_text"
        text_max_key = "$(formula_max_key)_text"
        vzorecmin = get(vzorec_sekce, text_min_key, nothing)
        vzorecmin isa AbstractString ||
            error("V profilyvlcn.toml chybí text vzorce $text_min_key v sekci [$section].")
        vzorecmax = get(vzorec_sekce, text_max_key, nothing)
        vzorecmax isa AbstractString ||
            error("V profilyvlcn.toml chybí text vzorce $text_max_key v sekci [$section].")
        return Imin, Imax, String(vzorecmin), String(vzorecmax)
    else
        return Imin, Imax
    end
end
