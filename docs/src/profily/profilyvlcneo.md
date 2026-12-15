## funkce `profilyvlcneo.jl`
## soubor `profilyvlcneo.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Výpočet vzdálenosti krajního vlákna od těžiště průřezu pro různé tvary podle zkratky označení. Hodnota se používá především při výpočtu průřezového modulu v ohybu `Wo`.
## Vzor:
(eo_hod, eo_vzorec) = profilyvlcneo(tvar1, velicina, natoceni)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru a jeho rozměrech:
   Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
   Dict(:info => "OBD", :a => 30u"mm", :b => 12u"mm")
   Dict(:info => "KR", :D => 20u"mm")
   Dict(:info => "TRKR", :D => 30u"mm", :d => 20u"mm")
   Dict(:info => "4HR", :a => 20u"mm")
   Dict(:info => "6HR", :s => 20u"mm")
   Dict(:info => "TR4HR", :a => 20u"mm", :b => 10u"mm", :t => 4u"mm")
- `velicina` - hledaná veličina (nepovinné, výchozí hodnota :eo):
   :eo - vzdálenost krajního vlákna od těžiště pro obecně natočenou osu [mm]
   :ex - vzdálenost krajního vlákna od těžiště vůči ose x [mm]
   :ey - vzdálenost krajního vlákna od těžiště vůči ose y [mm]
- `natoceni` - úhel natočení profilu [rad] (nepovinné, výchozí hodnota 0)

Úhel `natoceni` ovlivňuje veličinu `:eo`. Úhly se normalizují do rozsahu `[0, 2π)`. U kruhových průřezů je vzdálenost krajního vlákna rovna poloměru bez ohledu na natočení.

**Podporované tvary:**
- *"PLO {a}x{b}" - "PLO 20x10"* - obdélníkový profil
- *"OBD {a}x{b}" - "OBD 30x12"* - obdélníkový profil
- *"KR {D}" - "KR 20"* - kruhový profil
- *"TRKR {D}x{d}" - "TRKR 20x10"* - kruhová trubka
- *"4HR {a}" - "4HR 20"* - čtvercově čtyřhranný profil
- *"4HR {a}x{b}" - "4HR 20x10"* - obdélníkově čtyřhranný profil
- *"6HR {s}" - "6HR 20"* - pravidelný šestihranný profil, kde `s` je vzdálenost protilehlých stran
- *"TR4HR {a}x{b}x{t}" - "TR4HR 20x10x4"* - trubkový čtyřhranný profil
## Výstupní proměnné:
- `eo_hod` - hodnota vzdálenosti krajního vlákna od těžiště [mm]
- `eo_vzorec` - vzorec použitý pro výpočet (řetězec)
## Příklad:
```julia
tvar = Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
ex, vzorec = profilyvlcneo(tvar, :ex) # ex = 5 mm
ey, vzorec = profilyvlcneo(tvar, :ey) # ey = 10 mm
eo, vzorec = profilyvlcneo(tvar, :eo, pi/4) # vzdálenost při natočení 45°
```
