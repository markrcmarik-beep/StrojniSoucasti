# ver: 2026-12-04
## Funkce: materialy()
## Autor: Martin
## Funkce Julia v1.13
#
## Cesta uvnitř balíčku:
# balicek/src/materialy/materialy.jl
## Použité balíčky:
# SQLite
## Použité uživatelské funkce:
# materialytypes.jl, materialy.db
###############################################################
## Použité proměnné vnitřní:
#
using SQLite

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "materialy", "materialy.md"), String))
"""
function materialy(name::AbstractString)

    include(joinpath(@__DIR__, "materialytypes.jl"))
    construct = (type, args...) -> Base.invokelatest(
        Base.invokelatest(getfield, @__MODULE__, type), args...)
    tofloat = value -> ismissing(value) ? missing : Float64(value)

    db_path = joinpath(StrojniSoucasti.cesta_materialy, "materialy.db")
    DB = SQLite.DB(db_path) # Načte databázi
    # ------------------------------------------------------------
    nalez = false
    VVnormy = "-"
    if nalez == false
        VV = StrojniSoucasti.materialyCSN(DB, name)
        if VV !== nothing
            nalez = true
            VVnormy = "ČSN"
        end
    end

    if nalez == false
        VV = StrojniSoucasti.materialyEN(DB, name)
        if VV !== nothing
            nalez = true
            VVnormy = "EN"
        end
    end

    if nalez == false
        VV = StrojniSoucasti.materialyDIN(DB, name)
        if VV !== nothing
            nalez = true
            VVnormy = "DIN"
        end
    end

    if nalez == false
        VV = StrojniSoucasti.materialyISO(DB, name)
        if VV !== nothing
            nalez = true
            VVnormy = "ISO"
        end
    end

    if nalez == false
        VV = StrojniSoucasti.materialyObecne(DB, name)
        if VV !== nothing
            nalez = true
            VVnormy = "obecne"
        end
    end
    SQLite.close(DB)

    if VV !== nothing
        VVdruh = VV["VVdruh"]
        # --- OCEL ---
        if VVdruh == "ocel"
            return construct(:MaterialOcel,
                VVdruh, # název tabulky (ocel)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "obecne" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", "")::String, # název materiálu
                get(VV, "name_ISO", "")::String, # název materiálu
                get(VV, "name_CSN", "")::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "norma_CSN", "")::String, # norma (nepovinné)
                get(VV, "druh", "")::String, # norma (nepovinné)
                tofloat(get(VV, "Re", missing)), # meze kluzu
                "MPa", # jednotka meze kluzu
                tofloat(get(VV, "Rm_min", missing)), # meze pevnosti
                "MPa", # jednotka meze pevnosti
                tofloat(get(VV, "Rm_max", missing)), # meze pevnosti max
                "MPa", # jednotka meze pevnosti max
                tofloat(get(VV, "A", missing)), # prodloužení
                "%", # jednotka prodloužení
                tofloat(get(VV, "KV", missing)), # houževnatost KV
                "J", # jednotka houževnatosti KV
                tofloat(get(VV, "T_KV", missing)), # teplota KV
                "°C", # jednotka teploty KV
                get(VV, "svaritelnost", "")::String, # popis svařitelnosti
                Bool(get(VV, "weldable", false)), # svařitelnost
                tofloat(get(VV, "thickness_max", missing)), # max tloušťka
                "mm", # jednotka max tloušťky
                tofloat(get(VV, "E", missing)), # modul pružnosti
                "GPa", # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                "GPa", # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                "-", # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                "kg/m^3" # jednotka hustoty
            )
        # --- LITINA ---
        elseif VVdruh == "litina"
            return construct(:MaterialLitina,
                VVdruh, # název tabulky (litina)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "Obecné" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", name)::String, # název materiálu
                get(VV, "name_ISO", name)::String, # název materiálu
                get(VV, "name_CSN", name)::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "norma_CSN", "")::String, # norma (nepovinné)
                get(VV, "druh", "")::String, # typ litiny
                tofloat(get(VV, "Rm", missing)), # mez pevnosti v tahu
                "MPa", # jednotka meze pevnosti v tahu
                tofloat(get(VV, "Rm_tlak", missing)), # mez pevnosti v tlaku
                "MPa", # jednotka meze pevnosti v tlaku
                tofloat(get(VV, "tau_lim", missing)), # mez smykové pevnosti
                "MPa", # jednotka meze smykové pevnosti
                tofloat(get(VV, "A", missing)), # prodloužení
                "%", # jednotka prodloužení
                tofloat(get(VV, "tvrdost_HB_min", missing)), # tvrdost Brinell min
                "HB", # jednotka tvrdosti Brinell min
                tofloat(get(VV, "tvrdost_HB_max", missing)), # tvrdost Brinell max
                "HB", # jednotka tvrdosti Brinell max
                tofloat(get(VV, "E", missing)), # modul pružnosti
                "GPa", # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                "GPa", # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                "-", # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                "kg/m^3" # jednotka hustoty
            )
        # --- NEŽELEZNÉ KOVY ---
        elseif VVdruh == "nezelezne kovy"
            return construct(:MaterialNezelezneKovy,
                VVdruh, # název tabulky (neželezné kovy)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "Obecné" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", name)::String, # název materiálu
                get(VV, "name_ISO", name)::String, # název materiálu
                get(VV, "name_CSN", name)::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "normy", "")::String, # hledaný sloupec v databázi (např. ČSN, EN, DIN, ISO, -)
                get(VV, "druh", "")::String, # druh kovu
                tofloat(get(VV, "Rp0_2", missing)), # mez kluzu
                "MPa", # jednotka meze kluzu
                tofloat(get(VV, "Rm_min", missing)), # minimální mez pevnosti
                "MPa", # jednotka minimální meze pevnosti
                tofloat(get(VV, "Rm_max", missing)), # maximální mez pevnosti
                "MPa", # jednotka maximální meze pevnosti
                tofloat(get(VV, "A", missing)), # prodloužení
                "%", # jednotka prodloužení
                tofloat(get(VV, "E", missing)), # modul pružnosti
                "GPa", # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                "GPa", # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                "-", # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                "kg/m^3" # jednotka hustoty
            )
        # --- Pryž ---
        elseif VVdruh == "pryz"
            return construct(:MaterialPryz,
                VVdruh, # název tabulky (pryž)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "Obecné" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", name)::String, # název materiálu
                get(VV, "name_ISO", name)::String, # název materiálu
                get(VV, "name_CSN", name)::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "norma_CSN", "")::String, # norma (nepovinné)
                get(VV, "druh", "")::String, # typ pryžového materiálu
                tofloat(get(VV, "tvrdost_ShA", missing)), # tvrdost Shore A
                get(VV, "tvrdost_ShA_unit", "ShA")::String, # jednotka tvrdosti
                tofloat(get(VV, "E", missing)), # modul pružnosti
                get(VV, "E_unit", "GPa")::String, # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                get(VV, "G_unit", "GPa")::String, # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                get(VV, "ny_unit", "-")::String, # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                get(VV, "rho_unit", "kg/m^3")::String # jednotka hustoty
            )
        # --- Plast ---
        elseif VVdruh == "plast"
            return construct(:MaterialPlast,
                VVdruh, # název tabulky (plast)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "Obecné" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", name)::String, # název materiálu
                get(VV, "name_ISO", name)::String, # název materiálu
                get(VV, "name_CSN", name)::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "norma_CSN", "")::String, # norma (nepovinné)
                get(VV, "druh", "")::String, # typ plastového materiálu
                tofloat(get(VV, "E", missing)), # modul pružnosti
                "GPa", # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                "GPa", # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                "-", # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                "kg/m^3" # jednotka hustoty
            )
        # --- Dřevo ---
        elseif VVdruh == "dřevo"
            return construct(:MaterialDrevo,
                VVdruh, # název tabulky (dřevo)
                VVnormy == "ČSN" ? get(VV, "name_CSN", name)::String : 
                VVnormy == "EN" ? get(VV, "name_EN", name)::String : 
                VVnormy == "DIN" ? get(VV, "name_DIN", name)::String : 
                VVnormy == "ISO" ? get(VV, "name_ISO", name)::String : 
                VVnormy == "Obecné" ? get(VV, "name", name)::String : name::String, # název materiálu
                get(VV, "name", name)::String, # název materiálu
                get(VV, "name_ISO", name)::String, # název materiálu
                get(VV, "name_CSN", name)::String, # název materiálu
                get(VV, "name_DIN", "")::String, # název materiálu DIN
                get(VV, "cislo_EN", "")::String, # název materiálu EN
                get(VV, "znacka_EN", "")::String, # název materiálu DIN
                get(VV, "norma_CSN", "")::String, # norma (nepovinné)
                get(VV, "druh", "")::String, # typ dřevěného materiálu
                tofloat(get(VV, "E", missing)), # modul pružnosti
                "GPa", # jednotka modulu pružnosti
                tofloat(get(VV, "G", missing)), # modul smyku
                "GPa", # jednotka modulu smyku
                tofloat(get(VV, "ny", missing)), # Poissonovo číslo
                "-", # jednotka Poissonova čísla
                tofloat(get(VV, "rho", missing)), # hustota
                "kg/m^3" # jednotka hustoty
            )
        else
            return nothing
        end
    end
    
    # ------------------------------------------------------------
    return nothing
end
