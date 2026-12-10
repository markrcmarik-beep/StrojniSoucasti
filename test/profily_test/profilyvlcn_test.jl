# ver: 2026-12-10
## Funkce: profilyvlcn()
using Test
using StrojniSoucasti
using Unitful

@testset "profilyvlcn – základní geometrické veličiny" begin

    # ------------------------------------------------------------
    # Definice testovacích tvarů
    # ------------------------------------------------------------
    PLO_01 = Dict(
        :info => "PLO",
        :a => 20u"mm",
        :b => 10u"mm"
    )
    PLO_01_BEZ_JEDNOTKY = Dict(
        :info => "PLO",
        :a => 20,
        :b => 10
    )
    PLO_02 = Dict(
        :info => "PLO",
        :a => 20u"mm",
        :b => 10u"mm",
        :R => 2u"mm"
    )
    KR_01 = Dict(
        :info => "KR",
        :D => 20u"mm",
        :d => 0u"mm"
    )
    TRKR_01 = Dict(
        :info => "TRKR",
        :D => 20u"mm",
        :d => 10u"mm"
    )
    _4HR_01 = Dict(
        :info => "4HR",
        :a => 20u"mm"
    )
    _4HR_02 = Dict(
        :info => "4HR",
        :a => 20u"mm",
        :R => 3u"mm"
    )
    _6HR_01 = Dict(
        :info => "6HR",
        :s => 20u"mm"
    )
    TR4HR_01 = Dict(
        :info => "TR4HR",
        :a => 20u"mm",
        :b => 10u"mm",
        :t => 4u"mm"
    )
    # ------------------------------------------------------------
    # S – plocha průřezu
    # ------------------------------------------------------------
    @testset "S – plocha" begin
        S, txt, info = StrojniSoucasti.profilyvlcn(PLO_01, :S)
        @test S == 200u"mm^2"
        @test txt == "a*b"
        @test info == "plocha průřezu [mm²]"
        S_bez_jednotky, txt_bez_jednotky, info_bez_jednotky = StrojniSoucasti.profilyvlcn(PLO_01_BEZ_JEDNOTKY, :S)
        @test S == 200u"mm^2"
        @test txt == "a*b"
        @test info == "plocha průřezu [mm²]"

        S, txt, info = StrojniSoucasti.profilyvlcn(PLO_02, :S)
        @test ustrip(u"mm^2", S) >= 196.5 && ustrip(u"mm^2", S) <= 196.6
        @test txt == "a*b - 4*Sr(R)"
        @test info == "plocha průřezu [mm²]"

        S2, txt2, info2 = StrojniSoucasti.profilyvlcn(TRKR_01, :S)
        @test S2 ≈ pi*( (20u"mm")^2 - (10u"mm")^2 )/4
        @test txt2 == "π*(D² - d²)/4"
        @test info2 == "plocha průřezu [mm²]"
    end
    # ------------------------------------------------------------
    # Jp – polární moment
    # ------------------------------------------------------------
    @testset "Jp – polární moment" begin
        Jp1, txt1 = StrojniSoucasti.profilyvlcn(PLO_02, :Jp)
        @test Jp1 > 0u"mm^4"
        @test occursin("a*b*(a^2 + b^2)/12", txt1)

        Jp2, txt2 = StrojniSoucasti.profilyvlcn(TR4HR_01, :Jp)
        @test Jp2 > 0u"mm^4"
        @test isa(txt2, String)
    end
    # ------------------------------------------------------------
    # Wk – modul v krutu
    # ------------------------------------------------------------
    @testset "Wk – modul v krutu" begin
        Wk, txt = StrojniSoucasti.profilyvlcn(TRKR_01, :Wk)
        @test Wk ≈ pi/16 * ((20u"mm")^4 - (10u"mm")^4) / (20u"mm")
        @test txt == "π/16*(D⁴ - d⁴)/D"
    end
    # ------------------------------------------------------------
    # Ix – kvadratický moment
    # ------------------------------------------------------------
    @testset "Ix – kvadratický moment" begin
        Ix0, txt0 = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, natoceni=0)
        Ix90, txt90 = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, natoceni=pi/2)
        Ix450, txt450 = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, natoceni=5*pi/2)
        @test Ix0 == 20u"mm" * (10u"mm")^3 / 12
        @test Ix450 == Ix90 # Ověření periodicity natočení (450° == 90°)
        @test txt0 == "a*b^3/12"
        @test txt450 == txt90 # Ověření, že vzorec pro Ix se správně mění s natočením
    end
    # ------------------------------------------------------------
    # Iy – kvadratický moment
    # ------------------------------------------------------------
    @testset "Iy – kvadratický moment" begin
        Iy0, txt0 = StrojniSoucasti.profilyvlcn(PLO_01, :Iy)
        @test Iy0 == 10u"mm" * (20u"mm")^3 / 12
        @test txt0 == "b*a^3/12"
        # Přímé volání profilyvlcnIx pro :Iy (delegace na :Ix s natočením)
        Iy_direct, txt_direct = StrojniSoucasti.profilyvlcnI(PLO_01, :Iy)
        @test Iy_direct == 10 * 20^3 / 12
        @test txt_direct == "b*a^3/12"
    end
    # ------------------------------------------------------------
    # I - kvadratický moment
    # ------------------------------------------------------------
    @testset "I – kvadratický moment" begin
        I0, txt0 = StrojniSoucasti.profilyvlcn(PLO_01, :I, natoceni=0)
        I90, txt90 = StrojniSoucasti.profilyvlcn(PLO_01, :I, natoceni=pi/2)
        @test I0 == 20u"mm" * (10u"mm")^3 / 12
        @test I90 == 10u"mm" * (20u"mm")^3 / 12
        @test txt0 == "a*b^3/12"
        @test txt90 == "b*a^3/12"
    end
    # ------------------------------------------------------------
    # Symetrické tvary – ověření Ix == Iy a Ixy == 0
    # ------------------------------------------------------------
    @testset "Symetrické tvary" begin
        # Kruhová tyč (KR) – Ix == Iy a Ixy == 0
        Ix_k, _ = StrojniSoucasti.profilyvlcn(KR_01, :Ix)
        Iy_k, _ = StrojniSoucasti.profilyvlcn(KR_01, :Iy)
        Ixy_k, _ = StrojniSoucasti.profilyvlcn(KR_01, :Ixy)
        @test Ix_k == Iy_k
        @test Ixy_k == 0u"mm^4"
        # Trubka kruhová (TRKR) – Ix == Iy a Ixy == 0
        Ix_tr, _ = StrojniSoucasti.profilyvlcn(TRKR_01, :Ix)
        Iy_tr, _ = StrojniSoucasti.profilyvlcn(TRKR_01, :Iy)
        Ixy_tr, _ = StrojniSoucasti.profilyvlcn(TRKR_01, :Ixy)
        @test Ix_tr == Iy_tr
        @test Ixy_tr == 0u"mm^4"
        # Čtyřhranná tyč (4HR) – čtverec  (Ix == Iy a Ixy == 0)
        Ix_4, _ = StrojniSoucasti.profilyvlcn(_4HR_01, :Ix, natoceni=0)
        Iy_4, _ = StrojniSoucasti.profilyvlcn(_4HR_01, :Iy)
        Ixy_4, _ = StrojniSoucasti.profilyvlcn(_4HR_01, :Ixy)
        @test Ix_4 == Iy_4
        @test Ixy_4 == 0u"mm^4"
    end
    # ------------------------------------------------------------
    # Imin – minimální kvadratický moment
    # ------------------------------------------------------------
    @testset "Imin – minimální kvadratický moment" begin
        Imin1, txt1 = StrojniSoucasti.profilyvlcn(TRKR_01, :Imin)
        @test Imin1 == pi/64 * ( (20u"mm")^4 - (10u"mm")^4 )
        @test txt1 == "pi/64*(D^4 - d^4)"
        Imin2, txt2 = StrojniSoucasti.profilyvlcn(PLO_01, :Imin)
        @test Imin2 > 0u"mm^4"
        @test txt2 == "(Ix + Iy)/2 - sqrt( ((Ix - Iy)/2)^2 + Ixy^2 )"
    end
    # ------------------------------------------------------------
    # Imax – minimální kvadratický moment
    # ------------------------------------------------------------
    @testset "Imax – minimální kvadratický moment" begin
        Imax1, txt1 = StrojniSoucasti.profilyvlcn(TRKR_01, :Imax)
        @test Imax1 == pi/64 * ( (20u"mm")^4 - (10u"mm")^4 )
        @test txt1 == "pi/64*(D^4 - d^4)"
        Imax2, txt2 = StrojniSoucasti.profilyvlcn(PLO_01, :Imax)
        @test Imax2 > 0u"mm^4"
        @test txt2 == "(Ix + Iy)/2 + sqrt( ((Ix - Iy)/2)^2 + Ixy^2 )"
    end
    # ------------------------------------------------------------
    # Wx – průřezový modul v ohybu
    # ------------------------------------------------------------
    @testset "Wx – modul v ohybu" begin
        Wx_plo, txt_plo, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Wx)
        @test Wx_plo == 20u"mm" * (10u"mm")^2 / 6
        @test txt_plo == "a*b²/6"

        Wx_trkr, txt_trkr, _ = StrojniSoucasti.profilyvlcn(TRKR_01, :Wx)
        @test Wx_trkr ≈ pi/32 * ((20u"mm")^4 - (10u"mm")^4) / (20u"mm")
        @test txt_trkr == "π/32*(D⁴ - d⁴)/D"

        Wx_4hr, txt_4hr, _ = StrojniSoucasti.profilyvlcn(_4HR_01, :Wx)
        @test Wx_4hr == (20u"mm")^3 / 6
        @test txt_4hr == "a³/6"
    end
    # ------------------------------------------------------------
    # Wy – průřezový modul v ohybu
    # ------------------------------------------------------------
    @testset "Wy – modul v ohybu" begin
        Wy_plo, txt_plo, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Wy)
        @test Wy_plo == 10u"mm" * (20u"mm")^2 / 6
        @test txt_plo == "b*a²/6"

        Wy_trkr, txt_trkr, _ = StrojniSoucasti.profilyvlcn(TRKR_01, :Wy)
        @test Wy_trkr ≈ pi/32 * ((20u"mm")^4 - (10u"mm")^4) / (20u"mm")
        @test txt_trkr == "π/32*(D⁴ - d⁴)/D"

        Wy_4hr, txt_4hr, _ = StrojniSoucasti.profilyvlcn(_4HR_01, :Wy)
        @test Wy_4hr == (20u"mm")^3 / 6
        @test txt_4hr == "a³/6"
    end
    # ------------------------------------------------------------
    # Wo – průřezový modul v ohybu
    # ------------------------------------------------------------
    @testset "Wo – modul v ohybu" begin
        Wo, txt = StrojniSoucasti.profilyvlcn(PLO_01, :Wo)
        @test Wo == 20u"mm" * (10u"mm")^2 / 6
        @test txt == "a*b²/6"
    end
    @testset "stred – těžiště, střed součásti a číselný bod" begin
        Ix_t, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, stred="t")
        Ix_S, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, stred="S")
        Ix_0, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Ix, stred=(0, 0))
        @test Ix_t == 20u"mm" * (10u"mm")^3 / 12
        @test Ix_S == Ix_t
        @test Ix_0 == 20u"mm" * (10u"mm")^3 / 3

        Sx_t, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Sx, stred="t")
        Sx_0, _ = StrojniSoucasti.profilyvlcn(PLO_01, :Sx, stred=(0, 0))
        @test Sx_t == 0u"mm^3"
        @test Sx_0 == 1000u"mm^3"

        T, _, _ = StrojniSoucasti.profilyvlcn(PLO_01, :T)
        @test T == (10u"mm", 5u"mm")
        @test_throws ArgumentError StrojniSoucasti.profilyvlcn(PLO_01, :S, stred="neplatny")
    end
    # ------------------------------------------------------------
    # Chybové stavy
    # ------------------------------------------------------------
    @testset "Chybové stavy" begin
        @test_throws ErrorException StrojniSoucasti.profilyvlcn(PLO_01, :NeznamaVelicina)
        #@test_throws ErrorException StrojniSoucasti.profilyvlcn(PLO_01, :Ix, natoceni=pi/4)
    end
    #S1 = StrojniSoucasti.profilyvlcn("PLO 20x30 R5", :S)
    #println(S1)

end

nothing
