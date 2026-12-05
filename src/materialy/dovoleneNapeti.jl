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
# StrojniSoucasti.bezpecnostgammaMgammaM(), StrojniSoucasti.vyhodnot_vyraz()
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
gammaM = StrojniSoucasti.bezpecnostgammaM(Z, N)
# Načtení vzorců z dovoleneNapeti.toml
dovnap_vzorce = TOML.parsefile(joinpath(
    StrojniSoucasti.cesta_materialy,
    "dovoleneNapeti.toml",
)) # načtení obsahu souboru dovoleneNapeti.toml do proměnné dovnap_vzorce
# Výpočet dovoleného napětí
if tabulka === nothing
    error("Chybí druh materiálu nebo platný objekt `mat`; nelze zvolit tabulku vzorců.")
end

tabulka_vzorec = replace(tabulka, " " => "_") # nahrazení mezer podtržítkem pro názvy sekcí v dovoleneNapeti.toml
sekce_nazev = "vzorec_" * tabulka_vzorec # název sekce v dovoleneNapeti.toml, např. "vzorec_ocel", "vzorec_litina", "vzorec_nezelezne_kovy", "vzorec_pryz", "vzorec_plast", "vzorec_drevo"
vzorec_tabulky = get(dovnap_vzorce, sekce_nazev, nothing) # získání vzorců pro danou tabulku z dovoleneNapeti.toml
if !(vzorec_tabulky isa AbstractDict) # kontrola, zda je vzorec_tabulky platný slovník
    error("V dovoleneNapeti.toml chybí sekce [$sekce_nazev] pro materiál '$tabulka'.")
end

vzorec_hodnota = get(vzorec_tabulky, N, nothing) # získání vzorce pro dané namáhání N z tabulky vzorců
if vzorec_hodnota === nothing # kontrola, zda je vzorec_hodnota platný
    error("V dovoleneNapeti.toml chybí vzorec pro N='$N' v sekci [$sekce_nazev].")
end

formula_candidates = if vzorec_hodnota isa AbstractString # kontrola, zda je vzorec_hodnota řetězec
    [String(vzorec_hodnota)] # vytvoření vektoru řetězců s jedním prvkem vzorec_hodnota
elseif vzorec_hodnota isa AbstractVector # kontrola, zda je vzorec_hodnota vektor
    String[String(v) for v in vzorec_hodnota if v isa AbstractString] # vytvoření vektoru řetězců z hodnot vzorec_hodnota, pokud jsou řetězce
else
    String[] # prázdný vektor, pokud vzorec_hodnota není řetězec ani vektor
end
if isempty(formula_candidates) # kontrola, zda je formula_candidates prázdný
    error("Neplatný vzorec pro N='$N' v sekci [$sekce_nazev].")
end

vstupni_hodnoty = Dict{Symbol,Any}(:gammaM => gammaM) # vytvoření slovníku vstupních hodnot s klíčem :gammaM a hodnotou gammaM
for (nazev, hodnota) in ( # přiřazení hodnot proměnných do slovníku vstupni_hodnoty
    (:Re, Re),
    (:Rm, Rm),
    (:Re_min, Re_min),
    (:Rm_min, Rm_min),
    (:Rm_tah, Rm_tah),
    (:Rm_tlak, Rm_tlak),
    (:tau_lim, tau_lim),
    (:Re0_1, Re0_1),
    (:Re0_2, Re0_2),
)
    if hodnota !== nothing # kontrola, zda je hodnota proměnné nenulová
        vstupni_hodnoty[nazev] = hodnota # přiřazení hodnoty do slovníku vstupni_hodnoty
    end
end

required_symbols = function (vyraz::String) # funkce pro získání seznamu symbolů (proměnných) použitých ve výrazu
    expr = Meta.parse(vyraz) # převede řetězec vyraz na výraz (Expr) v Julia
    symbols = Symbol[] # vytvoření prázdného vektoru symbolů

    collect_symbols = function (node) # rekurzivní funkce pro procházení uzlů výrazu a sběr symbolů
        if node isa Symbol # kontrola, zda je uzel symbol (proměnná)
            push!(symbols, node)
        elseif node isa Expr # kontrola, zda je uzel výraz (Expr)
            if node.head == :call # kontrola, zda je uzel volání funkce
                for argument in node.args[2:end] # procházení argumentů volání funkce (vyjma prvního, který je název funkce)
                    collect_symbols(argument) # rekurzivní volání funkce collect_symbols pro každý argument
                end
            else
                for argument in node.args  # procházení argumentů výrazu (např. binární operace)
                    collect_symbols(argument) # rekurzivní volání funkce collect_symbols pro každý argument
                end
            end
        end
    end

    collect_symbols(expr) # rekurzivní volání funkce collect_symbols pro kořenový uzel výrazu
    unique(symbols) # vrácení unikátních symbolů (proměnných) použitých ve výrazu
end

formula = nothing # inicializace proměnné formula na nothing (žádný vzorec zatím nebyl nalezen)
all_missing = Symbol[] # inicializace prázdného vektoru all_missing pro uchování chybějících proměnných
for candidate in formula_candidates # iterace přes kandidátní vzorce
    missing = filter(
        nazev -> !haskey(vstupni_hodnoty, nazev), # filtruje proměnné, které nejsou klíči ve slovníku vstupni_hodnoty
        required_symbols(candidate),
    )
    if isempty(missing) # kontrola, zda nejsou žádné chybějící proměnné
        formula = candidate # přiřazení vzorce, pokud nejsou žádné chybějící proměnné
        break
    end
    append!(all_missing, missing) # přidání chybějících proměnných do seznamu all_missing
end

if formula === nothing # kontrola, zda byl nalezen platný vzorec
    missing_names = unique(all_missing) # získání unikátních chybějících proměnných
    if !isempty(missing_names) # kontrola, zda existují chybějící proměnné
        error("Chybí vstupní hodnota pro vzorec: " *
            join(string.(missing_names), ", "))
    end
    error("Pro N='$N' nelze zvolit platný vzorec v sekci [$sekce_nazev].")
end

sigma = StrojniSoucasti.vyhodnot_vyraz(formula, vstupni_hodnoty) # vyhodnocení vzorce pomocí funkce vyhodnot_vyraz() s předaným vzorcem a slovníkem vstupních hodnot

sigma!==nothing ? sigma=sigma*u"MPa" : nothing # Vrácení výsledku

return sigma

end # konec funkce dovoleneNapeti
