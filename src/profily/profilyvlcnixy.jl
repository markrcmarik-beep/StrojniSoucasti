## ver: 2026-12-17
# Funkce: profilyvlcnixy()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnixy.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.profilyvlcnI(), StrojniSoucasti.profilyvlcnS(),
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnixy.md"), String))
"""
function profilyvlcnixy(tvar1::Dict, velicina::Symbol = :i, natoceni=0)
    info = tvar1[:info] # Ziskani informace o tvaru
    # -----------------------------------------------------------
    # Plocha tyc, obdelnik, Ctyrhranna tyc
    # -----------------------------------------------------------
    # Kruhova tyc
    # -----------------------------------------------------------
    # Trubka kruhova
    # -----------------------------------------------------------
    # Ctyrhranna tyc
    # -----------------------------------------------------------
    # 6HR - Sestihranna tyc (0rad lezi na plose)
    # -----------------------------------------------------------
    # TR4HR - Trubka ctyrhranna
    info in ("PLO", "OBD", "KR", "TRKR", "4HR", "6HR", "TR4HR") ||
        error("Neznamy tvar: $info pro velicinu $velicina")
    velicina in (:ix, :iy, :i) ||
        error("Nepodporovana velicina: $velicina pro tvar $info")

    angle = mod(natoceni, 2*pi)
    isrot(x, y) = isapprox(x, y; atol=1e-12, rtol=0.0)

    inertia_key, formula_key = if velicina == :ix
        :Ix, "ix_(Ix,S)"
    elseif velicina == :iy
        :Iy, "iy_(Iy,S)"
    elseif isrot(angle, 0) || isrot(angle, pi)
        :Ix, "ix_(Ix,S)"
    elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
        :Iy, "iy_(Iy,S)"
    else
        :I, "i_(I,S)"
    end

    inertia = if inertia_key == :I
        StrojniSoucasti.profilyvlcnI(tvar1, :I, angle)[1]
    else
        StrojniSoucasti.profilyvlcnI(tvar1, inertia_key)[1]
    end
    S = StrojniSoucasti.profilyvlcnS(tvar1, :S)[1]
    data = Dict{Symbol,Any}(:S => S, inertia_key => inertia)

    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_tvaru = get(profily_vzorce, "COMMON", nothing)
    vzorec_tvaru isa AbstractDict ||
        error("V profilyvlcn.toml chybí sekce [COMMON].")

    formula = get(vzorec_tvaru, formula_key, nothing)
    formula isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_key v sekci [COMMON].")
    formula_text = get(vzorec_tvaru, "$(formula_key)_text", nothing)
    formula_text isa AbstractString ||
        error("V profilyvlcn.toml chybí text vzorce $(formula_key)_text v sekci [COMMON].")

    i = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return i, String(formula_text)
end
