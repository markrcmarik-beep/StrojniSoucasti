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
    if polygon4test(body, 2) == false
        throw(ArgumentError("`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory)."))
    elseif polygon4prunik(body) == false
        throw(ArgumentError("Polygon je prunikovy, tj. obsahuje prunikove body."))
    end

    if !(S isa Tuple || S isa AbstractVector) || length(S) != 2
        throw(ArgumentError("`S` musi byt bod (tuple nebo vektor) se dvema souradnicemi."))
    end
    sx, sy = S

    c = cos(natoceni)
    s = sin(natoceni)

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) && length(point) == 2
    is_polygon(polygon) =
        polygon isa AbstractMatrix ||
        ((polygon isa AbstractVector || polygon isa Tuple) &&
         length(polygon) >= 3 && all(is_point, polygon))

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
        throw(ArgumentError("`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory)."))
    end

    if is_polygon(body)
        return rotate_ring(body)
    elseif (body isa Tuple || body isa AbstractVector) && !isempty(body) && all(is_polygon, body)
        return body isa Tuple ?
            Tuple(rotate_ring(ring) for ring in body) :
            [rotate_ring(ring) for ring in body]
    end

    throw(ArgumentError(
        "`body` musi byt polygon nebo kolekce polygonu (obrys a volitelne otvory).",
    ))
end