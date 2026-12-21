## ver: 2026-12-20
# Funkce: polygon2rotace()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2rotace.jl
#
## Použité uživatelské funkce:
# bSu2b()
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon2rotace.md"), String))
"""
function polygon2rotace(body, natoceni::Number; S::Union{Tuple, AbstractVector}=(0, 0))
    body === nothing && return nothing

    if !(S isa Tuple || S isa AbstractVector) || length(S) != 2
        throw(ArgumentError("`S` musi byt bod (tuple nebo vektor) se dvema souradnicemi."))
    end
    sx, sy = S

    c = cos(natoceni)
    s = sin(natoceni)

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) && length(point) == 2

    rotate_point(point) = begin
        !(is_point(point)) && throw(ArgumentError(
            "Kazdy bod musi obsahovat dve souradnice (x, y).",
        ))
        x, y = point
        cx = try
            sx + x
            sx
        catch
            sx * oneunit(x)
        end
        cy = try
            sy + y
            sy
        catch
            sy * oneunit(y)
        end
        xr = cx + (x - cx) * c - (y - cy) * s
        yr = cy + (x - cx) * s + (y - cy) * c
        (xr, yr)
    end

    normalize_openings(openings) = begin
        if openings isa AbstractMatrix
            return (openings,)
        elseif openings isa AbstractVector || openings isa Tuple
            isempty(openings) && return ()
            is_point(first(openings)) && return (openings,)
            for opening in openings
                if !(opening isa AbstractVector || opening isa AbstractMatrix || opening isa Tuple)
                    throw(ArgumentError(
                        "Kazdy otvor musi byt polygon (vektor bodu, tuple bodu nebo matice Nx2).",
                    ))
                end
            end
            return openings
        end
        throw(ArgumentError("`otvory` musi byt polygon nebo kolekce polygonu."))
    end

    rotate_ring(ring) = begin
        if ring isa AbstractMatrix
            size(ring, 2) == 2 || throw(ArgumentError(
                "Matice polygonu musi mit Nx2 souradnic.",
            ))
            size(ring, 1) >= 3 || throw(ArgumentError(
                "Polygon musi obsahovat alespon tri body.",
            ))
            points = [(ring[i, 1], ring[i, 2]) for i in axes(ring, 1)]
            rotated = rotate_point.(points)
            return hcat(
                [point[1] for point in rotated],
                [point[2] for point in rotated],
            )
        elseif ring isa AbstractVector
            length(ring) >= 3 || throw(ArgumentError(
                "Polygon musi obsahovat alespon tri body.",
            ))
            is_point(first(ring)) || throw(ArgumentError(
                "Polygon musi obsahovat body (x, y).",
            ))
            rotated = rotate_point.(ring)
            if first(ring) isa Tuple
                return rotated
            elseif first(ring) isa AbstractVector
                return [[point[1], point[2]] for point in rotated]
            end
            throw(ArgumentError("Nepodporovana reprezentace bodu polygonu."))
        elseif ring isa Tuple
            if is_point(ring)
                throw(ArgumentError("Polygon musi obsahovat vic nez jeden bod."))
            elseif !isempty(ring) && is_point(first(ring))
                length(ring) >= 3 || throw(ArgumentError(
                    "Polygon musi obsahovat alespon tri body.",
                ))
                return Tuple(rotate_point.(ring))
            end
            throw(ArgumentError("Polygon musi obsahovat body (x, y)."))
        end
        throw(ArgumentError("`body` musi byt polygon nebo NamedTuple s polozkami `obrys` a `otvory`."))
    end

    if body isa NamedTuple{(:obrys, :otvory)}
        openings = normalize_openings(body.otvory)
        rotated_openings = if openings isa Tuple
            Tuple(rotate_ring(opening) for opening in openings)
        elseif openings isa AbstractVector
            [rotate_ring(opening) for opening in openings]
        else
            Tuple(rotate_ring(opening) for opening in openings)
        end
        return (
            obrys = rotate_ring(body.obrys),
            otvory = rotated_openings,
        )
    elseif body isa AbstractVector || body isa AbstractMatrix || body isa Tuple
        return rotate_ring(body)
    end

    throw(ArgumentError(
        "`body` musi byt polygon nebo NamedTuple s polozkami `obrys` a `otvory`.",
    ))
end