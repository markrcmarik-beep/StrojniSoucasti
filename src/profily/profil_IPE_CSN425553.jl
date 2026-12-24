## ver: 2026-12-24
# Funkce: profil_IPE_CSN425553()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profil_IPE_CSN425553.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# _profilyNactiDB()
###############################################################
## Použité proměnné vnitřní:
#
struct IPE_CSN425553
    name::String # např. "IPE 100"
    serie::String # např. "IPE"
    standard::String # např. "ČSN 42 5553"
    standard_info::String # popis standardu - textová informace
    zkratka::String # zkratka pro rychlejší hledání v tabulce
    zkratka_info::String # popis zkratky - textová informace
    h::Float64 # vyska profilu [mm]
    h_unit::String
    h_info::String
    b::Float64 # sirka pasnice [mm]
    b_unit::String
    b_info::String
    t1::Float64 # tloustka stojiny [mm]
    t1_unit::String
    t1_info::String
    t2::Float64 # stredni tloustka pasnice [mm]
    t2_unit::String
    t2_info::String
    R::Float64 # polomer zaobleni vyskove spojnice [mm]
    R_unit::String
    R_info::String
    R1::Float64 # polomer zaobleni vnitrni sirky pasnice [mm]
    R1_unit::String
    R1_info::String
    sp::Float64 # sklon příruby [%]
    sp_unit::String
    sp_info::String
    m::Float64 # hmotnost [kg/m]
    m_unit::String
    m_info::String
    material::Vector{String}
    material_info::String
    S::Float64 # plocha prurezu [mm^2]
    S_unit::String
    S_info::String
    Ix::Float64 # moment setrvacnosti podle osy x [mm^4]
    Ix_unit::String
    Ix_info::String
    Wx::Float64 # prurezovy modul podle osy x [mm^3]
    Wx_unit::String
    Wx_info::String
    ix::Float64 # polomer setrvacnosti podle osy x [mm]
    ix_unit::String
    ix_info::String
    Iy::Float64 # moment setrvacnosti podle osy y [mm^4]
    Iy_unit::String
    Iy_info::String
    Ixy::Float64 # kvadratický moment setrvacnosti Ixy [mm^4]
    Ixy_unit::String
    Ixy_info::String
    Imin::Float64 # minimální moment setrvačnosti [mm^4]
    Imin_unit::String
    Imin_info::String
    Imax::Float64 # maximální moment setrvačnosti [mm^4]
    Imax_unit::String
    Imax_info::String
    Wy::Float64 # prurezovy modul podle osy y [mm^3]
    Wy_unit::String
    Wy_info::String
    iy::Float64 # polomer setrvacnosti podle osy y [mm]
    iy_unit::String
    iy_info::String
    Sx::Float64 # staticky moment podle osy x [mm^3]
    Sx_unit::String
    Sx_info::String
    sx::Float64 # staticka hodnota sx [mm]
    sx_unit::String
    sx_info::String
    T::Union{Vector{Float64}, Nothing} # souřadnice těžiště (x, y) [mm]
    T_unit::String
    T_info::String
end
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profil_IPE_CSN425553.md"), String))
"""
function profil_IPE_CSN425553(name::AbstractString)::Union{IPE_CSN425553, Nothing}
    s = uppercase(strip(name))
    s = replace(s, r"\s+" => "")

    m = match(r"^IPE(\d+(?:\.\d+)?)$", s)
    m === nothing && return nothing

    size_raw = String(m.captures[1])
    key = string("IPE", _profil_i_num_key(parse(Float64, size_raw)))
    row = _profilyNactiDB("IPE", key; norma="ČSN 42 5553")
    row === nothing && return nothing

    size_part = key[4:end]
    Ix_val = Float64(get(row, "Ix", 0.0))
    Iy_val = Float64(get(row, "Iy", 0.0))
    Ixy_val = 0.0 # IPE profily jsou symetrické

    sx_val = Float64(get(row, "sx", 0.0))
    sx_mm = sx_val > 0.0 ? sx_val : 0.0
    Sx_from_table = get(row, "Sx", nothing)
    Sx_val = Sx_from_table === nothing ? (sx_mm > 0.0 ? Float64(get(row, "Ix", 0.0)) / sx_mm : 0.0) : Float64(Sx_from_table)

    T_raw = get(row, "T", nothing)
    T = T_raw isa AbstractVector ? map(Float64, T_raw) : nothing

    return IPE_CSN425553(
        string("IPE", " ", size_part), # name
        "IPE", # serie
        "\u010CSN425553", # standard
        "norma - textova hodnota", # standard_info
        "ČSN", # zkratka
        "zkratka pro rychlejší hledání v tabulce", # zkratka_info
        Float64(get(row, "h", 0.0)), # h - vyska profilu [mm]
        "mm",
        "vyska profilu [mm]",
        Float64(get(row, "b", 0.0)), # b - sirka pasnice [mm]
        "mm",
        "sirka pasnice [mm]",
        Float64(get(row, "t1", 0.0)), # t1 - tloustka stojiny [mm]
        "mm",
        "tloustka stojiny [mm]",
        Float64(get(row, "t2", 0.0)), # t2 - stredni tloustka pasnice [mm]
        "mm",
        "stredni tloustka pasnice [mm]",
        Float64(get(row, "R", 0.0)), # R - polomer zaobleni vyskove spojnice [mm]
        "mm",
        "polomer zaobleni vyskove spojnice [mm]",
        Float64(get(row, "R1", 0.0)), # R1 - polomer zaobleni vnitrni sirky pasnice [mm]
        "mm",
        "polomer zaobleni vnitrni sirky pasnice [mm]",
        Float64(get(row, "sp", 0.0)), # sp - sklon priruby [%]
        "%",
        "sklon priruby [%]",
        Float64(get(row, "m", 0.0)), # m - hmotnost [kg/m]
        "kg/m",
        "hmotnost [kg/m]",
        get(row, "material", String[])::Vector{String},
        "Dostupné materiály pro tento profil",
        Float64(get(row, "S", 0.0)), # S - plocha prurezu [mm^2]
        "mm^2",
        "plocha prurezu [mm^2]",
        Ix_val, # Ix - moment setrvacnosti podle osy x [mm^4]
        "mm^4",
        "moment setrvacnosti podle osy x [mm^4]",
        Float64(get(row, "Wx", 0.0)), # Wx - prurezovy modul podle osy x [mm^3]
        "mm^3",
        "prurezovy modul podle osy x [mm^3]",
        Float64(get(row, "ix", 0.0)), # ix - polomer setrvacnosti podle osy x [mm]
        "mm",
        "polomer setrvacnosti podle osy x [mm]",
        Iy_val, # Iy - moment setrvacnosti podle osy y [mm^4]
        "mm^4",
        "moment setrvacnosti podle osy y [mm^4]",
        Ixy_val, # Ixy - kvadratický moment setrvacnosti Ixy [mm^4] (pro symetrický profil je 0)
        "mm^4",
        "kvadratický moment setrvacnosti Ixy [mm^4]",
        min(Ix_val, Iy_val), # Imin - minimální moment setrvačnosti [mm^4]
        "mm^4",
        "minimální moment setrvačnosti [mm^4]",
        max(Ix_val, Iy_val), # Imax - maximální moment setrvačnosti [mm^4]
        "mm^4",
        "maximální moment setrvačnosti [mm^4]",
        Float64(get(row, "Wy", 0.0)), # Wy - prurezovy modul podle osy y [mm^3]
        "mm^3",
        "prurezovy modul podle osy y [mm^3]",
        Float64(get(row, "iy", 0.0)), # iy - polomer setrvacnosti podle osy y [mm]
        "mm",
        "polomer setrvacnosti podle osy y [mm]",
        Sx_val, # Sx - staticky moment podle osy x [mm^3]
        "mm^3",
        "staticky moment prurezu podle osy x [mm^3]",
        sx_mm, # sx - staticka hodnota sx [mm]
        "mm",
        "staticka hodnota sx [mm]",
        T,
        "mm",
        "souřadnice těžiště (x, y) [mm]"
    )
end
