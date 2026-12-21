## Funkce Julia v1.12
###############################################################
## Popis funkce:
# Posune body o zadanou vzdálenost zadaným směrovým vektorem.
# ver: 2026-12-20
## Funkce: bdv2b()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# balicek/src/body/bdv2b.jl
#
## Vzor:
## posunute_body = bdv2b(body, smer)
## posunute_body = bdv2b(body, smer, delka)
## posunute_body = bdv2b(body, smer; delka=delka)
## Vstupní proměnné:
# body - vektor obsahující souřadnice bodů, které mají být posouvany. [Vector{Tuple{<:Real, <:Real}}]
# smer - vektor (dx, dy) určující pouze směr posunu. Je normalizován na jednotkový vektor. (výchozí: kladná osa x) [Tuple{<:Real, <:Real} nebo AbstractVector{<:Real}]
# delka - vzdálenost posunu. (výchozí: 1) [Real]
## Výstupní proměnné:
# posunute_body - vektor obsahující souřadnice posunutých bodů.
## Použité balíčky:
#
## Použité uživatelské funkce:
#
## Příklad:
#
###############################################################
## Použité proměnné vnitřní:
#

function bdv2b(
    body::Vector{<:Tuple{<:Real, <:Real}},
    smer::Union{Tuple{<:Real, <:Real}, AbstractVector{<:Real}}=(1, 0);
    delka::Real=1.0,
)
    delka < 0 && throw(ArgumentError("delka musi byt nezaporna"))

    dx, dy = smer
    velikost = hypot(dx, dy)
    iszero(velikost) && throw(ArgumentError("smer nesmi byt nulovy vektor"))

    jednotkova_x = dx / velikost
    jednotkova_y = dy / velikost
    posunute_body = Vector{Tuple{Float64, Float64}}(undef, length(body))
    for i in eachindex(body)
        x, y = body[i]
        posunute_body[i] = (
            x + delka * jednotkova_x,
            y + delka * jednotkova_y,
        )
    end
    return posunute_body
end

function bdv2b(
    body::Vector{<:Tuple{<:Real, <:Real}},
    smer::Union{Tuple{<:Real, <:Real}, AbstractVector{<:Real}},
    delka::Real,
)
    return bdv2b(body, smer; delka=delka)
end
