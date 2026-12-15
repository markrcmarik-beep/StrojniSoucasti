## ver: 2026-12-15
# Funkce: profilyvlcnI()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profilyvlcnI.jl
## Použité balíčky
# TOML
## Použité uživatelské funkce:
# StrojniSoucasti.vyhodnot_vyraz(), StrojniSoucasti.profilyI4natoceni(),
# StrojniSoucasti.profilyIxy4natoceni(), StrojniSoucasti.profilyIminmax()
###############################################################
## Použité proměnné vnitřní:
#
using TOML
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profilyvlcnI.md"), String))
"""
function profilyvlcnI(tvar1::Dict, velicina::Symbol = :Ix, natoceni=0)
    info = tvar1[:info] # Ziskani informace o tvaru
    velicina in (:Ix, :Iy, :I, :Ixy, :Imin, :Imax) ||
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
    formula_key = nothing
    angle = mod(natoceni, 2*pi) # Normalizace natočení do rozsahu [0, 2π)
    isrot(x, y) = isapprox(x, y; atol=1e-12, rtol=0.0) # Porovnani natočení s tolerancí
    on_principal_axis = isrot(angle, 0) || isrot(angle, pi/2) ||
        isrot(angle, pi) || isrot(angle, 3*pi/2)
    # -----------------------------------------------------------
    # Plocha tyc, obdelnik, ctyrhranna tyc
    if info in ("PLO", "OBD", "4HR")
        section = "PLO_OBD_4HR"
        data[:a], data[:b] = getn(:a), getn(:b)
        if velicina in (:Ix, :Iy)
            suffix = data[:a] == data[:b] ? "(a)" : "(a,b)"
            formula_key = "$(velicina)_$suffix"
        elseif velicina == :Ixy
            if on_principal_axis
                formula_key = "Ixy_(0)"
            else
                Ix = profilyvlcnI(tvar1, :Ix)[1]
                Iy = profilyvlcnI(tvar1, :Iy)[1]
                Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
                Ixy, Ixy_text = profilyIxy4natoceni(Ix, Iy, Ixy, angle, true)
                return Ixy, Ixy_text
            end
        elseif velicina == :I
            if isrot(angle, 0) || isrot(angle, pi)
                I, I_text = profilyvlcnI(tvar1, :Ix)
                return I, I_text
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                I, I_text = profilyvlcnI(tvar1, :Iy)
                return I, I_text
            end
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            I, I_text = profilyI4natoceni(Ix, Iy, Ixy, angle, true)
            return I, I_text
        elseif velicina == :Imin
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            Imin, _, Imin_text, _ = profilyIminmax(Ix, Iy, Ixy, true)
            return Imin, Imin_text
        elseif velicina == :Imax
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            _, Imax, _, Imax_text = profilyIminmax(Ix, Iy, Ixy, true)
            return Imax, Imax_text
        end
    # -----------------------------------------------------------
    # Kruhova tyc, trubka kruhova
    elseif info in ("KR", "TRKR")
        section = "KR_TRKR"
        data[:D] = getn(:D)
        d = getv(:d) === missing ? 0 : getn(:d)
        d != 0 && (data[:d] = d)
        if velicina in (:Ix, :Iy, :I, :Imax, :Imin)
            if d == 0
                formula_key = "I_(D)"
            elseif d > 0
                formula_key = "I_(D,d)"
            end
        elseif velicina == :Ixy
            formula_key = "Ixy_(0)"
        end
    # -----------------------------------------------------------
    # 6HR - Sestihranna tyc (0rad lezi na plose)
    # Sestihranna tyc (s je vzdalenost mezi protilehlymi stranami)
    elseif info == "6HR"
        # Regularni sestihran ma v tezisti izotropni matici setrvacnosti:
        # Ix = Iy a Ixy = 0 pro libovolne natoceni.
        # I_hex = 5*sqrt(3)/144*s^4
        data[:s] = getn(:s)
        if velicina in (:Ix, :Iy)
            formula_key = "I_(s)"
        elseif velicina == :Ixy
            if isrot(angle, 0) || isrot(angle, pi/6) || isrot(angle, pi/3) ||
                isrot(angle, pi/2) || isrot(angle, 2*pi/3) || isrot(angle, 5*pi/6) ||
                isrot(angle, pi) || isrot(angle, 7*pi/6) || isrot(angle, 4*pi/3) ||
                isrot(angle, 3*pi/2) || isrot(angle, 5*pi/3) || isrot(angle, 11*pi/6)
                formula_key = "Ixy_(0)"
            else
                Ix = profilyvlcnI(tvar1, :Ix)[1]
                Iy = profilyvlcnI(tvar1, :Iy)[1]
                Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
                return profilyIxy4natoceni(Ix, Iy, Ixy, angle, true)
            end
        elseif velicina == :I
            if isrot(angle, 0) || isrot(angle, pi/3) || isrot(angle, 2*pi/3) ||
                isrot(angle, pi) || isrot(angle, 4*pi/3) || isrot(angle, 5*pi/3)
                return profilyvlcnI(tvar1, :Ix)
            elseif isrot(angle, pi/6) || isrot(angle, pi/2) || isrot(angle, 5*pi/6) ||
                isrot(angle, 7*pi/6) || isrot(angle, 3*pi/2) || isrot(angle, 11*pi/6)
                return profilyvlcnI(tvar1, :Iy)
            end
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            return profilyI4natoceni(Ix, Iy, Ixy, angle, true)
        elseif velicina == :Imin
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            Imin, _, Imin_text, _ = profilyIminmax(Ix, Iy, Ixy, true)
            return Imin, Imin_text
        elseif velicina == :Imax
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            _, Imax, _, Imax_text = profilyIminmax(Ix, Iy, Ixy, true)
            return Imax, Imax_text
        end
    # -----------------------------------------------------------
    # TR4HR - Trubka ctyrhranna
    elseif info == "TR4HR"
        data[:a], data[:b], data[:t] = getn(:a), getn(:b), getn(:t)

        if velicina == :Ix
            formula_key = "Ix_(a,b,t)"
        elseif velicina == :Iy
            formula_key = "Iy_(a,b,t)"
        elseif velicina == :Ixy
            if on_principal_axis
                formula_key = "Ixy_(0)"
            else
                Ix = profilyvlcnI(tvar1, :Ix)[1]
                Iy = profilyvlcnI(tvar1, :Iy)[1]
                Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
                return profilyIxy4natoceni(Ix, Iy, Ixy, angle, true)
            end
        elseif velicina == :I
            if isrot(angle, 0) || isrot(angle, pi)
                return profilyvlcnI(tvar1, :Ix)
            elseif isrot(angle, pi/2) || isrot(angle, 3*pi/2)
                return profilyvlcnI(tvar1, :Iy)
            end
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            return profilyI4natoceni(Ix, Iy, Ixy, angle, true)
        elseif velicina == :Imin
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            Imin, _, Imin_text, _ = profilyIminmax(Ix, Iy, Ixy, true)
            return Imin, Imin_text
        else # :Imax
            Ix = profilyvlcnI(tvar1, :Ix)[1]
            Iy = profilyvlcnI(tvar1, :Iy)[1]
            Ixy = profilyvlcnI(tvar1, :Ixy, 0)[1]
            _, Imax, _, Imax_text = profilyIminmax(Ix, Iy, Ixy, true)
            return Imax, Imax_text
        end
    # -----------------------------------------------------------
    # Neznamy tvar
    else
        error("Neznamy tvar: $info pro velicinu $velicina")
    end
    formula_key isa AbstractString ||
        error("Nepodporovana velicina: $velicina pro tvar $info")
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
    I = StrojniSoucasti.vyhodnot_vyraz(String(formula), data)
    return I, String(formula_text)
end
