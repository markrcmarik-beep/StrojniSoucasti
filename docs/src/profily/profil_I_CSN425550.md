## funkce `profil_I_CSN425550.jl`
## soubor `profil_I_CSN425550.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Funkce `profil_I_CSN425550(name)` načte z databáze profil I podle normy
ČSN 42 5550 a vrátí strukturu `I_CSN425550`. Pokud označení nemá podporovaný
formát nebo profil v databázi není, vrátí `nothing`.
## Vzor
```julia
profil = StrojniSoucasti.profil_I_CSN425550(name)
```

Funkce není exportovaná, proto se volá přes modul `StrojniSoucasti`.
## Vstupní proměnná
- `name::AbstractString` – označení profilu ve tvaru `I{n}`, například
  `"I100"` nebo `"I 100"`.

Funkce odstraní krajní i vnitřní mezery a převede označení na velká písmena.
Desetinnou velikost lze zapsat s tečkou; například `"I80.0"` se normalizuje
na profil `"I 80"`. Číslo bez předpony `I`, desetinná čárka a jiný tvar
označení nejsou podporovány.
## Výstupní hodnota
Vrací strukturu `I_CSN425550` nebo `nothing`. Struktura obsahuje:
### Identifikace a rozměry
| Pole | Typ | Význam |
| --- | --- | --- |
| `name` | `String` | Normalizované označení, například `"I 100"` |
| `serie` | `String` | Série profilu, vždy `"I"` |
| `standard` | `String` | Kód normy `"ČSN425550"` |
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
| `m` | `Union{Float64,Nothing}` | Hmotnost v kg/m |
| `S` | `Union{Float64,Nothing}` | Plocha průřezu v mm² |
| `Ix`, `Iy`, `Ixy`, `Imin`, `Imax` | `Union{Float64,Nothing}` | Kvadratické momenty v mm⁴ |
| `Wx`, `Wy`, `Wk` | `Union{Float64,Nothing}` | Průřezové moduly v mm³ |
| `ix`, `iy`, `sx` | `Union{Float64,Nothing}` | Délkové veličiny v mm |
| `Sx` | `Union{Float64,Nothing}` | Statický moment průřezu v mm³ |
| `Jp`, `Jt`, `J` | `Union{Float64,Nothing}` | Polární nebo torzní momenty v mm⁴ |
| `T` | `Union{Vector{Float64},Nothing}` | Souřadnice těžiště `(x, y)` v mm |

Rozměrová pole `h`, `b`, `t1`, `t2`, `R`, `R1` a `sp` mají výchozí hodnotu
`0.0`, pokud pro profil v databázi chybí. Ostatní číselné vlastnosti mohou mít
hodnotu `nothing`, pokud nejsou v databázi dostupné. Kromě `material` mají
vlastnosti odpovídající pole `_unit` a `_info`; také `material` má pole
`material_info`.

`Ixy` se při chybějící hodnotě nastaví na `0.0`. Pokud databáze neobsahuje
`Imin` nebo `Imax`, funkce je dopočítá z `Ix`, `Iy` a `Ixy`, jsou-li dostupné.
`Sx` převezme z databáze nebo jej odvodí z `Ix` a kladného `sx`.
## Příklady
```julia
using StrojniSoucasti

profil = StrojniSoucasti.profil_I_CSN425550("I 100")
profil.name # "I 100"
profil.h    # 100.0
profil.b    # 50.0

profil = StrojniSoucasti.profil_I_CSN425550(" i 80.0 ")
profil.name # "I 80"
profil.Imin # 62900.0, dopočítaná hodnota
profil.Imax # 778000.0, dopočítaná hodnota
profil.Sx   # 11400.0

nenalezen = StrojniSoucasti.profil_I_CSN425550("I999")
nenalezen === nothing # true
```
