## ver: 2026-12-21
# Funkce: polygon4prunik()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon4prunik.jl
## Použité balíčky
# Unitful
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
using Unitful

"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon4prunik.md"), String))
"""
function polygon4prunik(body)
    polygon4test(body) || return false

    is_real_coord(coordinate) =
        (coordinate isa Real ||
         (coordinate isa Unitful.AbstractQuantity && Unitful.ustrip(coordinate) isa Real)) &&
        isfinite(coordinate)

    is_point(point) =
        (point isa Tuple || point isa AbstractVector) && length(point) == 2
    is_polygon(polygon) =
        polygon isa AbstractMatrix ||
        ((polygon isa AbstractVector || polygon isa Tuple) &&
         length(polygon) >= 3 && all(is_point, polygon))

    polygons = is_polygon(body) ? (body,) : body
    rings = Vector{Vector{Tuple}}()

    orientation(a, b, c) =
        (b[1] - a[1]) * (c[2] - a[2]) -
        (b[2] - a[2]) * (c[1] - a[1])
    on_segment(a, b, point) =
        min(a[1], b[1]) <= point[1] <= max(a[1], b[1]) &&
        min(a[2], b[2]) <= point[2] <= max(a[2], b[2])

    segments_intersect(a, b, c, d) = begin
        o1 = orientation(a, b, c)
        o2 = orientation(a, b, d)
        o3 = orientation(c, d, a)
        o4 = orientation(c, d, b)

        if iszero(o1) && on_segment(a, b, c)
            return true
        elseif iszero(o2) && on_segment(a, b, d)
            return true
        elseif iszero(o3) && on_segment(c, d, a)
            return true
        elseif iszero(o4) && on_segment(c, d, b)
            return true
        end

        (sign(o1) * sign(o2) < 0) && (sign(o3) * sign(o4) < 0)
    end

    for polygon in polygons
        points = if polygon isa AbstractMatrix
            [(polygon[i, 1], polygon[i, 2]) for i in axes(polygon, 1)]
        else
            [(point[1], point[2]) for point in polygon]
        end

        all(is_real_coord, Iterators.flatten(points)) || return false

        length(points) >= 2 && points[1] == points[end] && pop!(points)
        length(points) >= 3 || return false
        n = length(points)

        for i in 1:n
            next_i = i == n ? 1 : i + 1
            points[i] == points[next_i] && return false
        end

        for i in 1:n
            previous_i = i == 1 ? n : i - 1
            next_i = i == n ? 1 : i + 1
            a, b, c = points[previous_i], points[i], points[next_i]
            if iszero(orientation(a, b, c)) &&
               (on_segment(a, b, c) || on_segment(b, c, a))
                return false
            end
        end

        push!(rings, points)
    end

    for first_ring in eachindex(rings), second_ring in first_ring:length(rings)
        first_points = rings[first_ring]
        second_points = rings[second_ring]
        for i in eachindex(first_points), j in eachindex(second_points)
            if first_ring == second_ring
                j <= i && continue
                n = length(first_points)
                (j == i + 1 || (i == 1 && j == n)) && continue
            end

            a = first_points[i]
            b = first_points[i == length(first_points) ? 1 : i + 1]
            c = second_points[j]
            d = second_points[j == length(second_points) ? 1 : j + 1]
            segments_intersect(a, b, c, d) && return false
        end
    end

    true
end
