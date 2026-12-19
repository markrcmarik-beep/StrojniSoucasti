## funkce `profilyvlcnixy.jl`
## soubor `profilyvlcnixy.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Výpočet poloměru setrvačnosti průřezu pro různé tvary podle zkratky označení. Výpočetní vzorce a jejich textové zápisy se načítají ze souboru `profilyvlcn.toml`.
## Vzor:
(i_hod, i_vzorec) = profilyvlcnixy(tvar1, velicina, natoceni)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru a jeho rozměrech:
   Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
   Dict(:info => "OBD", :a => 30u"mm", :b => 12u"mm")
   Dict(:info => "KR", :D => 20u"mm")
   Dict(:info => "TRKR", :D => 30u"mm", :d => 20u"mm")
   Dict(:info => "4HR", :a => 20u"mm", :b => 10u"mm")
   Dict(:info => "6HR", :s => 20u"mm")
   Dict(:info => "TR4HR", :a => 20u"mm", :b => 10u"mm", :t => 4u"mm")
- `velicina` - hledaná veličina (nepovinné, výchozí hodnota :i):
   :ix - poloměr setrvačnosti vůči ose x, `sqrt(Ix/S)` [mm]
   :iy - poloměr setrvačnosti vůči ose y, `sqrt(Iy/S)` [mm]
   :i - poloměr setrvačnosti vůči obecně natočené ose, `sqrt(I/S)` [mm]
- `natoceni` - úhel natočení souřadnicové osy [rad] (nepovinné, výchozí hodnota 0)

Úhel `natoceni` ovlivňuje veličinu `:i`. Úhly se normalizují do rozsahu `[0, 2π)`. Pro hlavní osy se používá příslušná hodnota `:ix` nebo `:iy`. U kruhových a pravidelných šestihranných průřezů je poloměr setrvačnosti nezávislý na natočení.

**Podporované tvary:**
- *"PLO {a}x{b}" - "PLO 20x10"* - obdélníkový profil
- *"OBD {a}x{b}" - "OBD 30x12"* - obdélníkový profil
- *"KR {D}" - "KR 20"* - kruhový profil
- *"TRKR {D}x{d}" - "TRKR 30x20"* - kruhová trubka
- *"4HR {a}" - "4HR 20"* - čtvercový čtyřhranný profil
- *"4HR {a}x{b}" - "4HR 20x10"* - obdélníkový čtyřhranný profil
- *"6HR {s}" - "6HR 20"* - pravidelný šestihranný profil, kde `s` je vzdálenost protilehlých stran
- *"TR4HR {a}x{b}x{t}" - "TR4HR 20x10x4"* - trubkový čtyřhranný profil
## Výstupní proměnné:
- `i_hod` - hodnota požadovaného poloměru setrvačnosti [mm]
- `i_vzorec` - vzorec použitý pro výpočet (řetězec)
## Příklad:
```julia
tvar = Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
ix, vzorec = profilyvlcnixy(tvar, :ix) # poloměr setrvačnosti vůči ose x
iy, vzorec = profilyvlcnixy(tvar, :iy) # poloměr setrvačnosti vůči ose y
i, vzorec = profilyvlcnixy(tvar, :i, pi/4) # poloměr vůči ose otočené o 45°
```