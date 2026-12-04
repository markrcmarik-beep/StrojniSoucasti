# ver: 2026-12-02
## Funkce bezpecnostgammaM()
## Autor: Martin
## Funkce Julia v1.13
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/materialy/bezpecnostgammaM.jl
## Použité balíčky:
# TOML
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
using TOML

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "materialy", "bezpecnostgammaM.md"), String))
"""
function bezpecnostgammaM(Z::AbstractString, N::AbstractString)
gamma_m_base = begin
    raw = TOML.parsefile(joinpath(@__DIR__, "bezpecnostgammaM.toml"))
    base = Dict{Tuple{String,String},Float64}()
    z_values = String[]
    n_values = String[]

    for (Z, row_any) in raw
        row_any isa AbstractDict ||
            error("Neplatná sekce '$Z' v bezpecnostgammaM.toml.")
        push!(z_values, String(Z))
        for (N, v_any) in row_any
            push!(n_values, String(N))
            base[(String(Z), String(N))] = Float64(v_any)
        end
    end

    unique_n = unique(n_values)
    for Z in unique(z_values), N in unique_n
        haskey(base, (Z, N)) ||
            error("V bezpecnostgammaM.toml chybí hodnota pro Z='$Z', N='$N'.")
    end
    base
end

zs = sort!(unique([z for (z, _) in keys(gamma_m_base)]))
ns_simple =
    sort!(unique([n for (_, n) in keys(gamma_m_base)]))

gamma_m_table = begin
    table = Dict{Tuple{String,String},Float64}()
    for ((z, n), value) in gamma_m_base
        table[(z, n)] = value
    end

    combo_factor = 1.15
    for Z1 in zs, Z2 in zs
        z_key = string(Z1, "-", Z2)
        for n in ns_simple
            table[(z_key, n)] =
                max(gamma_m_base[(Z1, n)], gamma_m_base[(Z2, n)])
        end
        for i in eachindex(ns_simple)
            for j in (i + 1):lastindex(ns_simple)
                a = ns_simple[i]
                b = ns_simple[j]
                n_key = string(a, "-", b)
                candidates = (
                    gamma_m_base[(Z1, a)],
                    gamma_m_base[(Z2, b)],
                    gamma_m_base[(Z1, b)],
                    gamma_m_base[(Z2, a)],
                )
                value = round(maximum(candidates) * combo_factor; digits=2)
                table[(z_key, n_key)] = value
                table[(z_key, string(b, "-", a))] = value
            end
        end
    end
    table
end

povolene_n =
    sort!(unique([n for (_, n) in keys(gamma_m_table)]))
povolene_z =
    sort!(unique([z for (z, _) in keys(gamma_m_table)]))

    if !(Z in povolene_z) && N in povolene_z && Z in povolene_n
        Z, N = N, Z
    end

    key = (Z, N)
    if haskey(gamma_m_table, key)
        return gamma_m_table[key]
    end
    if !occursin("-", Z) && occursin("-", N)
        combined_key = (string(Z, "-", Z), N)
        if haskey(gamma_m_table, combined_key)
            return gamma_m_table[combined_key]
        end
    end

    error("Neznámá kombinace zatížení: Z=$Z, N=$N")
end
