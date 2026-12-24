## funkce `profil_I_CSN425550.jl`
## soubor `profil_I_CSN425550.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Funkce `profil_IPE_CSN425553(name)` načte z databáze profil IPE podle normy
ČSN 42 5553 a vrátí strukturu `IPE_CSN425553`. Pokud označení nemá podporovaný
formát nebo profil v databázi není, vrátí `nothing`.
## Vzor
```julia
profil = StrojniSoucasti.profil_IPE_CSN425553(name)
```

Funkce není exportovaná, proto se volá přes modul `StrojniSoucasti`.
## Vstupní proměnná
- `name::AbstractString` – označení profilu ve tvaru `IPE{n}`, například
  `"IPE100"` nebo `"IPE 100"`.

Funkce odstraní krajní i vnitřní mezery a převede označení na velká písmena.
Desetinnou velikost lze zapsat s tečkou; například `"ipe100.0"` se normalizuje
na profil `"IPE 100"`. Číslo bez předpony `IPE`, desetinná čárka a jiný tvar
označení nejsou podporovány.
## Výstupní hodnota
Vrací strukturu `IPE_CSN425553` nebo `nothing`. Struktura obsahuje:
### Identifikace a rozměry
| Pole | Typ | Význam |
| --- | --- | --- |
| `name` | `String` | Normalizované označení, například `"IPE 100"` |
| `serie` | `String` | Série profilu, vždy `"IPE"` |
| `standard` | `String` | Kód normy `"ČSN425553"` |
| `standard_info` | `String` | Textová hodnota `norma - textova hodnota` |
| `zkratka` | `String` | Zkratka normy `ČSN` |
| `zkratka_info` | `String` | Textová hodnota `zkratka pro rychlejší hledání v tabulce` |
| `h` | `Float64` | Výška profilu v mm |
| `b` | `Float64` | Šířka pásnice v mm |
| `t1` | `Float64` | Tloušťka stojiny v mm |
| `t2` | `Float64` | Střední tloušťka pásnice v mm |
| `R` | `Float64` | Poloměr zaoblení výškové spojnice v mm |
| `R1` | `Float64` | Poloměr zaoblení vnitřní šířky pásnice v mm |
| `sp` | `Float64` | Sklon příruby v procentech |
### Materiály a vlastnosti průřezu
| Pole | Typ | Jednotka / význam |
| --- | --- | --- |
| `material` | `Vector{String}` | Dostupné materiály profilu |
| `m` | `Float64` | Hmotnost v kg/m |
| `S` | `Float64` | Plocha průřezu v mm² |
| `Ix`, `Iy`, `Ixy`, `Imin`, `Imax` | `Float64` | Kvadratické momenty v mm⁴ |
| `Wx`, `Wy` | `Float64` | Průřezové moduly v mm³ |
| `ix`, `iy`, `sx` | `Float64` | Délkové veličiny v mm |
| `Sx` | `Float64` | Statický moment průřezu v mm³ |
| `T` | `Union{Vector{Float64},Nothing}` | Souřadnice těžiště `(x, y)` v mm |

Pole `h`, `b`, `t1`, `t2`, `R`, `R1` a `sp` mají výchozí hodnotu `0.0`, pokud
pro profil v databázi chybí. Ostatní číselné vlastnosti vrací funkce jako
`Float64`; chybějící hodnoty nahrazuje nulou. `T` je vektor souřadnic těžiště,
nebo `nothing`, pokud databáze souřadnice neobsahuje. Vlastnosti mají
odpovídající pole `_unit` a `_info`; také `material` má pole `material_info`.

Protože IPE profil je souměrný, `Ixy` se nastavuje na `0.0`. `Imin` a `Imax`
se určí jako menší a větší z `Ix` a `Iy`. `Sx` se převezme z databáze, nebo se
dopočítá z `Ix / sx`, pokud je `sx` kladné; jinak je `Sx` `0.0`.
## Příklady
```julia
using StrojniSoucasti

profil = StrojniSoucasti.profil_IPE_CSN425553("IPE 100")
profil.name # "IPE 100"
profil.h    # 100.0
profil.b    # 55.0
profil.t1   # 4.1
profil.t2   # 5.7

profil = StrojniSoucasti.profil_IPE_CSN425553("ipe80.0")
profil.name # "IPE 80"
profil.Sx   # 11600.0
profil.sx   # 69.0

nenalezen = StrojniSoucasti.profil_IPE_CSN425553("IPE999")
nenalezen === nothing # true
```
