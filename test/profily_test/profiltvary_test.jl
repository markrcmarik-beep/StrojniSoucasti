# ver: 2026-12-24
using StrojniSoucasti, Unitful, Test

@testset "profiltvary" begin
    @testset "PLO, OBD a 4HR se společným výpočtem rozměrů" begin
        for profil in ("PLO", "OBD", "4HR"), (suffix, a, b, r) in (
            ("20", 20, 20, 0),
            ("20R3", 20, 20, 3),
            ("20x20", 20, 20, 0),
            ("20x20R3", 20, 20, 3),
            ("20x10", 20, 10, 0),
            ("20x10R3", 20, 10, 3),
        )
            dims = StrojniSoucasti.profiltvary(profil * suffix)
            @test dims[:info] == profil
            @test dims[:a] == a * u"mm"
            @test dims[:b] == b * u"mm"
            @test dims[:R] == r * u"mm"
            @test dims[:standard] == "ČSN"
            @test dims[:material] === nothing
            @test Set(keys(dims)) == Set((:info, :a, :b, :R, :a_unit, :b_unit, :R_unit, :standard, :material))
        end
    end

    dims = StrojniSoucasti.profiltvary("OBD20.5x15R3")
    @test dims[:info] == "OBD"
    @test dims[:a] == 20.5u"mm"
    @test dims[:b] == 15u"mm"
    @test dims[:R] == 3u"mm"

    dims2 = StrojniSoucasti.profiltvary("OBD 20 x 15 R 3")
    @test dims2[:info] == "OBD"
    @test dims2[:a] == 20u"mm"
    @test dims2[:b] == 15u"mm"
    @test dims2[:R] == 3u"mm"

    dims3 = StrojniSoucasti.profiltvary("KR 40.5")
    @test dims3[:info] == "KR"
    @test dims3[:D] == 40.5u"mm"
    dims3b = StrojniSoucasti.profiltvary("KR40.5/10")
    @test dims3b[:info] == "KR"
    @test dims3b[:D] == 40.5u"mm"
    @test dims3b[:d] == 10u"mm"

    dims4 = StrojniSoucasti.profiltvary("TRKR 60.5x4")
    @test dims4[:info] == "TRKR"
    @test dims4[:D] == 60.5u"mm"
    @test dims4[:t] == 4u"mm"
    @test dims4[:d] == 52.5u"mm"

    dims5 = StrojniSoucasti.profiltvary("TR4HR20x20x2R4") # existuje v DB, R se bere z DB
    @test dims5[:info] == "TR4HR"
    @test dims5[:a] == 20u"mm"
    @test dims5[:b] == 20u"mm"
    @test dims5[:t] == 2u"mm"
    # @test isapprox(dims5[:R], (8 / 3)u"mm"; atol = 1e-6u"mm")

    dims6 = StrojniSoucasti.profiltvary("TR4HR 20.5 x 20 x 2 R 4.5") # mimo DB
    @test dims6[:info] == "TR4HR"
    @test dims6[:a] == 20.5u"mm"
    @test dims6[:b] == 20u"mm"
    @test dims6[:t] == 2u"mm"
    @test dims6[:R] == 4.5u"mm"

    dims7 = StrojniSoucasti.profiltvary("TR4HR20x3") # mimo DB
    @test dims7[:info] == "TR4HR"
    @test dims7[:a] == 20u"mm"
    @test dims7[:b] == 20u"mm"
    @test dims7[:t] == 3u"mm"
    @test dims7[:R] == 0u"mm"

    dims8 = StrojniSoucasti.profiltvary("4HR25.8R2")
    @test dims8[:info] == "4HR"
    @test dims8[:a] == 25.8u"mm"
    @test dims8[:b] == 25.8u"mm"
    @test dims8[:R] == 2u"mm"

    dims8b = StrojniSoucasti.profiltvary("4HR25.8")
    @test dims8b[:info] == "4HR"
    @test dims8b[:a] == 25.8u"mm"
    @test dims8b[:b] == 25.8u"mm"
    @test dims8b[:R] == 0u"mm"

    dims9 = StrojniSoucasti.profiltvary("PLO30x10")
    @test dims9[:info] == "PLO"
    @test dims9[:a] == 30u"mm"
    @test dims9[:b] == 10u"mm"
    @test dims9[:R] == 0u"mm"

    dims10 = StrojniSoucasti.profiltvary("6HR30")
    @test dims10[:info] == "6HR"
    @test dims10[:s] == 30u"mm"
    @test dims10[:a] == 17.320508075688775u"mm"
    @test dims10[:R] == 0u"mm"

    dims11 = StrojniSoucasti.profiltvary("I80")
    @test dims11[:info] == "I"
    @test dims11[:h] == 80u"mm"
    @test dims11[:b] == 42u"mm"
    @test dims11[:t1] == 3.9u"mm"
    @test dims11[:t2] == 5.9u"mm"
    @test dims11[:R] == 3.9u"mm"
    @test dims11[:standard] == "\u010CSN425550"
    @test dims11[:material] == ["10 000", "10 370.1", "11 373", "11 375", "11 523"]

    dims12 = StrojniSoucasti.profiltvary("I 100")
    @test dims12[:info] == "I"
    @test dims12[:h] == 100u"mm"
    @test dims12[:b] == 50u"mm"
    @test dims12[:t1] == 4.5u"mm"
    @test dims12[:t2] == 6.8u"mm"
    @test dims12[:R] == 4.5u"mm"
    @test dims12[:standard] == "\u010CSN425550"
    @test dims12[:material] == ["10 000", "10 370.1", "11 373", "11 375", "11 523"]

    dims13 = StrojniSoucasti.profiltvary("IPE100")
    @test dims13[:info] == "I"
    @test dims13[:serie] == "IPE"
    @test dims13[:h] == 100u"mm"
    @test dims13[:b] == 55u"mm"
    @test dims13[:t1] == 4.1u"mm"
    @test dims13[:t2] == 5.7u"mm"
    @test dims13[:R] == 7u"mm"
    @test dims13[:R1] == 0u"mm"
    @test dims13[:standard] == "\u010CSN425553"
    @test dims13[:material] == ["11 373", "11 375", "11 503", "11 523", "15 217"]

    @test StrojniSoucasti.profiltvary("NEEXISTUJICI 10x10") === nothing
    @test StrojniSoucasti.profiltvary("PLO 10x10R10") === nothing
    @test StrojniSoucasti.profiltvary("TRKR 20x10") === nothing
    @test StrojniSoucasti.profiltvary("HEM100") === nothing
end

nothing
