## ver: 2026-12-18
# Funkce: polygon_metrics()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon_metrics.jl
## Použité balíčky
#
## Použité uživatelské funkce:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "..", "docs", "src", "profily", "polygon_metrics.md"), String))
"""
function polygon_metrics(
    body;
    center=nothing,
    include_rmax::Bool=false,
    include_points::Bool=false,
    include_sums::Bool=false,
)
    body === nothing && return nothing
    body isa AbstractVector || body isa AbstractMatrix ||
        throw(ArgumentError("`body` musi byt polygon (vektor bodu nebo matice Nx2)."))

    point_xy(p) = begin
        if p isa Tuple
            length(p) == 2 || throw(ArgumentError(
                "Kazdy bod musi mit presne 2 souradnice (x, y).",
            ))
            return p[1], p[2]
        elseif p isa AbstractVector
            length(p) == 2 || throw(ArgumentError(
                "Kazdy bod musi mit presne 2 souradnice (x, y).",
            ))
            return p[1], p[2]
        end
        throw(ArgumentError(
            "Nepodporovany format bodu: $(typeof(p)). Pouzijte (x, y) nebo [x, y].",
        ))
    end

    n = if body isa AbstractVector
        length(body)
    else
        size(body, 2) == 2 || throw(ArgumentError(
            "Matice bodu musi mit presne 2 sloupce (x, y).",
        ))
        size(body, 1)
    end
    n >= 3 || throw(ArgumentError("Pro vypocet zadejte alespon 3 body."))

    points = if body isa AbstractVector
        [point_xy(body[i]) for i in 1:n]
    else
        [(body[i, 1], body[i, 2]) for i in 1:n]
    end

    x1, y1 = points[1]
    x2, y2 = points[2]
    cross12 = x1 * y2 - x2 * y1

    sum_cross = zero(cross12)
    sum_cx = zero((x1 + x2) * cross12)
    sum_cy = zero((y1 + y2) * cross12)
    sum_ix0 = zero((y1^2 + y1 * y2 + y2^2) * cross12)
    sum_iy0 = zero((x1^2 + x1 * x2 + x2^2) * cross12)

    for i in 1:n
        j = i == n ? 1 : i + 1
        xi, yi = points[i]
        xj, yj = points[j]
        cross = xi * yj - xj * yi

        sum_cross += cross
        sum_cx += (xi + xj) * cross
        sum_cy += (yi + yj) * cross
        sum_ix0 += (yi^2 + yi * yj + yj^2) * cross
        sum_iy0 += (xi^2 + xi * xj + xj^2) * cross
    end

    iszero(sum_cross) && throw(ArgumentError("Degenerovany polygon: plocha vychazi nulova."))

    s_signed = sum_cross / 2
    S = abs(s_signed)
    cx = sum_cx / (3 * sum_cross)
    cy = sum_cy / (3 * sum_cross)
    ix0 = sum_ix0 / 12
    iy0 = sum_iy0 / 12
    ix = ix0 - s_signed * cy^2
    iy = iy0 - s_signed * cx^2
    result = (S = S, cx = cx, cy = cy, Jp = abs(ix + iy))

    if include_rmax || center !== nothing
        cx_max, cy_max = center === nothing ? (cx, cy) : point_xy(center)
        x_first, y_first = points[1]
        r2max = zero((x_first - cx_max)^2 + (y_first - cy_max)^2)
        for (x, y) in points
            r2 = (x - cx_max)^2 + (y - cy_max)^2
            r2 > r2max && (r2max = r2)
        end
        result = merge(result, (rmax = sqrt(r2max),))
    end

    include_points && (result = merge(result, (points = points,)))
    include_sums && (result = merge(result, (
        sums = (
            sum_cross = sum_cross,
            sum_cx = sum_cx,
            sum_cy = sum_cy,
            sum_ix0 = sum_ix0,
            sum_iy0 = sum_iy0,
        ),
    )))

    return result
end
