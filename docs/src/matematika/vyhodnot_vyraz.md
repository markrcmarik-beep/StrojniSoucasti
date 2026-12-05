## funkce `vyhodnot_vyraz`
## soubor `vyhodnot_vyraz.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Funkce vyhodnot_vyraz vyhodnotí matematický výraz a vrátí jeho číselnou hodnotu.
## Vzor:
```julia
vysledek = vyhodnot_vyraz(vyraz_str, data)
```
## Vstupní proměnné:
- `vyraz_str::String` – řetězec obsahující matematický výraz. [např. `"a + b * c"`]
- `data::AbstractDict` – slovník s hodnotami proměnných výrazu; klíče mohou být symboly nebo řetězce. [např. `Dict(:a => 10, :b => 5)` nebo `Dict("a" => 10, "b" => 5)`]
## Výstupní proměnné:
- `vysledek::Number` – výsledek vyhodnocení matematického výrazu.
## Příklad:
```julia
using StrojniSoucasti
data = Dict(:a => 10, :b => 5, :c => 2.0)
A1 = StrojniSoucasti.vyhodnot_vyraz("a + b * c", data)
```

```julia
using StrojniSoucasti
data = Dict(:x => 3.0, :y => 4.0, :z => 5.0, :pi => Base.pi)
  expr = "sqrt(x^2 + y^2) / z"
  A01 =StrojniSoucasti.vyhodnot_vyraz(expr, data) == 1.0
  expr2 = "sin(pi/2) + cos(0) - abs(-10)"
  A02 = StrojniSoucasti.vyhodnot_vyraz(expr2, data) ≈ (1.0 + 1.0 - 10.0)
```
