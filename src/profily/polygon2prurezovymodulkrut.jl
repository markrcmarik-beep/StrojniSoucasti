## ver: 2026-12-18
# Funkce: polygon2prurezovymodulkrut()
## Autor: Martin
#
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/profily/polygon2prurezovymodulkrut.jl
## Použité balíčky
# Unitful
## Použité uživatelské funkce:
# polygon2I(), polygon_metrics()
###############################################################
## Použité proměnné vnitřní:
#
using Unitful

"""
    polygon2prurezovymodulkrut(body; resolution=200, tol=1e-8, maxiter=100_000)

Numericky vypocita torzni prurezovy modul `Wk = Mk / τmax` polygonalniho
prurezu z Prandtlovy napetove funkce pro Saint-Venantovu torzi s volnym
warpingem. Resi rovnici `Δφ = -2`, `φ = 0` na obvodu, a z ni urci
`Wk = 2∫φ dA / max(√((∂φ/∂x)^2 + (∂φ/∂y)^2))` metodou konecnych
diferenci na pravidelne siti.

`body` muze byt polygon (vektor bodu, tuple bodu nebo matice Nx2), pripadne
kolekce polygonu `(obrys, otvor1, otvor2, ...)`, kde prvni polygon je obrys a
dalsi jsou volitelne otvory. Vstup muze pouzivat ciselne souradnice nebo
jednotky Unitful. `resolution` urcuje pocet sitovych uzlu na delsi strane
obalkoveho obdelniku; zvysenim rozliseni lze overit konvergenci.

U polygonu s ostrymi vnitrnimi rohy muze byt teoreticke maximalni napeti
singularni. U takoveho prurezu je vypocet zavisly na siti; pro fyzikalne
smysluplny vysledek je treba zadat skutecne polomery zaobleni.
"""
function polygon2prurezovymodulkrut(
    body;
    resolution::Integer=200,
    tol::Real=1e-8,
    maxiter::Integer=100_000,
)
    body === nothing && return nothing
    resolution >= 20 || throw(ArgumentError("`resolution` musi byt alespon 20."))
    tol > 0 || throw(ArgumentError("`tol` musi byt kladne."))
    maxiter > 0 || throw(ArgumentError("`maxiter` musi byt kladne."))

    # Pouzijeme existujici kontrolu polygonu a normalizaci seznamu otvoru.
    section = polygon2I(body; include_rings=true)
    raw_rings = section.rings
    point_rings = [polygon_metrics(ring; include_points=true).points for ring in raw_rings]
    first_coordinate = first(first(point_rings))[1]
    has_units = first_coordinate isa Unitful.AbstractQuantity
    coordinate_unit = has_units ? Unitful.unit(first_coordinate) : nothing

    scalar_coordinate(value) = begin
        if has_units
            value isa Unitful.AbstractQuantity || throw(ArgumentError(
                "Vsechny souradnice musi mit kompatibilni delkove jednotky.",
            ))
            return Float64(Unitful.ustrip(Unitful.uconvert(coordinate_unit, value)))
        elseif value isa Unitful.AbstractQuantity
            throw(ArgumentError(
                "Vsechny souradnice musi mit kompatibilni delkove jednotky.",
            ))
        end
        return Float64(value)
    end

    rings = Vector{Vector{Tuple{Float64,Float64}}}()
    for point_ring in point_rings
        converted = [(scalar_coordinate(x), scalar_coordinate(y)) for (x, y) in point_ring]
        if length(converted) > 1 && first(converted) == last(converted)
            pop!(converted)
        end
        length(converted) >= 3 || throw(ArgumentError(
            "Kazdy obrys musi obsahovat alespon tri ruzne body.",
        ))
        all(p -> isfinite(p[1]) && isfinite(p[2]), converted) || throw(ArgumentError(
            "Souradnice polygonu musi byt konecna cisla.",
        ))
        push!(rings, converted)
    end

    all_x = [p[1] for ring in rings for p in ring]
    all_y = [p[2] for ring in rings for p in ring]
    xmin, xmax = extrema(all_x)
    ymin, ymax = extrema(all_y)
    scale = max(xmax - xmin, ymax - ymin)
    iszero(scale) && throw(ArgumentError("Polygon ma nulovy rozmer."))

    # Pocita se v jednotkovem meritku, aby numerika nebyla zavisla na tom,
    # zda jsou souradnice zadany napr. v metrech nebo milimetrech.
    normalized_rings = [[((x - xmin) / scale, (y - ymin) / scale) for (x, y) in ring]
                        for ring in rings]
    span_x = (xmax - xmin) / scale
    span_y = (ymax - ymin) / scale
    nx, ny = if span_x >= span_y
        resolution, max(3, round(Int, resolution * span_y / span_x))
    else
        max(3, round(Int, resolution * span_x / span_y)), resolution
    end
    hx = span_x / (nx - 1)
    hy = span_y / (ny - 1)

    # Vraci 1 pro vnitrek, 0 pro hranici a -1 pro vnejsi oblast.
    point_relation(x, y, ring) = begin
        inside = false
        for i in eachindex(ring)
            j = i == length(ring) ? 1 : i + 1
            xi, yi = ring[i]
            xj, yj = ring[j]
            cross = (x - xi) * (yj - yi) - (y - yi) * (xj - xi)
            edge_scale = max(1.0, abs(xj - xi), abs(yj - yi))
            edge_tol = 64eps(Float64) * edge_scale
            if abs(cross) <= edge_tol &&
               min(xi, xj) - edge_tol <= x <= max(xi, xj) + edge_tol &&
               min(yi, yj) - edge_tol <= y <= max(yi, yj) + edge_tol
                return 0
            end
            if (yi > y) != (yj > y)
                x_intersect = xi + (y - yi) * (xj - xi) / (yj - yi)
                x < x_intersect && (inside = !inside)
            end
        end
        return inside ? 1 : -1
    end

    hole_rings = collect(Iterators.drop(normalized_rings, 1))
    hole_count = length(hole_rings)
    active = falses(nx, ny)
    boundary_labels = zeros(Int, nx, ny)
    for i in 1:nx, j in 1:ny
        x = (i - 1) * hx
        y = (j - 1) * hy
        outer_relation = point_relation(x, y, normalized_rings[1])
        outer_relation == -1 && continue
        for hole_index in eachindex(hole_rings)
            if point_relation(x, y, hole_rings[hole_index]) >= 0
                boundary_labels[i, j] = hole_index
                break
            end
        end
        if boundary_labels[i, j] == 0 && outer_relation == 1
            active[i, j] = true
        end
    end
    any(active) || throw(ArgumentError(
        "Polygon je prilis uzky pro toto rozliseni; zvyste `resolution`.",
    ))

    # Resi Δφ = -source. Vnejsi okraj ma φ=0; kazdy otvor ma vlastni
    # konstantni okrajovou hodnotu urcenou podminkou jednoznacneho warpingu.
    inv_hx2 = inv(hx^2)
    inv_hy2 = inv(hy^2)
    denominator = 2 * (inv_hx2 + inv_hy2)
    omega = 1.85
    solve_prandtl(boundary_values::Vector{Float64}, source::Float64) = begin
        phi = zeros(Float64, nx, ny)
        for i in 1:nx, j in 1:ny
            label = boundary_labels[i, j]
            label > 0 && (phi[i, j] = boundary_values[label])
        end

        converged = false
        for _ in 1:maxiter
            max_change = 0.0
            for i in 2:nx-1, j in 2:ny-1
                active[i, j] || continue
                candidate = (
                    (phi[i + 1, j] + phi[i - 1, j]) * inv_hx2 +
                    (phi[i, j + 1] + phi[i, j - 1]) * inv_hy2 + source
                ) / denominator
                change = omega * (candidate - phi[i, j])
                phi[i, j] += change
                max_change = max(max_change, abs(change))
            end
            if max_change <= tol
                converged = true
                break
            end
        end
        converged || throw(ErrorException(
            "Numericke reseni torze nedosahlo konvergence; zvyste `maxiter` nebo `tol`.",
        ))
        return phi
    end

    phi0 = solve_prandtl(zeros(Float64, hole_count), 2.0)
    hole_areas = Float64[polygon_metrics(ring).S for ring in hole_rings]
    hole_constants = zeros(Float64, hole_count)

    if hole_count > 0
        hole_flux(phi, hole_index) = begin
            flux = 0.0
            for i in 2:nx-1, j in 2:ny-1
                active[i, j] || continue
                if i > 1 && !active[i - 1, j] && boundary_labels[i - 1, j] == hole_index
                    flux += (phi[i - 1, j] - phi[i, j]) * hy / hx
                end
                if i < nx && !active[i + 1, j] && boundary_labels[i + 1, j] == hole_index
                    flux += (phi[i + 1, j] - phi[i, j]) * hy / hx
                end
                if j > 1 && !active[i, j - 1] && boundary_labels[i, j - 1] == hole_index
                    flux += (phi[i, j - 1] - phi[i, j]) * hx / hy
                end
                if j < ny && !active[i, j + 1] && boundary_labels[i, j + 1] == hole_index
                    flux += (phi[i, j + 1] - phi[i, j]) * hx / hy
                end
            end
            return flux
        end

        zero_hole_fluxes = [hole_flux(phi0, i) for i in 1:hole_count]
        flux_matrix = zeros(Float64, hole_count, hole_count)
        harmonic_fields = Vector{Matrix{Float64}}(undef, hole_count)
        for k in 1:hole_count
            boundary_values = zeros(Float64, hole_count)
            boundary_values[k] = 1.0
            harmonic_fields[k] = solve_prandtl(boundary_values, 0.0)
            for j in 1:hole_count
                flux_matrix[j, k] = hole_flux(harmonic_fields[k], j)
            end
        end

        # Q_j = 2*A_j je podminka kompatibility warpingu kolem kazdeho otvoru.
        rhs = 2 .* hole_areas .- zero_hole_fluxes
        augmented = hcat(flux_matrix, rhs)
        for k in 1:hole_count
            pivot_row = k - 1 + argmax(abs.(augmented[k:end, k]))
            abs(augmented[pivot_row, k]) > eps(Float64) || throw(ArgumentError(
                "Nelze vyresit kompatibilitu torze otvoru; zvyste `resolution`.",
            ))
            if pivot_row != k
                augmented[k, :], augmented[pivot_row, :] =
                    copy(augmented[pivot_row, :]), copy(augmented[k, :])
            end
            for i in k+1:hole_count
                factor = augmented[i, k] / augmented[k, k]
                augmented[i, k:end] .-= factor .* augmented[k, k:end]
            end
        end
        for i in hole_count:-1:1
            hole_constants[i] = (
                augmented[i, end] -
                sum(
                    (augmented[i, j] * hole_constants[j] for j in i+1:hole_count);
                    init=0.0,
                )
            ) / augmented[i, i]
        end

        phi0 .+= sum(hole_constants[k] .* harmonic_fields[k] for k in 1:hole_count)
    end

    torsion_constant = 2 * sum(phi0[i, j] for i in 1:nx, j in 1:ny if active[i, j]) * hx * hy
    torsion_constant += 2 * sum(hole_constants .* hole_areas)
    tau_per_twist = 0.0
    for i in 2:nx-1, j in 2:ny-1
        active[i, j] || continue
        dphidx = (phi0[i + 1, j] - phi0[i - 1, j]) / (2hx)
        dphidy = (phi0[i, j + 1] - phi0[i, j - 1]) / (2hy)
        tau_per_twist = max(tau_per_twist, hypot(dphidx, dphidy))
    end
    iszero(tau_per_twist) && throw(ArgumentError(
        "Nelze urcit maximalni smykove napeti pro zadany polygon.",
    ))

    Wk_normalized = torsion_constant / tau_per_twist
    Wk = Wk_normalized * scale^3
    return has_units ? Wk * coordinate_unit^3 : Wk
end
