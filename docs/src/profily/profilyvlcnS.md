## funkce `profilyvlcnS.jl`
## soubor `profilyvlcnS.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vypočet plochy pro různé tvary dle zkratky označeni. Výpočetní vzorce a jejich textové zápisy se načítají ze souboru `profilyvlcn.toml`.
## Vzor:
vystupni_promenne = profilyvlcnS(vstupni_promenne)
## Vstupní proměnné:
- `tvar1` - slovník (Dict) s informacemi o tvaru, např.:
   Dict("info" => "PLO", "a" => 20, "b" => 10)
   Dict("info" => "KR", "D" => 30)
   Dict("info" => "TRKR", "D" => 30, "d" => 20)
   Dict("info" => "4HR", "a" => 20)
   Dict("info" => "6HR", "s" => 20)
   Dict("info" => "TR4HR", "a" => 20, "b" => 10, "t" => 4)
- `velicina` - hledaná veličina: (nepovinné, default :S)
   :S - Plocha průřezu [mm²]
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
- `vystupni_promenne` - Struktura (Dict) s rozměry profilu a
  případně i s vypočtenými vlastnostmi. V tomto případě plocha S.
## Příklad:
```julia
dims = profilyvlcnS(Dict("info" => "PLO", "a" => 20, "b" => 10)) # pouze rozměry
println(dims[:S]) # => 200 mm^2
dims = profilyvlcnS(Dict("info" => "KR", "D" => 30)) # pouze rozměry
println(dims[:S]) # => 706.858 mm^2
```
