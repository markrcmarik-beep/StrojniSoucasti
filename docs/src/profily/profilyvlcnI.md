## funkce `profilyvlcnI.jl`
## soubor `profilyvlcnI.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Výpočet kvadratických momentů průřezu pro různé tvary podle zkratky označení.
## Vzor:
(I_hod, I_vzorec) = profilyvlcnI(tvar1, velicina, natoceni)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru a jeho rozměrech:
   Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
   Dict(:info => "OBD", :a => 30u"mm", :b => 12u"mm")
   Dict(:info => "KR", :D => 20u"mm")
   Dict(:info => "TRKR", :D => 30u"mm", :d => 20u"mm")
   Dict(:info => "4HR", :a => 20u"mm", :b => 20u"mm")
   Dict(:info => "6HR", :s => 20u"mm")
   Dict(:info => "TR4HR", :a => 20u"mm", :b => 10u"mm", :t => 4u"mm")
- `velicina` - hledaná veličina (nepovinné, výchozí hodnota :Ix):
   :Ix - kvadratický moment průřezu vůči ose x [mm⁴]
   :Iy - kvadratický moment průřezu vůči ose y [mm⁴]
   :I - kvadratický moment vůči ose natočené o úhel `natoceni` [mm⁴]
   :Ixy - deviační kvadratický moment průřezu [mm⁴]
   :Imin - minimální hlavní kvadratický moment průřezu [mm⁴]
   :Imax - maximální hlavní kvadratický moment průřezu [mm⁴]
- `natoceni` - úhel natočení souřadnicové osy [rad] (nepovinné, výchozí hodnota 0)

Úhel `natoceni` ovlivňuje veličiny `:I` a `:Ixy`. Úhly se normalizují do rozsahu `[0, 2π)`. U symetrických kruhových a šestihranných průřezů je výsledný moment nezávislý na natočení.

**Podporované tvary:**
- *"PLO {a}x{b}" - "PLO 20x10"* - obdélníkový profil
- *"OBD {a}x{b}" - "OBD 30x12"* - obdélníkový profil
- *"KR {D}" - "KR 20"* - kruhový profil
- *"KR {D}/{d}" - "KR 20/10"* - kruhový profil s vnitřním průměrem
- *"TRKR {D}x{d}" - "TRKR 20x10"* - kruhová trubka
- *"4HR {a}", "4HR {a}x{b}" - "4HR 20x20"* - čtvercový nebo obdélníkový čtyřhranný profil
- *"6HR {s}" - "6HR 20"* - pravidelný šestihranný profil, kde `s` je vzdálenost protilehlých stran
- *"TR4HR {a}x{b}x{t}" - "TR4HR 20x10x4"* - trubkový čtyřhranný profil
## Výstupní proměnné:
- `I_hod` - hodnota požadovaného kvadratického momentu [mm⁴]
- `I_vzorec` - vzorec použitý pro výpočet (řetězec)
## Příklad:
```julia
tvar = Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
Ix, vzorec = profilyvlcnI(tvar, :Ix) # Ix = 1666.6666666666667 mm⁴
Iy, vzorec = profilyvlcnI(tvar, :Iy) # Iy = 6666.666666666667 mm⁴
Imin, vzorec = profilyvlcnI(tvar, :Imin) # minimální hlavní kvadratický moment
I, vzorec = profilyvlcnI(tvar, :I, pi/4) # moment vůči ose otočené o 45°
```
