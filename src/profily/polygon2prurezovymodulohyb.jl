## ver: 2026-12-20
# Funkce: polygon2prurezovymodulohyb()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2prurezovymodulohyb.jl
## Použité balíčky
#
## Použité uživatelské funkce:
# polygon_metrics(), polygon2I()
###############################################################
## Použité proměnné vnitřní:
#
"""
    polygon2prurezovymodulohyb(body)

Vypocita elasticke prurezove moduly pro samostatny ohybovy moment kolem os x a y.
Zahrnuje deviační kvadratický moment, a proto funguje také pro nesymetrické
prurezy, jejichz osy x a y nejsou hlavni.

`body` muze byt polygon (vektor bodu, tuple bodu nebo matice Nx2), pripadne
kolekce polygonu `(obrys, otvor1, otvor2, ...)`, kde prvni polygon je obrys a
dalsi jsou volitelne otvory. Vysledek je `NamedTuple` s polozkami `Wx`, `Wy`,
`Wx_tension`, `Wx_compression`, `Wy_tension` a `Wy_compression`. `Wx` a `Wy`
jsou mensi moduly pro kladny smer prislusneho momentu; jednotky jsou delka na
treti. Pro vstup `nothing` funkce vrati `nothing`.
"""
function polygon2prurezovymodulohyb(body)
    body === nothing && return nothing

    properties = polygon2I(
        body;
        include_centroid=true,
        include_rings=true,
    )
    point_rings = [polygon_metrics(ring; include_points=true).points for ring in properties.rings]
    x1, y1 = first(first(point_rings))
    x2, y2 = first(point_rings)[2]
    first_cross = x1 * y2 - x2 * y1
    area = zero(first_cross)
    Ixy_origin = zero(x1 * y1 * first_cross)

    # Greenova veta pro integral ∫x*y dA; otvory odcitame bez ohledu na
    # orientaci jejich vrcholu.
    for (ring_index, points) in enumerate(point_rings)
        ring_cross = zero(first_cross)
        ring_Ixy_origin = zero(Ixy_origin)
        for i in eachindex(points)
            j = i == length(points) ? 1 : i + 1
            xi, yi = points[i]
            xj, yj = points[j]
            cross = xi * yj - xj * yi
            ring_cross += cross
            ring_Ixy_origin += (
                xi * yj + 2 * xi * yi + 2 * xj * yj + xj * yi
            ) * cross
        end
        sign_ring = sign(ring_cross)
        iszero(sign_ring) && throw(ArgumentError("Degenerovany polygon."))
        role_sign = ring_index == 1 ? 1 : -1
        orientation_sign = role_sign * sign_ring
        area += orientation_sign * ring_cross / 2
        Ixy_origin += orientation_sign * ring_Ixy_origin / 24
    end

    Ixy = Ixy_origin - area * properties.cx * properties.cy
    determinant = properties.Ix * properties.Iy - Ixy^2
    determinant > zero(determinant) || throw(ArgumentError(
        "Nelze urcit prurezovy modul: kvadraticke momenty jsou degenerovane.",
    ))

    # Pri nesymetrickem prurezu vyvola cisty moment kolem x nebo y napeti,
    # ktere zavisi na obou souradnicich. Maximum linearni funkce lezi ve vrcholu.
    stress_per_Mx = [
        (properties.Iy * (y - properties.cy) - Ixy * (x - properties.cx)) / determinant
        for points in point_rings for (x, y) in points
    ]
    stress_per_My = [
        (Ixy * (y - properties.cy) - properties.Ix * (x - properties.cx)) / determinant
        for points in point_rings for (x, y) in points
    ]

    max_Mx_tension = maximum(stress_per_Mx)
    max_Mx_compression = -minimum(stress_per_Mx)
    max_My_tension = maximum(stress_per_My)
    max_My_compression = -minimum(stress_per_My)
    all(value -> value > zero(value), (
        max_Mx_tension,
        max_Mx_compression,
        max_My_tension,
        max_My_compression,
    )) || throw(ArgumentError("Nelze urcit krajni napeti v prurezu."))

    Wx_tension = inv(max_Mx_tension)
    Wx_compression = inv(max_Mx_compression)
    Wy_tension = inv(max_My_tension)
    Wy_compression = inv(max_My_compression)
    Wx = min(Wx_tension, Wx_compression)
    Wy = min(Wy_tension, Wy_compression)

    return (; Wx, Wy, Wx_tension, Wx_compression, Wy_tension, Wy_compression)
end
