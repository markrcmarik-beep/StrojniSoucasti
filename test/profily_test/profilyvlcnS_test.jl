# ver: 2026-12-15
using Test
using StrojniSoucasti
using Unitful

@testset "profilyvlcnS - plocha prurezu" begin

    PLO_01 = Dict(
        :info => "PLO",
        :a => 20,
        :b => 10
    )

    PLO_02 = Dict(
        :info => "PLO",
        :a => 20,
        :b => 10,
        :R => 2
    )

    OBD_01 = Dict(
        :info => "OBD",
        :a => 30,
        :b => 12
    )

    OBD_02 = Dict(
        :info => "OBD",
        :a => 30,
        :b => 12,
        :R => 2
    )

    KR_01a = Dict(
        :info => "KR",
        :D => 20,
        :d => 0
    )
    KR_01b = Dict(
        :info => "KR",
        :D => 20
    )
    KR_02 = Dict(
        :info => "KR",
        :D => 20,
        :d => 10
    )

    TRKR_01 = Dict(
        :info => "TRKR",
        :D => 20,
        :d => 10
    )

    _4HR_01 = Dict(
        :info => "4HR",
        :a => 20,
        :b => 20
    )

    _4HR_02 = Dict(
        :info => "4HR",
        :a => 20,
        :b => 20,
        :R => 3
    )

    _4HR_03 = Dict(
        :info => "4HR",
        :a => 20,
        :b => 10
    )

    _4HR_04 = Dict(
        :info => "4HR",
        :a => 20,
        :b => 10,
        :R => 3
    )

    _6HR_01 = Dict(
        :info => "6HR",
        :s => 20/sqrt(3) # s = 20
    )

    TR4HR_01 = Dict(
        :info => "TR4HR",
        :a => 20,
        :b => 10,
        :t => 4
    )
    TR4HR_R = Dict(
        :info => "TR4HR",
        :a => 20,
        :b => 10,
        :t => 2,
        :R => 3
    )

    @testset "zakladni tvary" begin
        S1, txt1 = StrojniSoucasti.profilyvlcnS(PLO_01)
        @test isapprox(S1, 200, atol=1e-3)
        @test txt1 == "a*b"

        S_OBD, txt_OBD = StrojniSoucasti.profilyvlcnS(OBD_01)
        @test isapprox(S_OBD, 360, atol=1e-3)
        @test txt_OBD == "a*b"

        S2, txt2 = StrojniSoucasti.profilyvlcnS(KR_01a)
        @test isapprox(S2, 314.1592653589793, atol=1e-3)
        @test txt2 == "π*(D/2)²"
        S2, txt2 = StrojniSoucasti.profilyvlcnS(KR_01b)
        @test isapprox(S2, 314.1592653589793, atol=1e-3)
        @test txt2 == "π*(D/2)²"

        S2, txt2 = StrojniSoucasti.profilyvlcnS(KR_02)
        @test isapprox(S2, 235.61944901923448, atol=1e-3)
        @test txt2 == "π*(D² - d²)/4"

        S3, txt3 = StrojniSoucasti.profilyvlcnS(TRKR_01)
        @test isapprox(S3, 235.61944901923448, atol=1e-3)
        @test occursin("D", txt3) && occursin("d", txt3)

        S4, txt4 = StrojniSoucasti.profilyvlcnS(_4HR_01)
        @test isapprox(S4, 400, atol=1e-3)
        @test txt4 == "a²"

        S4_rect, txt4_rect = StrojniSoucasti.profilyvlcnS(_4HR_03)
        @test isapprox(S4_rect, 200, atol=1e-3)
        @test txt4_rect == "a*b"

        S5, txt5 = StrojniSoucasti.profilyvlcnS(_6HR_01)
        @test isapprox(S5, 115.47005383792518, atol=1e-3)
        @test txt5 == "sqrt(3)/2*s^2"

        S6, txt6 = StrojniSoucasti.profilyvlcnS(TR4HR_01, :S)
        @test isapprox(S6, 176, atol=1e-3)
        @test txt6 == "a*b - (a-2t)*(b-2t)"

        S7, txt7 = StrojniSoucasti.profilyvlcnS(TR4HR_R)
        expected_S7 = 20*10 - (20 - 2*2)*(10 - 2*2) -
            4*StrojniSoucasti.hrana("R3")[:S] + 4*StrojniSoucasti.hrana("R1")[:S]
        @test isapprox(S7, expected_S7, atol=1e-3)
        @test txt7 == "a*b - (a-2t)*(b-2t) - 4*Sr(R) + 4*Sr(r)"
    end

    @testset "tvary s hranou R" begin
        S, txt = StrojniSoucasti.profilyvlcnS(PLO_02, :S)
        @test S >= 196.5 && S <= 196.6
        @test txt == "a*b - 4*Sr(R)"

        PLO_R_units = Dict(
            :info => "PLO",
            :a => 20u"mm",
            :b => 10u"mm",
            :R => 2u"mm"
        )
        S_units, txt_units = StrojniSoucasti.profilyvlcnS(PLO_R_units)
        @test isapprox(S_units, 200 - 4 * StrojniSoucasti.hrana("R2")[:S], atol=1e-3)
        @test txt_units == "a*b - 4*Sr(R)"

        PLO_R_zero = Dict(
            :info => "PLO",
            :a => 20u"mm",
            :b => 20u"mm",
            :R => 0u"mm"
        )
        S_zero, txt_zero = StrojniSoucasti.profilyvlcnS(PLO_R_zero)
        @test isapprox(S_zero, 400, atol=1e-3)
        @test txt_zero == "a²"

        S_OBD, txt_OBD = StrojniSoucasti.profilyvlcnS(OBD_02)
        expected_S_OBD = 30 * 12 - 4 * StrojniSoucasti.hrana("R2")[:S]
        @test isapprox(S_OBD, expected_S_OBD, atol=1e-3)
        @test txt_OBD == "a*b - 4*Sr(R)"

        S2, txt2 = StrojniSoucasti.profilyvlcnS(_4HR_02, :S)
        @test S2 < 400
        @test occursin("4*Sr(R)", txt2)

        S3, txt3 = StrojniSoucasti.profilyvlcnS(_4HR_04)
        expected_S3 = 20 * 10 - 4 * StrojniSoucasti.hrana("R3")[:S]
        @test isapprox(S3, expected_S3, atol=1e-3)
        @test txt3 == "a*b - 4*Sr(R)"
    end

    @testset "chybove stavy" begin
        @test_throws ErrorException StrojniSoucasti.profilyvlcnS(Dict(:info => "XYZ"), :S)
        @test_throws ErrorException StrojniSoucasti.profilyvlcnS(Dict(
            :info => "PLO", :a => 20, :b => 10, :R => missing
        ))
        @test_throws ErrorException StrojniSoucasti.profilyvlcnS(Dict(
            :info => "TR4HR", :a => 20, :b => 10, :t => 2, :R => 2
        ))
    end
end

nothing
