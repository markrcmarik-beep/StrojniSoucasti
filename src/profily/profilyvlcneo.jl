## ver: 2026-12-15
# Funkce: profilyvlcneo()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcneo.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcneo.md"), String))
"""
function profilyvlcneo(tvar1::Dict, velicina::Symbol = :eo, natoceni=0)
    info = tvar1[:info] # Ziskani informace o tvaru
    velicina in (:eo, :ex, :ey) ||
        error("Nepodporovana velicina: $velicina pro tvar $info")
    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrati hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)
    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    angle = mod(natoceni, 2*pi)
    isrot(x, y) = isapprox(x, y; atol=1e-12, rtol=0.0)
    # -----------------------------------------------------------
    # Plocha tyc nebo obdelnik
    if info in ("PLO", "OBD", "4HR")
        section = "PLO_OBD_4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        if velicina == :ex
            formula_key = "ex_(b)"
        elseif velicina == :ey
            formula_key = "ey_(a)"
        elseif velicina == :eo
            if isrot(angle, 0) || isrot(angle, pi)
                formula_key = "ex_(b)"
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                formula_key = "ey_(a)"
            else
                data[:angle] = angle
                formula_key = "eo_(a,b,angle)"
            end
        end
    # -----------------------------------------------------------
    # Kruhová tyč, Trubka kruhová
    elseif info in ("KR", "TRKR")
        section = "KR_TRKR"
        data[:D] = getn(:D)
        formula_key = "eo_(D)"
    # -----------------------------------------------------------
    # Sestihranna tyc
    elseif info == "6HR"
        data[:s] = getn(:s)
        if velicina == :ex
            formula_key = "ex_(s)"
        elseif velicina == :ey
            formula_key = "ey_(s)"
        elseif velicina == :eo
            if isrot(angle, 0) || isrot(angle, 60*pi/180) || isrot(angle, 120*pi/180) || 
                isrot(angle, pi) || isrot(angle, 240*pi/180) || isrot(angle, 300*pi/180)
                formula_key = "ex_(s)"
            elseif isrot(angle, 30*pi/180) || isrot(angle, 90*pi/180) || isrot(angle, 150*pi/180) || 
                isrot(angle, 210*pi/180) || isrot(angle, 270*pi/180) || isrot(angle, 330*pi/180)
                formula_key = "ey_(s)"
            else
                data[:angle] = angle
                formula_key = "eo_(s,angle)"
            end
        end
    # -----------------------------------------------------------
    # Trubka ctyrhranna
    elseif info == "TR4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        if velicina == :ex
            formula_key = "ex_(b)"
        elseif velicina == :ey
            formula_key = "ey_(a)"
        elseif velicina == :eo
            if isrot(angle, 0) || isrot(angle, pi)
                formula_key = "ex_(b)"
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                formula_key = "ey_(a)"
            else
                data[:angle] = angle
                formula_key = "eo_(a,b,angle)"
            end
        end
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
        error("V profilyvlcn.toml chybí sekce [$section].")

    formula = get(vzorec_tvaru, formula_key, nothing)
    formula isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_key v sekci [$section].")
    formula_text = get(vzorec_tvaru, "$(formula_key)_text", nothing)
    formula_text isa AbstractString ||
        error("V profilyvlcn.toml chybí text vzorce $(formula_key)_text v sekci [$section].")

    eo = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return eo, String(formula_text)
end
