# ver: 2026-11-17

struct MaterialOcel
    tabulka::String             # název tabulky ["ocel", "pryz", "litina", "nezelezne kovy", "plasty", "drevo"]
    name::String                # název
    nameObecne::String          # název obecný
    nameISO::String             # název ISO (nepovinné)
    nameCSN::String             # název ČSN (nepovinné)
    nameDIN::String             # název DIN (nepovinné)
    nameENcislo::String         # název EN číslo (nepovinné)
    nameENznacka::String        # název EN značka (nepovinné)
    standard::String            # norma (nepovinné)
    druh::String                # druh oceli (např. "konstrukční", "nástrojová", "nerezová")
    Re::Union{Missing, Float64} # nominální mez kluzu [MPa]
    Re_unit::String             # jednotka meze kluzu
    Rm_min::Union{Missing, Float64} # mez pevnosti [MPa]
    Rm_min_unit::String         # jednotka meze pevnosti
    Rm_max::Union{Missing, Float64} # mez pevnosti max. [MPa]
    Rm_max_unit::String         # jednotka meze pevnosti max
    A::Union{Missing, Float64}  # tažnost [%]
    A_unit::String              # jednotka tažnosti
    KV::Union{Missing, Float64} # rázová práce [J]
    KV_unit::String             # jednotka rázové práce
    T_KV::Union{Missing, Float64} # teplota zkoušky [°C]
    T_KV_unit::String           # jednotka teploty zkoušky
    svaritelnost::String        # svařitelnost ("výpborná", "omezená", "špatná")
    weldable::Bool              # svařitelnost
    thickness_max::Union{Missing, Float64} # maximální tloušťka [mm]
    thickness_max_unit::String  # jednotka maximální tloušťky
    E::Union{Missing, Float64}  # Modul pružnosti (Youngův modul) [GPa]
    E_unit::String              # jednotka modulu pružnosti
    G::Union{Missing, Float64}  # Modul smyku [GPa]
    G_unit::String              # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String             # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String            # jednotka hustoty
    #extra::Dict{Symbol, Any}
end

struct MaterialNezelezneKovy
    tabulka::String             # název tabulky
    name::String                # název
    nameObecne::String          # název obecný
    nameISO::String             # název ISO (nepovinné)
    nameCSN::String             # název ČSN (nepovinné)
    nameDIN::String             # název DIN (nepovinné)
    nameENcislo::String         # název EN číslo (nepovinné)
    nameENznacka::String    # název EN značka (nepovinné)
    standard::String        # norma (nepovinné)
    druh::String            # druh kovu (např. "hliník", "měď", "titan")
    Rp0_2::Union{Missing, Float64} # nominální mez kluzu [MPa]
    Rp0_2_unit::String      # jednotka meze kluzu
    Rm_min::Union{Missing, Float64} # mez pevnosti [MPa]
    Rm_min_unit::String     # jednotka meze pevnosti
    Rm_max::Union{Missing, Float64} # mez pevnosti max. [MPa]
    Rm_max_unit::String     # jednotka meze pevnosti max
    A::Union{Missing, Float64} # tažnost [%]
    A_unit::String          # jednotka tažnosti
    E::Union{Missing, Float64} # Modul pružnosti (Youngův modul) [GPa]
    E_unit::String          # jednotka modulu pružnosti
    G::Union{Missing, Float64} # Modul smyku [GPa]
    G_unit::String          # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String         # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String        # jednotka hustoty
    #extra::Dict{Symbol, Any}
end

struct MaterialLitina
    tabulka::String         # název tabulky
    name::String            # název
    nameObecne::String      # název obecný
    nameISO::String         # název ISO (nepovinné)
    nameCSN::String         # název ČSN (nepovinné)
    nameDIN::String         # název DIN (nepovinné)
    nameENcislo::String     # název EN číslo (nepovinné)
    nameENznacka::String    # název EN značka (nepovinné)
    standard::String        # norma (nepovinné)
    druh::String            # typ litiny (např. "šedá", "tvárná", "spheroidalní")
    Rm_tah::Union{Missing, Float64} # mez pevnosti v tahu [MPa]
    Rm_tah_unit::String     # jednotka meze pevnosti v tahu
    Rm_tlak::Union{Missing, Float64} # mez pevnosti v tlaku [MPa]
    Rm_tlak_unit::String    # jednotka meze pevnosti v tlaku
    tau_lim::Union{Missing, Float64} # mez smykové pevnosti [MPa]
    tau_lim_unit::String    # jednotka meze smykové pevnosti
    A::Union{Missing, Float64} # tažnost [%]
    A_unit::String          # jednotka tažnosti
    HB_min::Union{Missing, Float64} # minimální tvrdost Brinell [HB]
    HB_min_unit::String     # jednotka tvrdosti Brinell min
    HB_max::Union{Missing, Float64} # maximální tvrdost Brinell [HB]
    HB_max_unit::String     # jednotka tvrdosti Brinell max
    E::Union{Missing, Float64} # Modul pružnosti (Youngův modul) [GPa]
    E_unit::String          # jednotka modulu pružnosti
    G::Union{Missing, Float64} # Modul smyku [GPa]
    G_unit::String          # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String         # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String        # jednotka hustoty
end

struct MaterialPryz
    tabulka::String         # název tabulky
    name::String            # název
    nameObecne::String      # název obecný
    nameISO::String         # název ISO (nepovinné)
    nameCSN::String         # název ČSN (nepovinné)
    nameDIN::String         # název DIN (nepovinné)
    nameENcislo::String     # název EN číslo (nepovinné)
    nameENznacka::String    # název EN značka (nepovinné)
    standard::String        # norma (nepovinné)
    druh::String            # druh pryže (např. "NBR", "EPDM")
    hardness::Union{Missing, Float64} # tvrdost [ShA]
    hardness_unit::String   # jednotka tvrdosti
    E::Union{Missing, Float64} # Modul pružnosti (Youngův modul) [MPa]
    E_unit::String          # jednotka modulu pružnosti
    G::Union{Missing, Float64} # Modul smyku [MPa]
    G_unit::String          # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String         # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String        # jednotka hustoty
end

struct MaterialPlast
    tabulka::String         # název tabulky
    name::String            # název
    nameObecne::String      # název obecný
    nameISO::String         # název ISO (nepovinné)
    nameCSN::String         # název ČSN (nepovinné)
    nameDIN::String         # název DIN (nepovinné)
    nameENcislo::String     # název EN číslo (nepovinné)
    nameENznacka::String    # název EN značka (nepovinné)
    standard::String        # norma (nepovinné)
    druh::String            # druh plastu (např. "PE", "PP", "PVC")
    hardness::Union{Missing, Float64} # tvrdost [ShD]
    hardness_unit::String   # jednotka tvrdosti
    E::Union{Missing, Float64} # Modul pružnosti (Youngův modul) [MPa]
    E_unit::String          # jednotka modulu pružnosti
    G::Union{Missing, Float64} # Modul smyku [MPa]
    G_unit::String          # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String         # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String        # jednotka hustoty
end

struct MaterialDrevo
    tabulka::String         # název tabulky
    name::String            # název
    nameObecne::String      # název obecný
    nameISO::String         # název ISO (nepovinné)
    nameCSN::String         # název ČSN (nepovinné)
    nameDIN::String         # název DIN (nepovinné)
    nameENcislo::String     # název EN číslo (nepovinné)
    nameENznacka::String    # název EN značka (nepovinné)
    standard::String        # norma (nepovinné)
    druh::String            # druh dřeva (např. "buk", "dub", "javor")
    hardness::Union{Missing, Float64} # tvrdost [ShD]
    hardness_unit::String   # jednotka tvrdosti
    E::Union{Missing, Float64} # Modul pružnosti (Youngův modul) [MPa]
    E_unit::String          # jednotka modulu pružnosti
    G::Union{Missing, Float64} # Modul smyku [MPa]
    G_unit::String          # jednotka modulu smyku
    ny::Union{Missing, Float64} # Poissonovo číslo
    ny_unit::String         # jednotka Poissonova čísla
    rho::Union{Missing, Float64} # hustota [kg/m^3]
    rho_unit::String        # jednotka hustoty
end
