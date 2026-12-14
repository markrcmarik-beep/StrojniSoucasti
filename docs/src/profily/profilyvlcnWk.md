## funkce `profilyvlcnWk.jl`
## soubor `profilyvlcnWk.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočet průřezový modul v krutu, torzní moment v krutu pro různé tvary dle zkratky označeni.
## Vzor:
vystupni_promenne = profilyvlcnWk(tvar1, velicina)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru, např.: 
   Dict("info" => "PLO", "a" => 20u"mm", "b" => 10u"mm"), 
   Dict("info" => "KR", "D" => 30u"mm"),
   Dict("info" => "TRKR", "D" => 30u"mm", "d" => 20u"mm"),
   Dict("info" => "4HR", "a" => 20u"mm"),
   Dict("info" => "6HR", "s" => 20u"mm"),
   Dict("info" => "TR4HR", "a" => 20u"mm", "b" => 10u"mm", "t" => 4u"mm")
- `velicina` - hledaná veličina: 
   :Wk - Průřezový modul v krutu [mm³]
   :Wt - Průřezový torzní modul v krutu [mm³]
**Podporované tvary:**
- *"PLO {a}x{b}" - "PLO 20x10"* - obdélníkový profil
- *"PLO {a}x{b}R{r}" - "PLO 20x10R3"* - obdélníkový profil s rádiusem
- *"OBD {a}x{b}" - "OBD 20x10"* - obdélníkový profil
- *"OBD {a}x{b}R{r}" - "OBD 20x10R3"* - obdélníkový profil s rádiusem
- *"KR {D}" - "KR 20"* - kruhový profil
- *"KR {D}/{d}" - "KR 20/10"* - kruhový profil s vnitřním průměrem (trubka)
- *"TRKR {D}x{t}" - "TRKR 20x2"* - trubkový kruhový profil
- *"4HR {a}" - "4HR 20"* - čtyřhranný profil
- *"4HR {a}R{r}" - "4HR 20R3"* - čtyřhranný profil s rádiusem
- *"4HR {a}x{b}" - "4HR 20x10"* - čtyřhranný profil obdélníkový
- *"4HR {a}x{b}R{r}" - "4HR 20x10R3"* - čtyřhranný profil obdélníkový s rádiusem
- *"6HR {s}" - "6HR 20"* - šestihranný profil
- *"TR4HR {a}x{b}x{t}", "TR4HR {a}x{t}" - "TR4HR 20x20x2", "TR4HR 20x2"* - trubkový čtyřhranný profil dle ČSN 425720
- *"TR4HR {a}x{b}x{t}", "TR4HR {a}x{t}" - "TR4HR 20x20x2", "TR4HR 20x2"* - trubkový čtyřhranný profil
- *"TR4HR {a}x{b}x{t}R{r}", "TR4HR {a}x{t}R{r}" - "TR4HR 20x20x2R3", "TR4HR 20x2R3"* - trubkový čtyřhranný profil s rádiusem
- *"I {n}"* - I profil dle ČSN 425550
- *"IPE {n}"* - IPE profil dle ČSN 425553
## Výstupní proměnné:
- `vystupni_promenne` - Struktura (Dict) s rozměry profilu a případně i s vypočtenými vlastnostmi. V tomto případě průřezový modul v krutu Wk.
## Příklad:
```julia
tvar = Dict("info" => "PLO", "a" => 20u"mm", "b" => 10u"mm") # Definice tvaru plošné tyče o rozměrech 20 mm x 10 mm
Wk, vzorec = profilyvlcnWk(tvar, :Wk) # Průřezový modul v krutu pro plošnou tyč vrátí Wk a použitý vzorec
```
