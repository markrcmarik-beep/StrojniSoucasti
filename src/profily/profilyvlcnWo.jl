## ver: 2026-12-17
# Funkce: profilyvlcnWo()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnWo.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz(), StrojniSoucasti.profilyvlcnI(),
# StrojniSoucasti.profilyvlcneo()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnWo.md"), String))
"""
function profilyvlcnWo(tvar1::Dict, velicina::Symbol = :Wo, natoceni=0)
    info = tvar1[:info] # Získání informace o tvaru
    velicina in (:Wx, :Wy, :Wo) ||
        error("Nepodporovana velicina: $velicina pro tvar $info")

    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrati hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k) # Získání numerické hodnoty parametru

    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    formula_key = ""
    angle = mod(natoceni, 2*pi) # Normalizace úhlu do rozsahu [0, 2π)
    isrot(x, y) = isapprox(x, y; atol=1e-12, rtol=0.0) # Porovnani s toleranci pro rotace
    generic_orientation = false
    # -----------------------------------------------------------
    # Plochá tyč, obdélník, čtyřhranná tyč
    if info in ("PLO", "OBD", "4HR")
        section = "PLO_OBD_4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        if velicina == :Wo
            if isrot(angle, 0) || isrot(angle, pi)
                formula_key = data[:a] == data[:b] ? "Wx_(a)" : "Wx_(a,b)"
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                formula_key = data[:a] == data[:b] ? "Wy_(a)" : "Wy_(a,b)"
            else
                generic_orientation = true
            end
        elseif velicina == :Wx
            if data[:a] == data[:b]
                formula_key = "Wx_(a)"
            else
                formula_key = "Wx_(a,b)"
            end
        elseif velicina == :Wy
            if data[:a] == data[:b]
                formula_key = "Wy_(a)"
            else
                formula_key = "Wy_(a,b)"
            end
        end
    # -----------------------------------------------------------
    # Kruhová tyč, trubka kruhová
    elseif info in ("KR", "TRKR")
        section = "KR_TRKR"
        data[:D] = getn(:D)
        data[:d] = getv(:d) === missing ? 0 : getn(:d)
        if iszero(data[:d])
            formula_key = "$(velicina)_(D)"
        else
            formula_key = "$(velicina)_(D,d)"
        end
    # -----------------------------------------------------------
    # Šestihranná tyč (0 rad leží na ploše)
    elseif info == "6HR"
        data[:s] = getn(:s)
        if velicina == :Wx
            formula_key = "Wx_(s)"
        elseif velicina == :Wy
            formula_key = "Wy_(s)"
        elseif isrot(angle, 0) || isrot(angle, pi/3) || isrot(angle, 2*pi/3) ||
            isrot(angle, pi) || isrot(angle, 4*pi/3) || isrot(angle, 5*pi/3)
            formula_key = "Wx_(s)"
        elseif isrot(angle, pi/6) || isrot(angle, pi/2) || isrot(angle, 5*pi/6) ||
            isrot(angle, 7*pi/6) || isrot(angle, 3*pi/2) || isrot(angle, 11*pi/6)
            formula_key = "Wy_(s)"
        else
            generic_orientation = true
        end
    # -----------------------------------------------------------
    # Trubka čtyřhranná
    elseif info == "TR4HR"
        section = "TR4HR"
        data[:a], data[:b], data[:t] = getn(:a), getn(:b), getn(:t)
        if velicina == :Wo
            if isrot(angle, 0) || isrot(angle, pi)
                formula_key = "Wx_(a,b,t)"
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                formula_key = "Wy_(a,b,t)"
            else
                generic_orientation = true
            end
        else
            formula_key = "$(velicina)_(a,b,t)"
        end
    # -----------------------------------------------------------
    # neznámý tvar
    else
        error("Neznámý tvar: $info pro veličinu $velicina")
    end

    if generic_orientation
        data[:I] = StrojniSoucasti.profilyvlcnI(tvar1, :I, angle)[1]
        data[:eo] = StrojniSoucasti.profilyvlcneo(tvar1, :eo, angle)[1]
        section = "COMMON"
        formula_key = "Wo_(I,eo)"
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

    Wo = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return Wo, String(formula_text)
end
