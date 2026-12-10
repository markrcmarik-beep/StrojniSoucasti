## ver: 2026-12-09
# Funkce: hrana()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/hrana.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "hrana.md"), String))
"""
function hrana(inputStr::String, uhel::Real=pi/2, smer::String="out")

    # -----------------------------------------------------------
    # 1) Normalizace vstupu
    # -----------------------------------------------------------
    s = uppercase(strip(inputStr)) # velká písmena
    s = replace(s, r"\s+" => "")   # odstranění všech mezer
    # -----------------------------------------------------------
    # 2) Inicializace výstupu
    # -----------------------------------------------------------
    dims = Dict{Symbol,Any}()
    # -----------------------------------------------------------
    # 3) Tabulka parserů (regex → handler)
    # -----------------------------------------------------------
    parsers = [
        # -------------------------------------------------------
        # PLO / OBD : a x b (+ R)
        # -------------------------------------------------------
        (r"^R(\d+(?:\.\d+)?)$",
    function (m)
        if uhel <= 0 || uhel >= pi
            error("Úhel hrany musí být v rozmezí (0, π) radianů.")
        end
        Rstr = m.captures[1]
        R = occursin('.', Rstr) ? parse(Float64, Rstr) : parse(Int, Rstr) # Pokud obsahuje desetinnou tečku, vrať Float64, jinak Int
        if uhel == pi/2
            S = R^2 - R^2 * (pi/4)  # Plocha
            S_str = "R^2 - R^2 * (π/4)"  # Plocha jako řetězec
            o = (pi/2) * R  # Délka oblouku čtvrtkruhu
            o_str = "(π/2) * R" # Délka oblouku jako řetězec
            a = R          # Délka stěny k hraně
            a_str = "R"    # Délka stěny jako řetězec
        else
            error("Zaoblení je podporováno pouze pro úhel 90° (π/2 rad)")
        end
        dims[:info] = "R"
        dims[:rozmer] = ("R$R")
        dims[:R] = R
        dims[:uhel] = uhel
        dims[:smer] = smer
        dims[:S] = S
        dims[:S_str] = S_str
        dims[:o] = o
        dims[:o_str] = o_str
        dims[:a] = a
        dims[:a_str] = a_str
    end
    ),
    (r"^(\d+(?:\.\d+)?)X(\d+(?:\.\d+)?)(DEG|°)?$",
    function (m)
        if uhel <= 0 || uhel >= pi
            error("Úhel hrany musí být v rozmezí (0, π) radianů.")
        end
        X1 = m.captures[1]
        X2 = m.captures[2]
        x1 = occursin('.', X1) ? parse(Float64, X1) : parse(Int, X1) # Pokud obsahuje desetinnou tečku, vrať Float64, jinak Int
        angle_str = m.captures[3] === nothing ? "" : m.captures[3]
        if angle_str == "DEG" || angle_str == "°"
            angledeg = occursin('.', X2) ? parse(Float64, X2) : parse(Int, X2) # Pokud obsahuje desetinnou tečku, vrať Float64, jinak Int
            angle = deg2rad(angledeg)
            if uhel == pi/2
                x2 = tan(angle) * x1
            else
                co = cos(uhel / 2)^2
                x2 = (tan(angle) * x1) / (2 * co)  # obecný trojúhelník
            end
            oznac = string(x1, "x", angledeg, "˚")
        elseif angle_str == ""
            x2 = occursin('.', X2) ? parse(Float64, X2) : parse(Int, X2) # Pokud obsahuje desetinnou tečku, vrať Float64, jinak Int
            if uhel == pi/2
                angle = tan(x2 / x1)
            else
                angle = atan((2 * cos(uhel / 2)^2 * x2) / x1)  # obecný trojúhelník
            end
            oznac = string(x1, "x", x2)
        else
            error("Neplatný formát úhlu v rozměru hrany.")
        end
        S = x1 * x2 / 2  # Plocha
        S_str = "x1 * x2 / 2"  # Plocha jako řetězec
        o = sqrt(x1^2 + x2^2 - 2 * x1 * x2 * cos(uhel))  # Délka oblouku čtvrtkruhu
        o_str = "sqrt(x1^2 + x2^2 - 2 * x1 * x2 * cos(uhel))" # Délka oblouku jako řetězec
        dims[:info] = "sražení"
        dims[:rozmer] = oznac
        dims[:x1] = x1
        dims[:x2] = x2
        dims[:uhel] = angle
        dims[:smer] = smer
        dims[:S] = S
        dims[:S_str] = S_str
        dims[:o] = o
        dims[:o_str] = o_str
    end
    )
    ]
    # -----------------------------------------------------------
    # 4) Vyhodnocení parserů
    # -----------------------------------------------------------
    for (regex, handler) in parsers
        m = match(regex, s)
        if m !== nothing
            handler(m)
            return dims
        end
    end
    # -----------------------------------------------------------
    # 5) Neznámý tvar
    # -----------------------------------------------------------
    error("Neznámé nebo nepodporované označení profilu: \"$inputStr\"")
end
