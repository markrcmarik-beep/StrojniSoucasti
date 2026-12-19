# ver: 2026-12-18
using Test
using StrojniSoucasti, Unitful

@testset "polygon2prurezovymodulkrut" begin
    # Pro obdélník 4 x 3 dává Saint-Venantovo řešení přibližně 8.1 jednotek³.
    # Jp/rmax = 10 jednotek³, což není skutečný torzní modul nekruhového průřezu.
    obdelnik = [(0, 0), (4, 0), (4, 3), (0, 3)]
    Wk1 = StrojniSoucasti.polygon2prurezovymodulkrut(obdelnik; resolution=80)
    @test 7.5 < Wk1 < 9.0

    # Výsledek nezávisí na orientaci ani na uzavření seznamu bodů.
    Wk2 = StrojniSoucasti.polygon2prurezovymodulkrut(
        [(0, 0), (0, 3), (4, 3), (4, 0)]; resolution=80,
    )
    @test isapprox(Wk2, Wk1; rtol=1e-12)
    Wk3 = StrojniSoucasti.polygon2prurezovymodulkrut(
        [(0, 0), (4, 0), (4, 3), (0, 3), (0, 0)]; resolution=80,
    )
    @test isapprox(Wk3, Wk1; rtol=1e-12)

    # Matice Nx2 a fyzikální jednotky.
    Wk4 = StrojniSoucasti.polygon2prurezovymodulkrut(
        [0 0; 4 0; 4 3; 0 3]; resolution=80,
    )
    @test isapprox(Wk4, Wk1; rtol=1e-12)
    body_u = [(0u"mm", 0u"mm"), (4u"mm", 0u"mm"),
              (4u"mm", 3u"mm"), (0u"mm", 3u"mm")]
    Wk5 = StrojniSoucasti.polygon2prurezovymodulkrut(body_u; resolution=80)
    @test isapprox(Wk5, Wk1 * u"mm^3"; rtol=1e-12)

    # U kruhu se řešení blíží známému Wk = πr³/2.
    kruh = [(cos(t), sin(t)) for t in range(0, 2pi; length=65)[1:end-1]]
    Wk_kruh = StrojniSoucasti.polygon2prurezovymodulkrut(kruh; resolution=80)
    @test isapprox(Wk_kruh, pi / 2; rtol=0.08)

    # Obrys s otvorem; kvůli ostrým vnitřním rohům jde o síťovou aproximaci.
    body6 = (
        obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
        otvory = [[(3, 3), (7, 3), (7, 7), (3, 7)]],
    )
    Wk6 = StrojniSoucasti.polygon2prurezovymodulkrut(body6; resolution=80)
    @test isfinite(Wk6) && Wk6 > 0

    # Kruh s kruhovým otvorem ověřuje nenulovou okrajovou konstantu otvoru.
    angles = range(0, 2pi; length=65)[1:end-1]
    annulus = (
        obrys = [(cos(t), sin(t)) for t in angles],
        otvory = [[(0.5cos(t), 0.5sin(t)) for t in reverse(angles)]],
    )
    Wk_annulus = StrojniSoucasti.polygon2prurezovymodulkrut(annulus; resolution=80)
    Wk_annulus_exact = pi / 2 * (1 - 0.5^4)
    @test isapprox(Wk_annulus, Wk_annulus_exact; rtol=0.08)

    # Více oddělených otvorů vyžaduje současné řešení jejich okrajových konstant.
    angles_small = range(0, 2pi; length=17)[1:end-1]
    hole_at(x0) = [(x0 + 0.15cos(t), 0.15sin(t)) for t in angles_small]
    body_multi = (
        obrys = [(-1, -1), (1, -1), (1, 1), (-1, 1)],
        otvory = [hole_at(-0.4), hole_at(0.4)],
    )
    Wk_multi = StrojniSoucasti.polygon2prurezovymodulkrut(body_multi; resolution=60)
    @test isfinite(Wk_multi) && Wk_multi > 0

    @test StrojniSoucasti.polygon2prurezovymodulkrut(nothing) === nothing

    # Neplatné vstupy.
    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulkrut(
        [(0, 0), (1, 0)]; resolution=80,
    )
    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulkrut(
        [0 0 0; 1 1 1; 2 2 2]; resolution=80,
    )
    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulkrut(
        [(0, 0), (1, 0), (2, 0)]; resolution=80,
    )
    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulkrut(
        obdelnik; resolution=10,
    )
end

nothing
