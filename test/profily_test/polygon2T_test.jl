## ver: 2026-12-22
using Test
using StrojniSoucasti, Unitful

@testset "polygon2T" begin
    obdelnik = [(0, 0), (4, 0), (4, 3), (0, 3)]
    @test StrojniSoucasti.polygon2T(obdelnik) == (2.0, 1.5)
    @test StrojniSoucasti.polygon2T(reverse(obdelnik)) == (2.0, 1.5)
    @test StrojniSoucasti.polygon2T([0 0; 4 0; 4 3; 0 3]) == (2.0, 1.5)
    @test StrojniSoucasti.polygon2T([(0, 0), (4, 0), (4, 3), (0, 3), (0, 0)]) == (2.0, 1.5)

    # Těžiště pravého trojúhelníku je třetina od každé odvěsny.
    @test StrojniSoucasti.polygon2T([(0, 0), (4, 0), (0, 3)]) == (4 / 3, 1.0)

    body_s_otvorem = (
        [(0, 0), (10, 0), (10, 10), (0, 10)],
        [(7, 4), (9, 4), (9, 6), (7, 6)],
    )
    T_hole = StrojniSoucasti.polygon2T(body_s_otvorem)
    @test isapprox(T_hole[1], 4.875; atol=1e-12)
    @test isapprox(T_hole[2], 5.0; atol=1e-12)

    body_u = [(0u"mm", 0u"mm"), (4u"mm", 0u"mm"),
              (4u"mm", 3u"mm"), (0u"mm", 3u"mm")]
    @test StrojniSoucasti.polygon2T(body_u) == (2.0u"mm", 1.5u"mm")
    @test StrojniSoucasti.polygon2T(nothing) === nothing

    @test_throws ArgumentError StrojniSoucasti.polygon2T([(0, 0), (1, 0)])
    @test_throws ArgumentError StrojniSoucasti.polygon2T([(0, 0), (1, 0), (2, 0)])
end

nothing
