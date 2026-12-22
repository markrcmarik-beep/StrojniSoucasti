## funkce `profilyIxy4natoceni.jl`
## soubor `profilyIxy4natoceni.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Výpočet deviačního kvadratického momentu `Ixy` pro dané natočení souřadnicového systému z momentů `Ix`, `Iy` a deviačního momentu `Ixy` v základní poloze. Výpočetní vzorec a jeho textový zápis se načítají ze souboru `profilyvlcn.toml`.
## Vzor:
(Ixy_hod, Ixy_vzorec) = profilyIxy4natoceni(Ix, Iy, Ixy, natoceni, text)
## Vstupní proměnné:
- `Ix` - kvadratický moment průřezu vůči ose x [mm⁴]
- `Iy` - kvadratický moment průřezu vůči ose y [mm⁴]
- `Ixy` - deviační kvadratický moment průřezu [mm⁴]
- `natoceni` - úhel natočení souřadnicového systému [rad] (nepovinné, výchozí hodnota 0)
- `text` - volba, zda se spolu s hodnotou vrátí i použitý vzorec (nepovinné, výchozí hodnota `false`)

Úhel `natoceni` se normalizuje do rozsahu `[0, 2π)`. Všechny hodnoty `Ix`, `Iy` a `Ixy` jsou povinné.
## Výstupní proměnné:
- při `text == false`: `Ixy_hod` - deviační kvadratický moment pro dané natočení [mm⁴]
- při `text == true`: dvojice `(Ixy_hod, Ixy_vzorec)`
   - `Ixy_hod` - deviační kvadratický moment pro dané natočení [mm⁴]
   - `Ixy_vzorec` - použitý vzorec jako řetězec
## Příklad:
```julia
Ix = 1000.0
Iy = 500.0
Ixy = 200.0

Ixy_45 = profilyIxy4natoceni(Ix, Iy, Ixy, pi/4)
Ixy_45, vzorec = profilyIxy4natoceni(Ix, Iy, Ixy, pi/4, true)
```
