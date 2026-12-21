# ver: 2026-12-20
# Test script for bdv2b.jl

using StrojniSoucasti, Test

@testset "bdv2b" begin

    body = [(0, 0), (10, -5), (2.5, 3.5)]
    smer = (2, -1)
    delka = 5.0
    posunute = StrojniSoucasti.bdv2b(body, smer; delka=delka)

    velikost_smeru = sqrt(2^2 + (-1)^2)
    dx = delka * 2 / velikost_smeru
    dy = delka * (-1) / velikost_smeru

    @test isa(posunute, Vector{Tuple{Float64, Float64}})
    @test length(posunute) == 3
    @test posunute[1][1] ≈ dx
    @test posunute[1][2] ≈ dy
    @test posunute[2][1] ≈ 10.0 + dx
    @test posunute[2][2] ≈ -5.0 + dy
    @test posunute[3][1] ≈ 2.5 + dx
    @test posunute[3][2] ≈ 3.5 + dy

    posunute = StrojniSoucasti.bdv2b(body, smer, delka=1.0)
    @test posunute[1][1] ≈ 2 / sqrt(5)
    @test posunute[1][2] ≈ -1 / sqrt(5)

    jeden_bod_ve_vektoru = [(3, 4)]
    posunuty = StrojniSoucasti.bdv2b(jeden_bod_ve_vektoru, (-3, 1); delka=10)
    normovana = -3 / sqrt(10), 1 / sqrt(10)
    @test posunuty[1][1] ≈ 3.0 + 10 * normovana[1]
    @test posunuty[1][2] ≈ 4.0 + 10 * normovana[2]

    posunuty_poloznim_delkou = StrojniSoucasti.bdv2b(jeden_bod_ve_vektoru, (-3, 1), 10)
    @test posunuty_poloznim_delkou[1][1] ≈ 3.0 + 10 * normovana[1]
    @test posunuty_poloznim_delkou[1][2] ≈ 4.0 + 10 * normovana[2]

    @test_throws ArgumentError StrojniSoucasti.bdv2b(jeden_bod_ve_vektoru, (0, 0))
    @test_throws ArgumentError StrojniSoucasti.bdv2b(jeden_bod_ve_vektoru, (1, 0); delka=-1)

    @test_throws MethodError StrojniSoucasti.bdv2b((3, 4), (1, 2))

end

nothing
