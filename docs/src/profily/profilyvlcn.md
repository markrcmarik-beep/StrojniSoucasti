## funkce `profilyvlcn.jl`
## soubor `profilyvlcn.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Vyřeší mechanické veličiny pro různé tvary dle zkratky označení.
## Vzor:
(rozmer, text) = profilyvlcn(tvar::Dict, velicina::Symbol; natoceni=0)
## Vstupní proměnné:
- `tvar` – slovník (Dict) s informacemi o tvaru, např.:
   Dict("info" => "PLO", "a" => 20u"mm", "b" => 10u"mm")
   Dict("info" => "KR", "D" => 30u"mm")
   Dict("info" => "TRKR", "D" => 30u"mm", "d" => 20u"mm")
   Dict("info" => "4HR", "a" => 20u"mm")
   Dict("info" => "6HR", "s" => 20u"mm")
   Dict("info" => "TR4HR", "a" => 20u"mm", "b" => 10u"mm", "t" => 4u"mm")
- `velicina` – hledaná veličina: 
   `S` - Plocha průřezu [mm²]
   `J` - Polární (torzní) moment setrvačnosti pro krut [mm^4] - zatím není implementováno
   `Jp` - Polární moment [mm⁴]
   `Jt` - Torzní moment [mm³] (pro kruhové průřezy) - zatím není implementováno
   `Wk` - Průřezový modul v krutu [mm³]
   `Wt` - Torzní průřezový modul [mm³] (pro kruhové průřezy) - zatím není implementováno
   `Ix` - Kvadratický moment [mm⁴]
   `Iy` - Kvadratický moment [mm⁴] - zatím není implementováno
   `Imin` - Kvadratický moment minimální [mm⁴]
   `Imax` - Kvadratický moment maximální [mm⁴] - zatím není implementováno
   `Ixy` - Kvadratický moment součinitele [mm⁴] - zatím není implementováno
   `Wo` - Průřezový modul v ohybu [mm³]
   `Wx` - Průřezový modul v ohybu pro osu x [mm³] - zatím není implementováno
   `Wy` - Průřezový modul v ohybu pro osu y [mm³] - zatím není implementováno
- `natoceni` – úhel natočení [rad], volitelný (parametr pro Ix a Wo) (výchozí hodnota 0) [rad]
## Výstupní proměnné:
- `rozmer` – hodnota veličiny s jednotkami (Unitful) nebo bez jednotek (číslo), pokud není k dispozici
- `text` – vzorec použitý pro výpočet (string) nebo prázdný string, pokud není k dispozic.
## Příklad:
```julia
tvar = Dict("info" => "KR", "D" => 30u"mm") # Definice tvaru kruhové tyče o průměru 30 mm
S, vzorec = profilyvlcn(tvar, :S) # Plocha kruhové tyče vrátí plochu a použitý vzorec
=> S = 706.8583470577034 mm², vzorec = "π*(D/2)²"
```
