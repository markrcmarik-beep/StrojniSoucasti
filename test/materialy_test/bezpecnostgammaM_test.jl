# ver: 2026-12-02
# Testovací skript pro funkci bezpecnostgammaM.jl

using StrojniSoucasti, Test

@testset "bezpecnostgammaM" begin
    @testset "bezpecnostgammaM" begin
        @test StrojniSoucasti.bezpecnostgammaM("statický", "tah") == 1.3
        @test StrojniSoucasti.bezpecnostgammaM("tah", "statický") == 1.3
        @test StrojniSoucasti.bezpecnostgammaM("statický", "tah-střih") == 1.72
        @test StrojniSoucasti.bezpecnostgammaM("statický-statický", "tah-střih") == 1.72
        @test_throws ErrorException StrojniSoucasti.bezpecnostgammaM("cyklické", "tah")
    end

end

nothing
