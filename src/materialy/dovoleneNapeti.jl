# ver: 2026-12-04
## Funkce dovoleneNapeti()
## Autor: Martin
## Funkce Julia v1.13
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/materialy/dovoleneNapeti.jl
## Použité balíčky:
# Unitful
## Použité uživatelské funkce:
# bezpecnostgammaMgammaM
###############################################################
## Použité proměnné vnitřní:
#
using Unitful
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "materialy", "dovoleneNapeti.md"), String))
"""
function dovoleneNapeti(N::AbstractString="tah", Z::AbstractString="statický"; 
    druh=nothing, Re=nothing, Rm=nothing, Re0_1=nothing, Re0_2=nothing, 
    Re_min=nothing, Rm_min=nothing, Rm_tah=nothing, Rm_tlak=nothing, tau_lim=nothing, 
    mat=nothing)
tabulka = nothing
###############################################################
# získat proměnné z mat, pokud je zadáno
if mat !== nothing
    if hasproperty(mat, :tabulka)
        zamena_dovnap = TOML.parsefile(joinpath(StrojniSoucasti.cesta_materialy, 
            "dovoleneNapeti.toml"))["zamena_dovnap"]
        povolene_tabulka = collect(keys(zamena_dovnap))
        tabulka = getproperty(mat, :tabulka) # určije druh tabulky ["ocel", "pryz", "litina", "nezelezne kovy", "plasty", "drevo"]
        if !(tabulka in povolene_tabulka)
            error("Nepodporovaný druh materiálu: $tabulka. Proměnná :tabulka. 
                Povolené druhy: $(join(povolene_tabulka, ", "))")
        end
(Re, Re_min, Rm, Rm_min, Rm_tah, Rm_tlak, tau_lim, Re0_1, Re0_2) =
    map((nazev, aktualni) -> begin
            if aktualni === nothing && hasproperty(mat, nazev)
                hodnota = getproperty(mat, nazev)

                if hodnota !== nothing && hodnota isa Number
                    return hodnota
                end
            end

            aktualni
        end,
        (:Re, :Re_min, :Rm, :Rm_min, :Rm_tah, :Rm_tlak, :tau_lim, :Re0_1, :Re0_2),
        (Re, Re_min, Rm, Rm_min, Rm_tah, Rm_tlak, tau_lim, Re0_1, Re0_2))
    else
        error("Nerozpoznán druh materiálu neobsahuje proměnnou :tabulka. Výpis: \n$mat")
    end
else # pokud není zadán `mat`
    # pokud není zadán `druh` ani `tabulka`, nastavíme výchozí hodnotu na "ocel"
    if druh === nothing && tabulka === nothing
        if Re !== nothing
            tabulka = "ocel"
        elseif Re_min !== nothing
            tabulka = "ocel"
        end
    elseif druh !== nothing  && druh isa AbstractString
        zamena_dovnap = TOML.parsefile(joinpath(StrojniSoucasti.cesta_materialy, 
            "dovoleneNapeti.toml"))["zamena_dovnap"]
        povolene_tabulka = collect(keys(zamena_dovnap))
        if druh in povolene_tabulka
            tabulka = druh
        else
            for p1 in druh
                for (cil, varianty) in zamena_dovnap
                    if p1 in varianty
                        p1 = cil
                        break # nalezeno, ukončíme cyklus
                    end
                end
                if p1 in povolene_tabulka
                    druh = p1
                    tabulka = druh
                    break # nalezeno, ukončíme cyklus
                end
            end
            if !(tabulka in povolene_tabulka)
                error("Nepodporovaný druh materiálu: $druh. Povolené druhy: $(join(povolene_tabulka, ", "))")
            end
        end
    elseif tabulka !== nothing && tabulka isa AbstractString
        if tabulka in povolene_tabulka
            druh = tabulka
            tabulka = tabulka
        else
            for p1 in tabulka
                for (cil, varianty) in zamena_dovnap
                    if p1 in varianty
                        p1 = cil
                        break # nalezeno, ukončíme cyklus
                    end
                end
                if p1 in povolene_tabulka
                    tabulka = tabulka
                    break # nalezeno, ukončíme cyklus
                end
            end
            if !(tabulka in povolene_tabulka)
                error("Nepodporovaný druh materiálu: $tabulka. Povolené druhy: $(join(povolene_tabulka, ", "))")
            end
        end
    else
        error("Nepodporovaný druh materiálu: $druh. Povolené druhy: $(join(povolene_tabulka, ", "))")
    end
end
#################################################################
# normalizace hodnot
normalizujNapeti = function (hodnota, nazev)
    if hodnota === nothing || hodnota === missing
        return nothing
    elseif hodnota isa Unitful.AbstractQuantity
        try
            return ustrip(u"MPa", hodnota) # převede na číslo bez jednotek (hodnota dle jednotky)
        catch
            error("$nazev musí být napětí (např. 250u\"MPa\").")
        end
    elseif hodnota isa Number
        return hodnota
    else
        error("$nazev musí být číslo nebo jednotková veličina.")
    end
end
Re, Re_min, Rm, Rm_min, Rm_tah, Rm_tlak, tau_lim, Re0_1, Re0_2 =
    map(normalizujNapeti, (Re, Re_min, Rm, Rm_min, Rm_tah, Rm_tlak, tau_lim, Re0_1, Re0_2),
        ("Re", "Re_min", "Rm", "Rm_min", "Rm_tah", "Rm_tlak", "tau_lim", "Re0_1", "Re0_2"))
if Re === nothing && Re_min !== nothing
    Re = Re_min
end
if Rm === nothing && Rm_min !== nothing
    Rm = Rm_min
end
####################################################################
# výpočet
gammaM_value = StrojniSoucasti.bezpecnostgammaM(Z, N)
# Výpočet dovoleného napětí
# --- OCEL ---
if tabulka in ["ocel"]
sigma = if N in ["tah", "tlak", "ohyb"]
    if Re !== nothing
        Re / gammaM_value # Prostý dělič
    else
        error("Chybí hodnota `Re`. Pro ocel nutné zadat.")
    end
elseif N in ["střih", "krut"]
    if tau_lim !== nothing
        tau_lim / gammaM_value # Střih/krut: přednostně tau_lim
    elseif Re !== nothing
        (Re / sqrt(3)) / gammaM_value
    else
        error("Chybí hodnota `tau_lim` nebo `Re`. Pro ocel nutné zadat.")
    end
elseif N in ["tah-střih", "tlak-střih", "tah-krut", "tlak-krut", 
        "tah-ohyb", "tlak-ohyb", "krut-ohyb"]
    if Re !== nothing
        Re / gammaM_value # Prostý dělič
    else
        error("Chybí hodnota `Re`. Pro ocel nutné zadat.")
    end
elseif N in ["střih-krut", "střih-ohyb"]
    if tau_lim !== nothing
        tau_lim / gammaM_value # Střih/krut: přednostně tau_lim
    elseif Re !== nothing
        (Re / sqrt(3)) / gammaM_value
    else
        error("Chybí hodnota `tau_lim` nebo `Re`. Pro ocel nutné zadat.")
    end
elseif N == "krut-ohyb"
    if tau_lim !== nothing
        tau_lim / gammaM_value # Střih/krut: přednostně tau_lim
    elseif Re !== nothing
        (Re / sqrt(3)) / gammaM_value
    else
        error("Chybí hodnota `tau_lim` nebo `Re`. Pro ocel nutné zadat.")
    end
elseif N == "otlačení"
    if Re !== nothing
        Re / gammaM_value # Speciální případ pro otlačení (rozdělení bezpečnostního faktoru)
    else
        error("Chybí hodnota `Re`. Pro ocel nutné zadat.")
    end
else # Pokud by se sem dostal, znamená to, že N není v povolených hodnotách, což by mělo být zachyceno dříve.
    error("Neznámé: $N pro $tabulka")
end # konec if
# --- LITINA ---
elseif tabulka in ["litina"]
sigma = if N === "tah"
    if Rm_tah !== nothing
        Rm_tah / gammaM_value
    else
        error("Chybí hodnota `Rm_tah`. Pro litinu nutné zadat.")
    end
elseif N === "tlak"
    if Rm_tlak !== nothing
        Rm_tlak / gammaM_value
    else
        error("Chybí hodnota `Rm_tlak`. Pro litinu nutné zadat.")
    end
elseif N in ["střih", "krut"]
    if tau_lim !== nothing
        tau_lim / gammaM_value
    elseif Rm_tah !== nothing
        (Rm_tah / sqrt(3)) / gammaM_value
    else
        error("Chybí hodnota `tau_lim` nebo `Rm_tah`. Pro litinu nutné zadat.")
    end
elseif N in ["ohyb", "otlačení"]
    if Rm_tah !== nothing
        Rm_tah / gammaM_value
    else
        error("Chybí hodnota `Rm_tah`. Pro litinu nutné zadat.")
    end
# --- PRYŽ ---
elseif tabulka in ["pryz"]
singma = if N === "tah"
end
else # Pokud by se sem dostal, znamená to, že N není v povolených hodnotách, což by mělo být zachyceno dříve.
    error("Neznámé: $N pro $tabulka")
end # konec if
# --- OSTATNÍ ---
else
    error("Neznámý druh materiálu dle tabulky materiálu: $tabulka")
end

sigma!==nothing ? sigma=sigma*u"MPa" : nothing # Vrácení výsledku

return sigma

end # konec funkce dovoleneNapeti
