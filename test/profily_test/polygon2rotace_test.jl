# ver: 2026-12-20
using Test
using StrojniSoucasti, Unitful

@testset "polygon2rotace" begin
    body = [(0, 0), (4, 0), (4, 3), (0, 3)]
    rotated = StrojniSoucasti.polygon2rotace(body, pi / 2)
    @test rotated[1][1] ≈ 0.0 atol=1e-12
    @test rotated[1][2] ≈ 0.0 atol=1e-12
    @test rotated[2][1] ≈ 0.0 atol=1e-12
    @test rotated[2][2] ≈ 4.0 atol=1e-12
    @test rotated[3][1] ≈ -3.0 atol=1e-12
    @test rotated[3][2] ≈ 4.0 atol=1e-12
    @test rotated[4][1] ≈ -3.0 atol=1e-12
    @test rotated[4][2] ≈ 0.0 atol=1e-12

    around = StrojniSoucasti.polygon2rotace(
        [(2, 1), (3, 1), (3, 2)],
        pi / 2,
        S=(1, 1),
    )
    @test around[1][1] ≈ 1.0 atol=1e-12
    @test around[1][2] ≈ 2.0 atol=1e-12
    @test around[2][1] ≈ 1.0 atol=1e-12
    @test around[2][2] ≈ 3.0 atol=1e-12

    matrix = [0 0; 4 0; 4 3; 0 3]
    rotated_matrix = StrojniSoucasti.polygon2rotace(matrix, pi / 2)
    @test rotated_matrix isa AbstractMatrix
    @test rotated_matrix[2, :] ≈ [0.0, 4.0] atol=1e-12

    body_u = [(0u"mm", 0u"mm"), (4u"mm", 0u"mm"), (4u"mm", 3u"mm")]
    rotated_u = StrojniSoucasti.polygon2rotace(body_u, pi / 2)
    @test isapprox(rotated_u[2][1], 0.0u"mm"; atol=1e-12u"mm")
    @test isapprox(rotated_u[2][2], 4.0u"mm"; atol=1e-12u"mm")

    section = (
        obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
        otvory = [
            [(3, 3), (7, 3), (7, 7), (3, 7)],
        ],
    )
    rotated_section = StrojniSoucasti.polygon2rotace(section, pi / 2)
    @test rotated_section.obrys[2][1] ≈ 0.0 atol=1e-12
    @test rotated_section.obrys[2][2] ≈ 10.0 atol=1e-12
    @test rotated_section.otvory[1][1][1] ≈ -3.0 atol=1e-12
    @test rotated_section.otvory[1][1][2] ≈ 3.0 atol=1e-12

    tuple_points = ((0, 0), (4, 0), (4, 3))
    rotated_tuple = StrojniSoucasti.polygon2rotace(tuple_points, pi / 2)
    @test rotated_tuple isa Tuple
    @test rotated_tuple[2][1] ≈ 0.0 atol=1e-12
    @test rotated_tuple[2][2] ≈ 4.0 atol=1e-12

    @test StrojniSoucasti.polygon2rotace(nothing, pi / 2) === nothing
    @test_throws ArgumentError StrojniSoucasti.polygon2rotace([(0, 0)], pi / 2)
    @test_throws ArgumentError StrojniSoucasti.polygon2rotace([0 0 0; 1 1 1; 2 2 2], pi / 2)
    @test_throws ArgumentError StrojniSoucasti.polygon2rotace(body, pi / 2, S=(1,))
end

nothing