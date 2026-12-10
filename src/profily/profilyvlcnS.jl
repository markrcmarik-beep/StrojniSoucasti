## ver: 2026-12-05
# Funkce: profilyvlcnS()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnS.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# StrojniSoucasti.hrana()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnS.md"), String))
"""
function profilyvlcnS(tvar1::Dict, velicina::Symbol = :S)
    if velicina != :S
        error("Neznámá veličina: $velicina pro tvar: $(tvar1[:info])")
    end
    info = tvar1[:info] # Získání informace o tvaru
    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrátí hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)

    data = Dict{Symbol,Any}(:pi => pi)
    section = string(info)
    hasR = haskey(tvar1, :R)
    # -----------------------------------------------------------
    # Plochá tyč nebo obdélník
    if info in ("PLO", "OBD")
        data[:a], data[:b] = getn(:a), getn(:b)
        if hasR
            section *= "-R"
            R = getn(:R)
            data[:Sr_R] = StrojniSoucasti.hrana("R$(R)")[:S]
        end
    # -----------------------------------------------------------
    # Kruhová ty
    elseif info == "KR"
        data[:D] = getn(:D)
        d = getv(:d) === missing ? 0 : getn(:d)
        if d == 0
            section = "KR"
        else
            section = "KR-d"
            data[:d] = d
        end
    # -----------------------------------------------------------
    # Trubka kruhová
    elseif info == "TRKR"
        data[:D] = getn(:D)
        d = getn(:d)
        if d == 0
            section = "KR"
        else
            data[:d] = d
        end
    # -----------------------------------------------------------
    # Čtyřhranná tyč
    elseif info == "4HR"
        data[:a] = getn(:a)
        if hasR
            section *= "-R"
            R = getn(:R)
            data[:Sr_R] = StrojniSoucasti.hrana("R$(R)")[:S]
        end
    # -----------------------------------------------------------
    # Šestihranná tyč
    elseif info == "6HR"
        data[:s] = getn(:s)
    # -----------------------------------------------------------
    # Trubka čtyřhranná
    elseif info == "TR4HR"
        data[:a], data[:b], data[:t] = getn(:a), getn(:b), getn(:t)
        if hasR
            section *= "-Rr"
            R = getn(:R)
            t = data[:t]
            R > t || error("Parametr R musí být větší než tloušťka stěny t.")
            r = R - t
            data[:Sr_R] = StrojniSoucasti.hrana("R$(R)")[:S]
            data[:Sr_r] = StrojniSoucasti.hrana("R$(r)")[:S]
        end
    else
        error("Neznámý tvar: $info pro veličinu: S")
    end

    profily_vzorce = TOML.parsefile(joinpath(
        StrojniSoucasti.cesta_profily,
        "profilyvlcn.toml",
    ))
    vzorec_tvaru = get(profily_vzorce, section, nothing)
    if !(vzorec_tvaru isa AbstractDict)
        error("V profilyvlcn.toml chybí sekce [$section].")
    end

    vzorce = get(vzorec_tvaru, "S", nothing)
    formula_candidates = if vzorce isa AbstractString
        [String(vzorce)]
    elseif vzorce isa AbstractVector
        String[String(v) for v in vzorce if v isa AbstractString]
    else
        String[]
    end
    isempty(formula_candidates) &&
        error("Neplatný vzorec pro veličinu S v sekci [$section].")

    formula = first(formula_candidates)
    S = StrojniSoucasti.vyhodnot_vyraz(formula, data)
    S_text = get(vzorec_tvaru, "S_text", nothing)
    S_text isa AbstractString ||
        error("V profilyvlcn.toml chybí text vzorce S_text v sekci [$section].")

    return S, String(S_text)
end
