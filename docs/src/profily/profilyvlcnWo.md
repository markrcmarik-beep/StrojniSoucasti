## funkce `profilyvlcnWo.jl`
## soubor `profilyvlcnWo.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Výpočet průřezového modulu v ohybu pro různé tvary podle zkratky označení.
## Vzor:
(Wo_hod, Wo_vzorec) = profilyvlcnWo(tvar1, velicina, natoceni)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru a jeho rozměrech:
   Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
   Dict(:info => "KR", :D => 30u"mm")
   Dict(:info => "TRKR", :D => 30u"mm", :d => 20u"mm")
   Dict(:info => "4HR", :a => 20u"mm")
   Dict(:info => "6HR", :s => 20u"mm")
   Dict(:info => "TR4HR", :a => 20u"mm", :b => 10u"mm", :t => 4u"mm")
- `velicina` - hledaná veličina (nepovinné, výchozí hodnota :Wo):
   :Wo - průřezový modul v ohybu [mm³]
   :Wx - průřezový modul v ohybu vůči ose x [mm³]
   :Wy - průřezový modul v ohybu vůči ose y [mm³]
- `natoceni` - úhel natočení profilu [rad] (nepovinné, výchozí hodnota 0)

Při výpočtu `:Wo` se u obdélníkových, čtyřhranných a trubkových čtyřhranných profilů mohou použít příslušné osové moduly `:Wx` a `:Wy`. U šestihranného profilu platí u výchozího natočení 0 rad `:Wx` a u natočení π/6 rad `:Wy`; při jiném natočení se vypočítá obecný modul ze momentu setrvačnosti a vzdálenosti krajního vlákna.

**Podporované tvary:**
- *"PLO {a}x{b}" - "PLO 20x10"* - obdélníkový profil
- *"OBD {a}x{b}" - "OBD 20x10"* - obdélníkový profil
- *"KR {D}" - "KR 20"* - kruhový profil
- *"KR {D}/{d}" - "KR 20/10"* - kruhový profil s vnitřním průměrem
- *"TRKR {D}x{d}" - "TRKR 20x10"* - kruhová trubka
- *"4HR {a}" - "4HR 20"* - čtvercově čtyřhranný profil
- *"4HR {a}x{b}" - "4HR 20x10"* - obdélníkově čtyřhranný profil
- *"6HR {s}" - "6HR 20"* - šestihranný profil, kde `s` je vzdálenost protilehlých stran
- *"TR4HR {a}x{b}x{t}" - "TR4HR 20x10x4"* - trubkový čtyřhranný profil
## Výstupní proměnné:
- `Wo_hod` - hodnota průřezového modulu v ohybu [mm³]
- `Wo_vzorec` - vzorec použitý pro výpočet (řetězec)

Funkce vrací také text vzorce pro veličiny `:Wx` a `:Wy`.
## Příklad:
```julia
tvar = Dict(:info => "PLO", :a => 20u"mm", :b => 10u"mm")
Wo, vzorec = profilyvlcnWo(tvar, :Wo, 0) # Wo = 333.3333333333333 mm³

Wo, vzorec = profilyvlcnWo(tvar, :Wo, pi/2) # Wo = 666.6666666666666 mm³
```
