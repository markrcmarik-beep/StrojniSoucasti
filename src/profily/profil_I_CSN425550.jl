## ver: 2026-12-24
# Funkce: profil_I_CSN425550()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/profil_I_CSN425550.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# _profilyNactiDB()
###############################################################
## Použité proměnné vnitřní:
#
struct I_CSN425550
    name::String # např. "I 100"
    serie::String # např. "I"
    standard::String # např. "ČSN 42 5550"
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
    m::Union{Float64, Nothing} # hmotnost [kg/m]
    m_unit::String
    m_info::String
    material::Vector{String}
    material_info::String
    S::Union{Float64, Nothing} # plocha prurezu [mm^2]
    S_unit::String
    S_info::String
    Ix::Union{Float64, Nothing} # moment setrvacnosti podle osy x [mm^4]
    Ix_unit::String
    Ix_info::String
    Wx::Union{Float64, Nothing} # prurezovy modul podle osy x [mm^3]
    Wx_unit::String
    Wx_info::String
    ix::Union{Float64, Nothing} # polomer setrvacnosti podle osy x [mm]
    ix_unit::String
    ix_info::String
    Iy::Union{Float64, Nothing} # moment setrvacnosti podle osy y [mm^4]
    Iy_unit::String
    Iy_info::String
    Ixy::Union{Float64, Nothing} # kvadratický moment [mm^4]
    Ixy_unit::String
    Ixy_info::String
    Imin::Union{Float64, Nothing} # minimální moment setrvačnosti [mm^4]
    Imin_unit::String
    Imin_info::String
    Imax::Union{Float64, Nothing} # maximální moment setrvačnosti [mm^4]
    Imax_unit::String
    Imax_info::String
    Wy::Union{Float64, Nothing} # prurezovy modul podle osy y [mm^3]
    Wy_unit::String
    Wy_info::String
    Jp::Union{Float64, Nothing} # Polární moment setrvačnosti [mm^4]
    Jp_unit::String
    Jp_info::String
    Jt::Union{Float64, Nothing} # Torsní moment setrvačnosti [mm^4]
    Jt_unit::String
    Jt_info::String
    J::Union{Float64, Nothing} # Torsní moment setrvačnosti [mm^4]
    J_unit::String
    J_info::String
    Wk::Union{Float64, Nothing} # Kroutící průřezový modul [mm^3]
    Wk_unit::String
    Wk_info::String
    iy::Union{Float64, Nothing} # polomer setrvacnosti podle osy y [mm]
    iy_unit::String
    iy_info::String
    Sx::Union{Float64, Nothing} # staticky moment podle osy x [mm^3]
    Sx_unit::String
    Sx_info::String
    sx::Union{Float64, Nothing} # staticka hodnota sx [mm]
    sx_unit::String
    sx_info::String
    T::Union{Vector{Float64}, Nothing} # souřadnice těžiště (x, y) [mm]
    T_unit::String
    T_info::String
end
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "profil_I_CSN425550.md"), String))
"""
function profil_I_CSN425550(name::AbstractString)::Union{I_CSN425550, Nothing}
    s = uppercase(strip(name))
    s = replace(s, r"\s+" => "")

    m = match(r"^I(\d+(?:\.\d+)?)$", s)
    m === nothing && return nothing

    size_raw = String(m.captures[1])
    key = string("I", _profil_i_num_key(parse(Float64, size_raw)))
    row = _profilyNactiDB("I", key; norma="ČSN 42 5550")
    row === nothing && return nothing

    size_part = key[2:end]
    Ix = haskey(row, "Ix") ? Float64(row["Ix"]) : nothing
    Iy = haskey(row, "Iy") ? Float64(row["Iy"]) : nothing
    Ixy = Float64(get(row, "Ixy", 0.0))
    sx_val = get(row, "sx", nothing)
    sx = sx_val !== nothing ? (sx_val > 0.0 ? sx_val : 0.0) : nothing
    #sx = (v = get(row, "sx", nothing); v === nothing ? nothing : max(v, 0.0))
    Sx_from_table = get(row, "Sx", nothing) # Sx z tabulky, pokud je k dispozici
    Sx = Sx_from_table === nothing ? (Ix!==nothing && sx!==nothing ? (sx > 0.0 ? Ix / sx : 0.0) : nothing) : Float64(Sx_from_table)
    T_raw = get(row, "T", nothing)
    T = T_raw === nothing ? nothing : (T_raw isa AbstractVector ? map(Float64, T_raw) : Float64(T_raw))
    return I_CSN425550(
        string("I", " ", size_part), # name
        "I", # serie
        "\u010CSN425550", # standard
        "norma - textova hodnota", # info o normě
        "ČSN", # zkratka pro rychlejší hledání v tabulce
        "zkratka pro rychlejší hledání v tabulce", # info o zkratce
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
        haskey(row, "m") ? Float64(get(row, "m", 0.0)) : nothing, # m - hmotnost [kg/m]
        "kg/m",
        "hmotnost [kg/m]",
        get(row, "material", String[])::Vector{String},
        "Dostupné materiály pro tento profil",
        haskey(row, "S") ? Float64(get(row, "S", 0.0)) : nothing, # S - plocha prurezu [mm^2]
        "mm^2",
        "plocha prurezu [mm^2]",
        Ix, # Ix - moment setrvacnosti podle osy x [mm^4]
        "mm^4",
        "moment setrvacnosti podle osy x [mm^4]",
        haskey(row, "Wx") ? Float64(get(row, "Wx", 0.0)) : nothing, # Wx - prurezovy modul podle osy x [mm^3]
        "mm^3",
        "prurezovy modul podle osy x [mm^3]",
        haskey(row, "ix") ? Float64(get(row, "ix", 0.0)) : nothing, # ix - polomer setrvacnosti podle osy x [mm]
        "mm",
        "polomer setrvacnosti podle osy x [mm]",
        Iy, # Iy - moment setrvacnosti podle osy y [mm^4]
        "mm^4",
        "moment setrvacnosti podle osy y [mm^4]",
        Ixy, # Ixy - kvadratický moment [mm^4]
        "mm^4",
        "kvadratický moment [mm^4]",
        haskey(row, "Imin") ? Float64(get(row, "Imin", 0.0)) : ((Ix!==nothing && Iy!==nothing && Ixy!==nothing) ? profilyIminmax(Ix, Iy, Ixy)[1] : nothing), # Imin - minimální moment setrvačnosti [mm^4] - zatím není v tabulce, bude doplněno později
        "mm^4",
        "minimální moment setrvačnosti [mm^4]",
        haskey(row, "Imax") ? Float64(get(row, "Imax", 0.0)) : ((Ix!==nothing && Iy!==nothing && Ixy!==nothing) ? profilyIminmax(Ix, Iy, Ixy)[2] : nothing), # Imax - maximální moment setrvačnosti [mm^4] - zatím není v tabulce, bude doplněno později
        "mm^4",
        "maximální moment setrvačnosti [mm^4]",
        haskey(row, "Wy") ? Float64(get(row, "Wy", 0.0)) : nothing, # Wy - prurezovy modul podle osy y [mm^3]
        "mm^3",
        "prurezovy modul podle osy y [mm^3]",
        haskey(row, "Jp") ? Float64(get(row, "Jp", 0.0)) : nothing, # Jp - polární moment setrvačnosti [mm^4] - zatím není v tabulce, bude doplněno později
        "mm^4",
        "polární moment setrvačnosti [mm^4]",
        haskey(row, "Jt") ? Float64(get(row, "Jt", 0.0)) : nothing, # Jt - Torsní moment setrvačnosti [mm^4] - zatím není v tabulce, bude doplněno později
        "mm^4",
        "Torsní moment setrvačnosti [mm^4]",
        haskey(row, "J") ? Float64(get(row, "J", 0.0)) : nothing, # J - Torsní moment setrvačnosti [mm^4] - zatím není v tabulce, bude doplněno později
        "mm^4",
        "Torsní moment setrvačnosti [mm^4]",
        haskey(row, "Wk") ? Float64(get(row, "Wk", 0.0)) : nothing, # Wk - Kroutící průřezový modul [mm^3] - zatím není v tabulce, bude doplněno později
        "mm^3",
        "Kroutící průřezový modul [mm^3]",
        haskey(row, "iy") ? Float64(get(row, "iy", 0.0)) : nothing, # iy - polomer setrvacnosti podle osy y [mm]
        "mm",
        "polomer setrvacnosti podle osy y [mm]",
        Sx, # Sx - staticky moment podle osy x [mm^3]
        "mm^3",
        "staticky moment prurezu podle osy x [mm^3]",
        sx, # sx - staticka hodnota sx [mm]
        "mm",
        "staticka hodnota sx [mm]",
        T,
        "mm",
        "souřadnice těžiště (x, y) [mm]"
    )
end
