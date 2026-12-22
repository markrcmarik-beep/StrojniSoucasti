# ver: 2026-12-21
using Test
using StrojniSoucasti

@testset "polygon4prunik" begin
    square = [(0, 0), (10, 0), (10, 10), (0, 10)]
    nested = (
        square,
        [(1, 1), (3, 1), (3, 3), (1, 3)],
        [(5, 5), (9, 5), (9, 9), (5, 9)],
    )

    @test StrojniSoucasti.polygon4prunik(square)
    @test StrojniSoucasti.polygon4prunik(nested)
    @test StrojniSoucasti.polygon4prunik([square..., square[1]])
    @test StrojniSoucasti.polygon4prunik([0 0; 10 0; 10 10; 0 10])
    @test StrojniSoucasti.polygon4prunik(
        [(0, 0), (2, 0), (2, 1), (4, 1), (4, 0), (6, 0), (6, 2), (0, 2)],
    )

    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (4, 4), (0, 4), (4, 0)],
    )
    @test !StrojniSoucasti.polygon4prunik([
        (0, 5), (2, -4), (-4, 1), (4, 1), (-2, -4),
    ])
    @test !StrojniSoucasti.polygon4prunik([
        (0, 0), (2, 0), (2, 2), (0, 2),
        (0, 0), (-2, 0), (-2, -2), (0, -2),
    ])
    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (4, 0), (2, 0), (2, 2), (0, 2)],
    )
    @test !StrojniSoucasti.polygon4prunik((
        [(0, 0), (4, 0), (4, 4), (0, 4)],
        [(2, -1), (5, 2), (2, 5)],
    ))
    @test !StrojniSoucasti.polygon4prunik((
        [(0, 0), (4, 0), (4, 4), (0, 4)],
        [(4, 1), (5, 1), (5, 2), (4, 2)],
    ))
    @test !StrojniSoucasti.polygon4prunik([(0, 0), (1, 0)])
    @test !StrojniSoucasti.polygon4prunik(nothing)
    @test !StrojniSoucasti.polygon4prunik([])
    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (4, 0), (4, 4, 0), (0, 4)],
    )
    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (4, 0), (4, "4"), (0, 4)],
    )
    @test !StrojniSoucasti.polygon4prunik((
        square,
        [(0, 0), (1, 0), (1, "1")],
    ))
    @test !StrojniSoucasti.polygon4prunik([0 0 0; 10 0 0; 10 10 0])
    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (10, 0), (10, NaN), (0, 10)],
    )
    @test !StrojniSoucasti.polygon4prunik(
        [(0, 0), (10, 0), (10, 0), (0, 10)],
    )
end

nothing
