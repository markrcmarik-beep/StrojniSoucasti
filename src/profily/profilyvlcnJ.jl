## ver: 2026-12-14
# Funkce: profilyvlcnJ()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnJ.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
##
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnJ.md"), String))
"""
function profilyvlcnJ(tvar1::Dict, velicina::Symbol = :Jt)
    info = tvar1[:info]
    velicina in (:Jp, :Jt, :J) ||
        error("Neznámá veličina: $velicina pro tvar: $info.")
    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k) # Získání numerické hodnoty parametru
    quantity = velicina == :Jp ? "Jp" : "Jt"
    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    formula_key = quantity
    numeric = false
    # -----------------------------------------------------------
    # Plochá tyč nebo obdélník
    if info in ("PLO", "OBD") # Plochá tyč nebo obdélník
        data[:a], data[:b] = getn(:a), getn(:b)
        formula_key *= "_(a,b)"
        if quantity == "Jt"
            formula_key *= data[:a] <= data[:b] ? "_(a<=b)" : "_(a>b)"
        end
    # -----------------------------------------------------------
    # Kruhová tyč
    elseif info == "KR"
        data[:D] = getn(:D)
        d = getv(:d) === missing ? 0 : getn(:d)
        if d == 0
            section = "KR"
            formula_key *= "_(D)"
        else
            data[:d] = d
            formula_key *= "_(D,d)"
        end
    # -----------------------------------------------------------
    # Trubka kruhová
    elseif info == "TRKR"
        data[:D] = getn(:D)
        d = getn(:d)
        if d == 0
            section = "KR"
            formula_key *= "_(D)"
        else
            data[:d] = d
            formula_key *= "_(D,d)"
        end
    # -----------------------------------------------------------
    # Čtyřhranná tyč
    elseif info == "4HR"
        data[:a] = getn(:a)
        if getv(:b) === missing
            formula_key *= "_(a)"
        else
            data[:b] = getn(:b)
            if quantity == "Jp"
                formula_key *= "_(a,b)"
            else
                formula_key *= "_(a,b)"
                formula_key *= data[:a] <= data[:b] ?
                    "_(a<=b)" : "_(a>b)"
            end
        end
    # -----------------------------------------------------------
    # Trubka čtyřhranná
    elseif info == "TR4HR"
        data[:a], data[:b], data[:t] = getn(:a), getn(:b), getn(:t)
        formula_key *= "_(a,b,t)"
        if min(data[:a], data[:b]) * 0.1 >= data[:t]
            formula_key *= "_(thin)"
        elseif min(data[:a], data[:b]) * 0.5 > data[:t]
            formula_key *= "_(medium)"
        else
            formula_key *= "_numeric_text"
            numeric = true
        end
    # -----------------------------------------------------------
    # Šestihranná tyč
    elseif info == "6HR"
        data[:s] = getn(:s)
        formula_key *= "_(s)"
    # -----------------------------------------------------------
    # neznámý tvar
    else
        error("Neznámý tvar: $info pro veličinu $velicina.")
    end

    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_tvaru = get(profily_vzorce, section, nothing)
    if !(vzorec_tvaru isa AbstractDict)
        error("V profilyvlcn.toml chybí sekce [$section].")
    end

    if numeric
        J_num = StrojniSoucasti.torsion_J_TR4HR_numeric(
            data[:a], data[:b], data[:t],
            nx=150, ny=150, tol=1e-2, maxiter=50000,
        )
        if !(J_num isa Number) || isnan(J_num)
            error("Nedefinovaný výpočet. Tvar: $info pro veličinu: $velicina. " *
                "Selhalo numerické řešení. 'a'=$(data[:a]) 'b'=$(data[:b]) 't'=$(data[:t])")
        end
        formula_text = get(vzorec_tvaru, formula_key, nothing)
        formula_text isa AbstractString ||
            error("V profilyvlcn.toml chybí text vzorce $formula_key v sekci [$section].")
        return J_num, String(formula_text)
    end

    formula = get(vzorec_tvaru, formula_key, nothing)
    formula isa AbstractString ||
        error("V profilyvlcn.toml chybí vzorec $formula_key v sekci [$section].")
    formula_text = get(vzorec_tvaru, "$(formula_key)_text", nothing)
    formula_text isa AbstractString ||
        error("V profilyvlcn.toml chybí text vzorce $(formula_key)_text v sekci [$section].")

    J = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return J, String(formula_text)
end
