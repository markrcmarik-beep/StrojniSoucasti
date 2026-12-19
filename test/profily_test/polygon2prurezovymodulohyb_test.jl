using Test
using StrojniSoucasti, Unitful

@testset "polygon2prurezovymodulohyb" begin
    obdelnik = [(0, 0), (4, 0), (4, 3), (0, 3)]
    W = StrojniSoucasti.polygon2prurezovymodulohyb(obdelnik)
    @test W.Wx == 6.0
    @test W.Wy == 8.0
    @test W.Wx_tension == 6.0
    @test W.Wx_compression == 6.0
    @test W.Wy_tension == 8.0
    @test W.Wy_compression == 8.0

    # Opačný směr vrcholů, uzavřený obrys a matice Nx2.
    W_rev = StrojniSoucasti.polygon2prurezovymodulohyb(
        [(0, 0), (0, 3), (4, 3), (4, 0)],
    )
    @test W_rev == W
    W_closed = StrojniSoucasti.polygon2prurezovymodulohyb(
        [(0, 0), (4, 0), (4, 3), (0, 3), (0, 0)],
    )
    @test W_closed == W
    W_matrix = StrojniSoucasti.polygon2prurezovymodulohyb([0 0; 4 0; 4 3; 0 3])
    @test W_matrix == W

    # U trojúhelníku ověřujeme oba směry extrémního napětí.
    trojuhelnik = [(0, 0), (4, 0), (0, 3)]
    W_triangle = StrojniSoucasti.polygon2prurezovymodulohyb(trojuhelnik)
    @test isapprox(W_triangle.Wx_tension, 1.5; atol=1e-12)
    @test isapprox(W_triangle.Wx_compression, 1.5; atol=1e-12)
    @test isapprox(W_triangle.Wy_tension, 2.0; atol=1e-12)
    @test isapprox(W_triangle.Wy_compression, 2.0; atol=1e-12)

    # U lichoběžníku se Ixy=0, ale vzdálenosti vláken od osy x jsou různé.
    lichobeznik = [(-2, 0), (2, 0), (1, 3), (-1, 3)]
    W_trapezoid = StrojniSoucasti.polygon2prurezovymodulohyb(lichobeznik)
    @test isapprox(W_trapezoid.Wx_tension, 3.9; atol=1e-12)
    @test isapprox(W_trapezoid.Wx_compression, 39 / 8; atol=1e-12)
    @test W_trapezoid.Wx == W_trapezoid.Wx_tension

    # U kosého rovnoběžníku je Ixy nenulové; čistý moment kolem x/y proto
    # vyvolá normálové napětí závislé na obou souřadnicích.
    rovnobeznik = [(0, 0), (4, 2), (4, 5), (0, 3)]
    W_parallelogram = StrojniSoucasti.polygon2prurezovymodulohyb(rovnobeznik)
    @test isapprox(W_parallelogram.Wx, 6.0; atol=1e-12)
    @test isapprox(W_parallelogram.Wy, 4.8; atol=1e-12)

    # Otvor se odečte od těžiště a momentů; krajní vlákna určuje vnější obrys.
    body_s_otvorem = (
        obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
        otvory = [[(3, 3), (7, 3), (7, 7), (3, 7)]],
    )
    W_hole = StrojniSoucasti.polygon2prurezovymodulohyb(body_s_otvorem)
    @test W_hole.Wx == 812 / 5
    @test W_hole.Wy == 812 / 5

    # Zachování jednotek a prázdný vstup.
    body_u = [(0u"mm", 0u"mm"), (4u"mm", 0u"mm"),
              (4u"mm", 3u"mm"), (0u"mm", 3u"mm")]
    W_u = StrojniSoucasti.polygon2prurezovymodulohyb(body_u)
    @test W_u.Wx == 6.0u"mm^3"
    @test W_u.Wy == 8.0u"mm^3"
    @test StrojniSoucasti.polygon2prurezovymodulohyb(nothing) === nothing

    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulohyb([(0, 0), (1, 0)])
    @test_throws ArgumentError StrojniSoucasti.polygon2prurezovymodulohyb([(0, 0), (1, 0), (2, 0)])
end

nothing
