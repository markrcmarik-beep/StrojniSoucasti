# ver: 2026-12-24
## Funkce: _profilyNactiDB()
# Načtení profilu a jeho veličin z profily.db.
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/_profilyNactiDB.jl
#
## Použité balíčky
# DBInterface, SQLite
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
using DBInterface
using SQLite

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "_profilyNactiDB.md"), String))
"""
function _profilyNactiDB(
    db::SQLite.DB,
    serie::AbstractString,
    kod::AbstractString;
    norma::Union{Nothing,AbstractString}=nothing,
    varianta::Union{Nothing,AbstractString}=nothing,
    tloustka::Union{Nothing,Real}=nothing
)
###############################################################
# pomocné funkce [start]
###############################################################
    function _profil_varianta_tloustka(tloustka::Real)
    hodnota = Float64(tloustka)
    isfinite(hodnota) && hodnota >= 0 ||
        throw(ArgumentError("tloustka musí být konečné nezáporné číslo."))
    iszero(hodnota) && return ""

    klic = string(hodnota)
    endswith(klic, ".0") && (klic = klic[1:end-2])
    return string("t=", klic)
    end
# pomocné funkce [konec]
################################################################
    varianta !== nothing && tloustka !== nothing &&
        throw(ArgumentError("Zadej buď varianta, nebo tloustka, ne obojí."))

    varianta_klic = if varianta !== nothing
        String(varianta)
    elseif tloustka !== nothing
        _profil_varianta_tloustka(tloustka)
    else
        ""
    end

    query = "SELECT id, serie, norma, kod, varianta, tloustka, nazev, material " *
        "FROM profil WHERE serie = ? AND kod = ?"
    params = Any[String(serie), String(kod)]
    if norma !== nothing
        query *= " AND norma = ?"
        push!(params, String(norma))
    end
    query *= " AND varianta = ? LIMIT 2"
    push!(params, varianta_klic)

    profil_rows = [NamedTuple(row) for row in DBInterface.execute(db, query, Tuple(params))]
    isempty(profil_rows) && return nothing
    length(profil_rows) > 1 && throw(ArgumentError(
        "Profil $(serie) $(kod) odpovídá více normám; zadej parametr norma."
    ))
    profil = first(profil_rows)

    values = Dict{String,Any}(
        "serie" => String(profil.serie),
        "norma" => String(profil.norma),
        "standard" => String(profil.norma),
        "kod" => String(profil.kod),
        "varianta" => String(profil.varianta),
        "name" => String(profil.nazev),
        "material" => isempty(String(profil.material)) ? String[] : String.(split(String(profil.material), "|")),
    )

    for row in DBInterface.execute(
        db,
        "SELECT v.kod, COALESCE(tv.nazev, v.nazev) AS nazev, " *
        "COALESCE(tv.jednotka, v.jednotka) AS jednotka, " *
        "COALESCE(tv.popis, v.popis) AS popis " *
        "FROM velicina v " *
        "LEFT JOIN typ_velicina tv ON tv.velicina_id = v.id AND tv.serie = ?",
        (String(profil.serie),)
    )
        kod_veliciny = String(row.kod)
        values[string(kod_veliciny, "_name")] = String(row.nazev)
        values[string(kod_veliciny, "_unit")] = ismissing(row.jednotka) ? "" : String(row.jednotka)
        values[string(kod_veliciny, "_info")] = ismissing(row.popis) ? "" : String(row.popis)
    end

    for row in DBInterface.execute(
        db,
        "SELECT v.kod, pv.hodnota " *
        "FROM profil_velicina pv " *
        "JOIN velicina v ON v.id = pv.velicina_id " *
        "WHERE pv.profil_id = ?",
        (profil.id,)
    )
        kod_veliciny = String(row.kod)
        values[kod_veliciny] = Float64(row.hodnota)
    end

    if haskey(values, "T_x") && haskey(values, "T_y")
        values["T"] = Float64[values["T_x"], values["T_y"]]
        values["T_unit"] = get(values, "T_x_unit", "mm")
        jednotka = values["T_unit"]
        values["T_info"] = if isempty(jednotka)
            "souřadnice těžiště (x, y)"
        else
            "souřadnice těžiště (x, y) [$jednotka]"
        end
    end

    return values
end

function _profilyNactiDB(
    serie::AbstractString,
    kod::AbstractString;
    norma::Union{Nothing,AbstractString}=nothing,
    varianta::Union{Nothing,AbstractString}=nothing,
    tloustka::Union{Nothing,Real}=nothing
)
    db = SQLite.DB(joinpath(cesta_profily, "profily.db"))
    try
        return _profilyNactiDB(
            db, serie, kod;
            norma=norma,
            varianta=varianta,
            tloustka=tloustka
        )
    finally
        SQLite.close(db)
    end
end
