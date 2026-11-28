# ver: 2026-11-25
# Testovací skript pro funkci gammaM.jl

using StrojniSoucasti, Test

@testset "gammaM" begin
    @testset "gammaM" begin
        @test StrojniSoucasti.gammaM("statický", "tah") == 1.3
        @test StrojniSoucasti.gammaM("tah", "statický") == 1.3
        @test StrojniSoucasti.gammaM("statický", "tah-střih") == 1.72
        @test StrojniSoucasti.gammaM("statický-statický", "tah-střih") == 1.72
        @test_throws ErrorException StrojniSoucasti.gammaM("cyklické", "tah")
    end

end

nothing
