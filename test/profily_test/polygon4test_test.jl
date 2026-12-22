# ver: 2026-12-21
using Test
using StrojniSoucasti

@testset "polygon4test" begin
    polygon = [(0, 0), (10, 0), (10, 10), (0, 10)]
    holes = (
        polygon,
        [(1, 1), (3, 1), (3, 3), (1, 3)],
        [(5, 5), (9, 5), (9, 9), (5, 9)],
    )

    @test StrojniSoucasti.polygon4test(polygon)
    @test StrojniSoucasti.polygon4test(holes)
    @test StrojniSoucasti.polygon4test([polygon, holes[2]])
    @test StrojniSoucasti.polygon4test([0 0; 10 0; 10 10; 0 10])

    polygon3d = [(0, 0, 0), (10, 0, 0), (10, 10, 0), (0, 10, 0)]
    @test StrojniSoucasti.polygon4test(polygon3d, 3)
    @test StrojniSoucasti.polygon4test((polygon3d, polygon3d), 3)
    @test StrojniSoucasti.polygon4test([0 0 0; 10 0 0; 10 10 0; 0 10 0], 3)
    @test !StrojniSoucasti.polygon4test(polygon3d)
    @test !StrojniSoucasti.polygon4test((polygon3d, polygon), 3)
    @test !StrojniSoucasti.polygon4test(polygon3d, 0)

    @test !StrojniSoucasti.polygon4test([])
    @test !StrojniSoucasti.polygon4test([(0, 0), (1, 0)])
    @test !StrojniSoucasti.polygon4test([(0, 0), (1, 0), (0, "x")])
    @test !StrojniSoucasti.polygon4test((polygon, [(0, 0), (1, 0)]))
    @test !StrojniSoucasti.polygon4test([0 0 1; 10 0 1; 10 10 1])
end

nothing
