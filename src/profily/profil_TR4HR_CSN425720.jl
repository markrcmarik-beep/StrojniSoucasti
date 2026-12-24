## ver: 2026-12-24
# Funkce: profil_TR4HR_CSN425720()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profil_TR4HR_CSN425720.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# _profilyNactiDB()
###############################################################
## Použité proměnné vnitřní:
#
struct TR4HR_CSN425720
    name::String
    series::String
    standard::String
    standard_info::String
    zkratka::String # zkratka pro rychlejší hledání v tabulce
    zkratka_info::String # popis zkratky - textová informace
    a::Float64
    a_unit::String
    a_info::String
    b::Float64
    b_unit::String
    b_info::String
    t::Float64
    t_unit::String
    t_info::String
    R::Float64
    R_unit::String
    R_info::String
    material::Vector{String}
    Ixy::Float64 # kvadratický moment setrvacnosti Ixy [mm^4] (neni v tabulce, nastaveno na 0)
    Ixy_unit::String # jednotka pro kvadratický moment setrvacnosti Ixy
    Ixy_info::String # popis kvadratického momentu setrvacnosti Ixy
    Imin::Float64 # minimální moment setrvačnosti [mm^4] (neni v tabulce, nastaveno na 0)
    Imin_unit::String # jednotka pro minimální moment setrvačnosti
    Imin_info::String # popis minimálního momentu setrvačnosti
    Imax::Float64 # maximální moment setrvačnosti [mm^4] (neni v tabulce, nastaveno na 0)
    Imax_unit::String # jednotka pro maximální moment setrvačnosti
    Imax_info::String # popis maximálního momentu setrvačnosti
end

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profil_TR4HR_CSN425720.md"), String))
"""
function profil_TR4HR_CSN425720(name::AbstractString)::Union{TR4HR_CSN425720, Nothing}

    rho_ocel_kg_na_m_na_mm2 = 0.00785 # hustota oceli v kg/mm^3 (7.85 g/cm^3 = 0.00785 kg/mm^3)
    koef_rohu_tr4hr = 4 - pi # koeficient pro výpočet plochy zaoblení rohů TR4HR

    function odhadni_R_z_hmotnosti(a::Real, b::Real, t::Real, m::Real)::Float64
        a_val = Float64(a)
        b_val = Float64(b)
        t_val = Float64(t)
        m_val = Float64(m)
        t_val <= 0 && return 0.0

        # Cílová plocha z tabulkové hmotnosti [kg/m] pro ocel ~7850 kg/m^3.
        A_cil = m_val / rho_ocel_kg_na_m_na_mm2 # [mm^2]
        A0 = a_val*b_val - (a_val - 2t_val)*(b_val - 2t_val) # plocha TR4HR bez zaoblení rohů
        A_cil >= A0 && return 0.0

        delta = A0 - A_cil
        delta_v_t = koef_rohu_tr4hr * t_val^2
        R = if delta <= delta_v_t
            sqrt(delta / koef_rohu_tr4hr)
        else
            (delta / koef_rohu_tr4hr + t_val^2) / (2t_val)
        end

        return clamp(R, 0.0, min(a_val, b_val)/2)
    end

    function num_to_string(x::Float64)::String
        if x == floor(x)
            return string(Int(x))  # celočíslo bez tečky
        else
            return string(x)  # desetinné číslo
        end
    end

    name = uppercase(strip(name)) # velká písmena
    name = replace(name, r"\s+" => "")   # odstranění všech mezer
    nadpDB = nothing
    oznaceni = nothing
    # Zkusit rozebrat formát TR4HR_a_x_b_x_t
    m = match(r"^TR4HR(\d+(?:\.\d+)?)X(\d+(?:\.\d+)?)X(\d+(?:\.\d+)?)$", name)
    if m !== nothing
        a = parse(Float64, m.captures[1]) # rozměr
        b = parse(Float64, m.captures[2]) # rozměr
        t = parse(Float64, m.captures[3]) # tloušťka
        if a < b # zajistit a >= b
            #a, b = b, a  # zajistit a >= b
            nadpDB = num_to_string(a) * "x" * num_to_string(b) # nadpis v DB
            oznaceni = "TR4HR " * nadpDB * "x" * num_to_string(t) # označení
        elseif a > b
            nadpDB = num_to_string(a) * "x" * num_to_string(b) # nadpis v DB
            oznaceni = "TR4HR " * nadpDB * "x" * num_to_string(t) # označení
        elseif a == b
            nadpDB = num_to_string(a) # nadpis v DB
            oznaceni = "TR4HR " * nadpDB * "x" * num_to_string(t) # označení
        end
    else
        # Zkusit rozebrat formát TR4HR_a_x_t
        m = match(r"^TR4HR(\d+(?:\.\d+)?)X(\d+(?:\.\d+)?)$", name)
        if m !== nothing
            a = parse(Float64, m.captures[1]) # rozměr
            b = a
            t = parse(Float64, m.captures[2]) # tloušťka
            nadpDB = num_to_string(a) # nadpis v DB
            oznaceni = "TR4HR " * nadpDB * "x" * num_to_string(t) # označení
        end
    end
    nadpDB === nothing && return nothing
    row = _profilyNactiDB("TR4HR", nadpDB; norma="ČSN 42 5720", tloustka=t)
    row === nothing && return nothing
    a = Float64(get(row, "a", a))
    b = Float64(get(row, "b", b))
    t = Float64(get(row, "t", t))
    m_tab = get(row, "m", nothing) # hmotnost z tabulky pro výpočet poloměru
    R_raw = get(row, "R", nothing)
    R_val = R_raw === nothing ? min(t + t/3, 8.0) : Float64(R_raw)

    ma_R_v_tabulce = R_raw !== nothing
    if !ma_R_v_tabulce && m_tab !== nothing
        R_val = odhadni_R_z_hmotnosti(a, b, t, m_tab)
    end

    return TR4HR_CSN425720(
        string(oznaceni), # name
        "TR4HR", # serie
        "\u010CSN425720", # standard
        "norma - textova hodnota", # info o normě
        "ČSN", # zkratka pro rychlejší hledání v tabulce
        "zkratka pro rychlejší hledání v tabulce", # info o zkratce
        a, # rozměr a
        "mm", # jednotka a
        "rozměr a", # info a
        b, # rozměr b
        "mm", # jednotka b
        "rozměr b", # info b
        t, # tloušťka
        "mm", # jednotka t
        "tloušťka", # info t
        R_val, # poloměr
        "mm", # jednotka R
        "poloměr", # info R
        get(row, "material", String[])::Vector{String},
        0.0, # Ixy - kvadratický moment setrvacnosti Ixy [mm^4] (neni v tabulce, nastaveno na 0)
        "mm^4", # jednotka pro kvadratický moment setrvacnosti Ixy
        "kvadratický moment setrvacnosti Ixy [mm^4]", # popis kvadratického momentu setrvacnosti Ixy
        0.0, # Imin - minimální moment setrvačnosti [mm^4] (neni v tabulce, nastaveno na 0)
        "mm^4", # jednotka pro minimální moment setrvačnosti
        "minimální moment setrvačnosti [mm^4]", # popis minimálního momentu setrvačnosti
        0.0, # Imax - maximální moment setrvačnosti [mm^4] (neni v tabulce, nastaveno na 0)
        "mm^4", # jednotka pro maximální moment setrvačnosti
        "maximální moment setrvačnosti [mm^4]" # popis maximálního momentu setrvačnosti
    )
end
