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
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnS.md"), String))
"""
function profilyvlcnS(tvar1::Dict, velicina::Symbol = :S)
    if velicina != :S
        error("Neznámá veličina: $velicina pro tvar: $(tvar1[:info])")
    end
    info = tvar1[:info] # Získání informace o tvaru
    # Pomocné funkce na čtení parametrů
    getv(k) = haskey(tvar1, k) ? tvar1[k] : missing # Vrati hodnotu nebo missing
    to_num(v, name::Symbol) = begin
        v === missing && error("Chybi parametr: $name")
        v isa Number || error("Parametr $name musi byt cislo.")
        v / oneunit(v)
    end
    getn(k::Symbol) = to_num(getv(k), k)
    haskey(tvar1, :R) ? R = getn(:R) : R = missing
    haskey(tvar1, :t) ? t = getn(:t) : t = missing

    # -----------------------------------------------------------
    # Plochá tyč nebo obdélník
    if info in Set(["PLO", "OBD"]) # Plochá tyč nebo obdélník
        a, b = getn(:a), getn(:b)
        if R === missing
            S, S_str = a*b, "a*b" # Vrátí plochu a vzorec pro plochou tyč bez zaoblení
        else
            Sr = StrojniSoucasti.hrana("R$(R)")
            Sr = Sr[:S]
            S, S_str = a*b-4*Sr, "a*b - 4*Sr(R)" # Vrátí plochu a vzorec pro plochu s odečtením zaoblení (4 zaoblení pro 4 rohy)
        end
        return S, S_str
    # -----------------------------------------------------------
    # Kruhová tyč
    elseif info == "KR" # Kruhová tyč
        getv(:d) === missing ? d = 0 : d = getn(:d) # Pokud není zadáno, předpokládáme, že jde o plnou kruhovou tyč
        D = getn(:D)
        if d == 0
            S, S_str = pi*(D/2)^2, "π*(D/2)²" # Vrátí plochu a vzorec pro plochu kruhové tyče
        else
            S, S_str = pi*(D^2 - d^2)/4, "π*(D² - d²)/4" # Vrátí plochu a vzorec pro plochu kruhové trubky
        end
        return S, S_str
    # -----------------------------------------------------------
    # Trubka kruhová
    elseif info == "TRKR" # Trubka kruhová
        D, d = getn(:D), getn(:d)
        if d == 0
            S, S_str = pi*(D/2)^2, "π*(D/2)²" # Vrátí plochu a vzorec pro plochu kruhové tyče
        else
            S, S_str = pi*(D^2 - d^2)/4, "π*(D² - d²)/4" # Vrátí plochu a vzorec pro plochu kruhové trubky
        end
        return S, S_str
    # -----------------------------------------------------------
    # Čtyřhranná tyč
    elseif info == "4HR" # Čtyřhranná tyč
        a = getn(:a)
        if getv(:R) === missing
            return a^2, "a²"
        else
            R = getn(:R)
            Sr = StrojniSoucasti.hrana("R$(R)")
            Sr = Sr[:S]
            return a^2-4*Sr, "a² - 4*Sr(R)" # Vrátí plochu a vzorec pro plochu čtyřhranné tyče s odečtením zaoblení (4 zaoblení pro 4 rohy)
        end
    # -----------------------------------------------------------
    # Šestihranná tyč
    elseif info == "6HR" # Šestihranná tyč
        s = getn(:s)
        return sqrt(3)/2*s^2, "sqrt(3)/2*s^2" # Vrátí plochu a vzorec pro plochu šestihranné tyče
    # -----------------------------------------------------------
    # Trubka čtyřhranná
    elseif info == "TR4HR" # Trubka čtyřhranná
        a, b, t = getn(:a), getn(:b), getn(:t)
        if R === missing
            return a*b - (a-2t)*(b-2t), "a*b - (a-2t)*(b-2t)" # Vrátí plochu a vzorec pro plochu čtyřhranné trubky bez zaoblení
        else
            R > t || error("Parametr R musí být větší než tloušťka stěny t.")
            r = R - t
            SR = StrojniSoucasti.hrana("R$(R)")
            SR = SR[:S]
            Sr = StrojniSoucasti.hrana("R$(r)")
            Sr = Sr[:S]
            return a*b - (a-2t)*(b-2t) - 4*SR + 4*Sr, "a*b - (a-2t)*(b-2t) - 4*Sr(R) + 4*Sr(r)" # Vrátí plochu a vzorec pro plochu čtyřhranné trubky
        end
    # -----------------------------------------------------------
    # neznámý tvar
    else
        error("Neznámý tvar: $info pro veličinu: S") # Vyhodí chybu pro neznámý tvar a veličinu S
    end

end
