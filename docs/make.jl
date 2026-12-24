# ver: 2026-12-24
# skript pro sestavení dokumentace balíčku pomocí Documenter.jl
using Documenter
using StrojniSoucasti

makedocs(
    sitename = "StrojniSoucasti",
    modules = [StrojniSoucasti],
    pages = [
        "Uvod" => "index.md",
        "StrojniSoucasti" => "StrojniSoucasti.md",
        "Pouziti balicku" => "pouziti.md",
        "API" => "api.md",
        # body
        # materialy
        "Materialy" => [
            "Prehled" => "materialy/materialy.md",
            "Dovolene napeti" => "materialy/dovoleneNapeti.md",
            "Bezpecnostni faktor gammaM" => "materialy/bezpecnostgammaM.md",
            "Materialy DIN" => "materialy/materialyDIN.md",
            "Materialy CSN" => "materialy/materialyCSN.md",
            "Materialy EN" => "materialy/materialyEN.md",
            "Materialy ISO" => "materialy/materialyISO.md",
            "Obecne materialy" => "materialy/materialyObecne.md",
            "Nacteni databaze materialu" => "materialy/_materialyNactiDB.md",
        ],
        # namahani
        # profily
        "Profily" => [
            "Prehled" => "profily/profily.md",
            "Profily - definice tvaru" => "profily/profiltvary.md",
            "I dle ČSN 42 5550" => "profily/profil_I_CSN425550.md",
            "IPE dle ČSN 42 5553" => "profily/profil_IPE_CSN425553.md",
            "TR4HR dle ČSN 42 5720" => "profily/profil_TR4HR_CSN425720.md",
            "Nacteni databaze profilu" => "profily/_profilyNactiDB.md",
            "Profily - obecny vypocet" => "profily/profilyvlcn.md",
            "Plocha" => "profily/profilyvlcnS.md",
            "Kvadraticky moment" => "profily/profilyvlcnI.md",
            "Polomery setrvacnosti" => "profily/profilyvlcnixy.md",
            "Deviazni kvadraticky moment pri natoceni" => "profily/profilyIxy4natoceni.md",
            "Kvadraticky moment pri natoceni" => "profily/profilyI4natoceni.md",
            "Polarni a torzni moment" => "profily/profilyvlcnJ.md",
            "Vzdalenost krajniho vlakna" => "profily/profilyvlcneo.md",
            "Prurezovy modul v ohybu" => "profily/profilyvlcnWo.md",
            "Prurezovy modul v krutu" => "profily/profilyvlcnWk.md",
            "Hrana" => "profily/hrana.md",
            "Metriky obecneho polygonu" => "profily/polygon_metrics.md",
            "Plocha obecneho polygonu" => "profily/polygon2A.md",
            "Vzdalenost krajniho vlakna obecneho polygonu" => "profily/polygon2eonatoceni.md",
            "Prurezovy modul v ohybu obecneho polygonu" => "profily/polygon2prurezovymodulohyb.md",
            "Kvadraticke momenty obecneho polygonu" => "profily/polygon2I.md",
            "Teziste obecneho polygonu" => "profily/polygon2T.md",
            "Rotace obecneho polygonu" => "profily/polygon2rotace.md",
        ],
        "Matematicke vypocty" => [
            "Vyhodnoceni vyrazu" => "matematika/vyhodnot_vyraz.md",
        ],
        # tolerance
        "Tolerance" => "tolerance/tolerance.md",
        # zavity
        "Zavity" => "spojovacimaterial/zavity.md",
    ],
)
