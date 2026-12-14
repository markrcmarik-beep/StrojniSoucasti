## ver: 2026-12-12
# Funkce: profilyvlcnWk()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnWk.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnWk.md"), String))
"""
function profilyvlcnWk(tvar1::Dict, velicina::Symbol = :Wt)
    info = tvar1[:info] # Získání informace o tvaru
    # Pomocné funkce na čtení parametrů
    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrati hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)
    # -----------------------------------------------------------
    # Kruhová tyč
    if info == "KR" # Kruhová tyč
        if velicina == :Wk || velicina == :Wt || velicina == :Wp
            getv(:d) === missing ? d = 0 : d = getn(:d)
            D = getn(:D)
            if d == 0
                Wk, Wk_str = pi/16*D^3, "π/16*D³"
            else
                Wk, Wk_str = pi/16*(D^4 - d^4)/D, "π/16*(D⁴ - d⁴)/D"
            end
            return Wk, Wk_str
        else
            error("Neznámá veličina: $velicina pro tvar $info")
        end
    # -----------------------------------------------------------
    # Trubka kruhová
    elseif info == "TRKR" # Trubka kruhová
        if velicina == :Wk || velicina == :Wt || velicina == :Wp
            D, d = getn(:D), getn(:d) # Vnější a vnitřní průměr
            Wk, Wk_str = pi/16*(D^4 - d^4)/D, "π/16*(D⁴ - d⁴)/D"
            return Wk, Wk_str
        else
            error("Neznámá veličina: $velicina pro tvar $info")
        end
    # -----------------------------------------------------------
    # Čtyřhranná tyč
    elseif info == "4HR" # Čtyřhranná tyč
        if velicina == :Wp
            if getv(:b) === missing
                a = getn(:a) # Strana
                return sqrt(2)/6*a^3, "sqrt(2)/6*a³"
            end
        elseif velicina == :Wt || velicina == :Wk
            if getv(:b) === missing
                a = getn(:a) # Strana
                return 0.208*a^3, "0.208*a³"
            end
        else
            error("Neznámá veličina: $velicina pro tvar $info")
        end
    # -----------------------------------------------------------
    # Plochá tyč nebo obdélník
    elseif info in Set(["PLO", "OBD"]) # Plochá tyč nebo obdélník
        if velicina == :Wk
            a, b = getn(:a), getn(:b) # Šířka a výška
            return 0.25*a*b^2, "a*b*sqrt(a^2 + b^2)/6"
        elseif velicina == :Wt
            a, b = getn(:a), getn(:b) # Šířka a výška
            return a*b^2/4*(1 - 0.63*b/a + 0.052*(b/a)^5), 
                "a*b²/4*(1 - 0.63*b/a + 0.052*(b/a)^5)" # ??????????????
        elseif velicina == :Wp
            a, b = getn(:a), getn(:b) # Šířka a výška
            return a*b^2/6, "a*b²/6"
        else
            error("Neznámá veličina: $velicina pro tvar $info")
        end
    # -----------------------------------------------------------
    # Šestihranná tyč
    elseif info == "6HR" # Šestihranná tyč
        if velicina == :Wk
            s = getn(:s) # Strana
            return 5*sqrt(3)/8*s^3, "5*sqrt(3)/8*s³"
        elseif velicina == :Wt
            s = getn(:s) # Strana
            return 0.98*s^3, "0.98*s³"
        elseif velicina == :Wp
            s = getn(:s) # Strana
            return 0.866*s^3, "0.866*s³"
        else
            error("Neznámá veličina: $velicina pro tvar $info")
        end
    # -----------------------------------------------------------
    # neznámý tvar
    else
        error("Neznámý tvar: $info pro veličinu $velicina")
    end

end
