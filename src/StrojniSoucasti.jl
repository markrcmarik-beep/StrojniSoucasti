## Balíček Julia v1.13
###############################################################
## Popis balíčku
# Balíček StrojniSoucasti obsahuje funkce pro výpočet namáhání
# strojních součástí v tahu, tlaku, krutu, střihu, ohybu,
# kombinovaně a na otlačení.
# ver: 2026-12-22
## Autor: Martin
## Cesta uvnitř balíčku:
# StrojniSoucasti/src/StrojniSoucasti.jl
#
## Použité balíčky:
#
###############################################################
## Použité proměnné vnitřní:
#
"""
$(read(joinpath(@__DIR__, "..", "docs", "src", "StrojniSoucasti.md"), String))
"""
module StrojniSoucasti

# Import implementací
include("_nastaveni.jl") # nastavení balíčku
include("nastaveni.jl") # funkce nastaveni balíčku
## --- body ---
include("body/bdu2b.jl") # souřadnice bodu B z bodu A, vzdálenosti a úhlu (2D)
include("body/burub2body.jl") # body mezi dvěma přímkami spojenými kruhovým obloukem
include("body/bux2b.jl") # souřadnice bodu B z bodu A, vzdálenosti ve směru osy x a úhlu (2D)
include("body/buub2b.jl") # souřadnice bodu C z bodu A, úhlů a bodu B (2D)
include("body/ubru2bb.jl") # souřadnice bodů B a C z bodu A, úhlů a vzdálenosti (2D)
include("body/uu2u.jl") # úhel mezi dvěma úhly (2D)
include("body/brsb2body.jl") # po sobě jdoucí body na kruhovém oblouku
include("body/bSu2b.jl") # rotace bodů o zadaný úhel
include("body/bdv2b.jl") # posun bodů o zadanou vzdálenost
## --matematika--
include("matematika/parse_numeric_smart.jl")
include("matematika/vyhodnot_vyraz.jl")
## --- materialy ---
#include("materialy/request.jl")
#include("materialy/reduction_table.jl")
#include("materialy/reduction.jl")
#include("materialy/select.jl")
#include("materialy/materialytypes.jl")
include("materialy/bezpecnostgammaM.jl")
include("materialy/dovoleneNapeti.jl") # dovolená napětí
include("materialy/materialy.jl")
include("materialy/materialyDIN.jl")
include("materialy/materialyISO.jl")
include("materialy/materialyEN.jl")
include("materialy/materialyCSN.jl")
include("materialy/_materialyNactiDB.jl")
include("materialy/materialyObecne.jl")
include("materialy/mezUnavy.jl") # mez únavy
#include("materialy/_materialy_nacist.jl") # načtení dat z TOML souborů
## --- namáhání ---
include("namahani/namahanitah.jl") # namáhání tahem
include("namahani/namahanitahtext.jl")
include("namahani/namahanitlak.jl") # namáhání tlakem
include("namahani/namahanitlaktext.jl")
include("namahani/namahanikrut.jl") # namáhání krutem
include("namahani/namahanikruttext.jl")
include("namahani/namahanistrih.jl") # namáhání střihem
include("namahani/namahanistrihtext.jl")
include("namahani/namahaniohyb.jl") # namáhání ohybem
include("namahani/namahaniohybtext.jl") #
include("namahani/namahanikombinovane.jl") # namáhání kombinovaně
include("namahani/namahanikombinovanetext.jl") #
include("namahani/namahaniotl.jl") # namáhání otlačením
include("namahani/namahaniotltext.jl") # textový výpis namáhání otlačením
## --- profily ---
include("profily/body_drazka4pero.jl")
include("profily/_profilyNactiDB.jl")
include("profily/profil_TR4HR_CSN425720.jl") # profily TR4HR dle CSN 42 5720
include("profily/body_TR4HR_CSN425720.jl")
include("profily/profil_I_common.jl") # sdilene helpery pro I/IPE profily
include("profily/profil_I_CSN425550.jl") # profily I dle CSN 42 5550
include("profily/body_I_CSN425550.jl")
include("profily/profil_IPE_CSN425553.jl") # profily IPE dle CSN 42 5553
include("profily/body_IPE_CSN425553.jl")
include("profily/profiltvary.jl") # tvary profilů
include("profily/profilyvlcn.jl") # tvary profilů
include("profily/profily.jl") # tvary profilů
include("profily/profil_text_lines.jl") #
include("profily/profilyvlcnS.jl")
include("profily/profilyvlcnJ.jl")
include("profily/profilyvlcnrmax.jl")
include("profily/profilyvlcnWk.jl")
include("profily/profilyvlcnI.jl")
include("profily/profilyvlcnixy.jl")
include("profily/profilyvlcneo.jl")
include("profily/profilyvlcnWo.jl")
include("profily/profilyWo4natoceni.jl") # prurezovy modul pro ohyb dle natoceni
include("profily/profilyI4natoceni.jl") # kvadratický moment pro dané natočení profilu z jeho kvadratických momentů Ix, Iy a Ixy
include("profily/profilyIxy4natoceni.jl") # kvadratický moment Ixy pro dané natočení profilu z jeho kvadratických momentů Ix, Iy a Ixy
include("profily/profilyIminmax.jl") # minimální a maximální kvadratický moment pro dané natočení profilu z jeho kvadratických momentů Ix, Iy a Ixy
include("profily/torsion_J_TR4HR_numeric.jl") #
include("profily/hrana.jl") # hrany
include("profily/polygon_metrics.jl") # plocha, teziste, momenty setrvacnosti z obrysovych bodu
include("profily/polygon4test.jl") # kontrola vstupni struktury polygonu
include("profily/polygon4prunik.jl")
include("profily/polygon2T.jl") # teziste polygonalniho prurezu
include("profily/polygon2A.jl") # plocha obecneho tvaru z obrysovych bodu
include("profily/polygon.jl") # souhrn vlastnosti polygonu
include("profily/polygon2I.jl") # kvadraticke momenty z obrysovych bodu
include("profily/polygon2polarnimoment.jl") # polarni moment z obrysovych bodu
include("profily/polygon2eonatoceni.jl") # vzdalenost nejvzdalenejsiho vlakna od neutralni osy dle natoceni
include("profily/polygon2prurezovymodulohyb.jl") # prurezovy modul v ohybu z obrysovych bodu
include("profily/polygon2prurezovymodulkrut.jl") # modul v krutu z obrysovych bodu
include("profily/polygon2rotace.jl") # rotace polygonu kolem zadaneho bodu
## --tolerance--
include("tolerance/tolerance.jl") # tolerance
include("tolerance/toleranceISOlicovani.jl") #
include("tolerance/toleranceISOulozeni.jl") # toleranceHODN
## --spojovacimaterial--
include("spojovacimaterial/zavity.jl") # závity

include("hridel.jl")
include("hrideltext.jl")
include("ulozvypis.jl") #


# Export funkcí
export hridel, ulozvypis,
# body
bddb2b, bdu2b, brsb2body, burub2body, buub2b, bux2b,
bdv2b, bSu2b, ubru2bb, uu2u,
# materialy
dovoleneNapeti, materialy, mezUnavy,
# namahani
namahanitah, namahanitlak, namahanikrut, namahanistrih,
namahaniohyb, namahaniotl, namahanikombinovane,
# profily
profily,
# tolerance
tolerance,
# zavity
zavity

end # module StrojniSoucasti
