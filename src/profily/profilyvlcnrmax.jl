## ver: 2026-12-16
# Funkce: profilyvlcnrmax()
## Autor: Martin
#
## Cesta uvnitr balicku:
# StrojniSoucasti/src/profily/profilyvlcnrmax.jl
## Pouzite balicky
# TOML
## Pouzite uzivatelske funkce:
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""

"""
function profilyvlcnrmax(tvar1::Dict, velicina::Symbol = :rmax)
    info = tvar1[:info]
    velicina == :rmax || error("Nepodporovana velicina: $velicina pro tvar $info")

    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)

    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    # -----------------------------------------------------------
    # Plocha tyc, obdelnik, Ctyrhranna tyc
    if info in ("PLO", "OBD", "4HR")
        section = "PLO_OBD_4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        if data[:b] == data[:a] || data[:b] == 0
            data[:b] = data[:a]
            formula_key = "rmax_(a)"
        else
            formula_key = "rmax_(a,b)"
        end
    # -----------------------------------------------------------
    # Kruhova tyc
    elseif info in ("KR", "TRKR")
        section = "KR_TRKR"
        data[:D] = getn(:D)
        formula_key = "rmax_(D)"
    # -----------------------------------------------------------
    # Sestihranna tyc (0rad lezi na plose)
    # Sestihranna tyc (s je vzdalenost mezi protilehlymi stranami)
    elseif info == "6HR"
        data[:s] = getn(:s)
        formula_key = "rmax_(s)"
# -----------------------------------------------------------
    # Trubka ctyrhranna
    elseif info == "TR4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        formula_key = "rmax_(a,b)"
    # -----------------------------------------------------------
    # Neznamy tvar
    else
        error("Neznamy tvar: $info pro velicinu $velicina")
    end

    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_tvaru = get(profily_vzorce, section, nothing)
    vzorec_tvaru isa AbstractDict ||
        error("V profilyvlcn.toml chybi sekce [$section].")

    formula = get(vzorec_tvaru, formula_key, nothing)
    formula isa AbstractString ||
        error("V profilyvlcn.toml chybi vzorec $formula_key v sekci [$section].")
    formula_text = get(vzorec_tvaru, "$(formula_key)_text", nothing)
    formula_text isa AbstractString ||
        error("V profilyvlcn.toml chybi text vzorce $(formula_key)_text v sekci [$section].")

    rmax = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return rmax, String(formula_text)
end
