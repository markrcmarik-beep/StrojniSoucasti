## ver: 2026-12-17
# Funkce: profilyvlcnWk()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnWk.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnWk.md"), String))
"""
function profilyvlcnWk(tvar1::Dict, velicina::Symbol = :Wt)
    info = tvar1[:info] # Získání informace o tvaru
    velicina in (:Wk, :Wt, :Wp) ||
        error("Neznámá veličina: $velicina pro tvar $info")

    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrati hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)

    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    formula_key = string(velicina)
    # -----------------------------------------------------------
    # Kruhová tyč, trubka kruhová
    if info in ("KR", "TRKR")
        section = "KR_TRKR"
        data[:D] = getn(:D)
        d = getv(:d) === missing ? 0 : getn(:d)
        if iszero(d)
            formula_key = "$(velicina)_(D)"
        else
            data[:d] = d
            formula_key = "$(velicina)_(D,d)"
        end
    # -----------------------------------------------------------
    # Čtyřhranná tyč, plochá tyč nebo obdélník
    elseif info in ("4HR", "PLO", "OBD")
        section = "PLO_OBD_4HR"
        data[:a] = getn(:a); data[:b] = getn(:b)
        if data[:a] == data[:b]
            formula_key = "$(velicina)_(a)"
        else
            data[:b] = getn(:b)
            formula_key = "$(velicina)_(a,b)"
        end
    # -----------------------------------------------------------
    # Šestihranná tyč
    elseif info == "6HR" # Šestihranná tyč
        data[:s] = getn(:s)
        formula_key *= "_(s)"
    # -----------------------------------------------------------
    # neznámý tvar
    else
        error("Neznámý tvar: $info pro veličinu $velicina")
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

    W = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return W, String(formula_text)
end
