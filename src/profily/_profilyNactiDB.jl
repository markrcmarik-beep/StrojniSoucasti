## ver: 2026-12-23
## Funkce: _profilyNactiDB()
## Načtení profilu a jeho veličin z profily.db.

using DBInterface
using SQLite

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "_profilyNactiDB.md"), String))
"""
function _profilyNactiDB(
    db::SQLite.DB,
    serie::AbstractString,
    kod::AbstractString;
    tloustka::Union{Nothing,Real}=nothing
)
    query = "SELECT id, serie, norma, kod, nazev, material " *
        "FROM profil WHERE serie = ? AND kod = ?"
    params = Any[String(serie), String(kod)]
    if tloustka === nothing
        query *= " AND tloustka = 0"
    else
        query *= " AND tloustka = ?"
        push!(params, Float64(tloustka))
    end
    query *= " LIMIT 1"

    profil_rows = [NamedTuple(row) for row in DBInterface.execute(db, query, Tuple(params))]
    isempty(profil_rows) && return nothing
    profil = first(profil_rows)

    values = Dict{String,Any}(
        "serie" => String(profil.serie),
        "standard" => String(profil.norma),
        "kod" => String(profil.kod),
        "name" => String(profil.nazev),
        "material" => isempty(String(profil.material)) ? String[] : String.(split(String(profil.material), "|")),
    )

    for row in DBInterface.execute(db, "SELECT kod, jednotka, popis FROM velicina")
        kod_veliciny = String(row.kod)
        values[string(kod_veliciny, "_unit")] = ismissing(row.jednotka) ? "" : String(row.jednotka)
        values[string(kod_veliciny, "_info")] = ismissing(row.popis) ? "" : String(row.popis)
    end

    for row in DBInterface.execute(
        db,
        "SELECT v.kod, v.jednotka, v.popis, pv.hodnota " *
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
        values["T_info"] = "souřadnice těžiště (x, y) [mm]"
    end

    return values
end

function _profilyNactiDB(
    serie::AbstractString,
    kod::AbstractString;
    tloustka::Union{Nothing,Real}=nothing
)
    db = SQLite.DB(joinpath(cesta_profily, "profily.db"))
    try
        return _profilyNactiDB(db, serie, kod; tloustka=tloustka)
    finally
        SQLite.close(db)
    end
end
