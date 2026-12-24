## funkce `profil_TR4HR_CSN425720.jl`
## soubor `profil_TR4HR_CSN425720.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Funkce `profil_TR4HR_CSN425720(name)` načte z databáze profil TR4HR podle
ČSN 42 5720 a vrátí strukturu `TR4HR_CSN425720`. Pokud označení nemá
podporovaný formát nebo profil v databázi není, vrátí `nothing`.
## Vzor
```julia
profil = StrojniSoucasti.profil_TR4HR_CSN425720(name)
```
Funkce není exportovaná, proto se volá přes modul `StrojniSoucasti`.
## Vstupní proměnné
- `name::AbstractString` – označení profilu v jednom z formátů:
  - `TR4HR{a}x{b}x{t}`, například `"TR4HR 20x20x2"` nebo
    `"TR4HR 30x20x3"`;
  - `TR4HR{a}x{t}` pro čtvercový profil, například `"TR4HR20x2"`.

Před hledáním funkce odstraní mezery a převede označení na velká písmena.
Desetinná čísla zapisuj s tečkou, například `"TR4HR 15x10x1.5"`.
Rozměry `a` a `b` zachovávají pořadí ze vstupu.
## Výstupní hodnota
Vrací strukturu `TR4HR_CSN425720` nebo `nothing`. Struktura obsahuje:

| Pole | Typ | Význam |
| --- | --- | --- |
| `name` | `String` | Normalizované označení profilu |
| `series` | `String` | Série profilu, vždy `"TR4HR"` |
| `standard` | `String` | Kód normy `"ČSN425720"` |
| `standard_info` | `String` | Textová hodnota `norma - textova hodnota` |
| `zkratka` | `String` | Zkratka normy ČSN |
| `zkratka_info` | `String` | Textová hodnota `zkratka pro rychlejší hledání v tabulce` |
| `a`, `b` | `Float64` | Vnější rozměry v mm |
| `t` | `Float64` | Tloušťka stěny v mm |
| `R` | `Float64` | Poloměr zaoblení v mm |
| `material` | `Vector{String}` | Dostupné materiály profilu |
| `Ixy`, `Imin`, `Imax` | `Float64` | Hodnoty nastavené na `0.0` |

Pole `a`, `b`, `t` a `R` mají také pole s jednotkou a popisem (`a_unit`,
`a_info`, atd.). Jejich jednotka je `"mm"`. Pole `Ixy`, `Imin` a `Imax` mají
odpovídající pole `_unit` s hodnotou `"mm^4"` a pole `_info` s popisem.

Poloměr `R` se převezme z databáze, pokud je dostupný. Pokud chybí, ale
databáze obsahuje hmotnost, funkce jej odhadne z hmotnosti. Pokud chybí obojí,
použije `min(t + t/3, 8.0)`.
## Příklady
```julia
using StrojniSoucasti

profil = StrojniSoucasti.profil_TR4HR_CSN425720("TR4HR 20x20x2")
profil.name  # "TR4HR 20x2"
profil.a     # 20.0
profil.b     # 20.0
profil.t     # 2.0
profil.R     # poloměr v mm

profil = StrojniSoucasti.profil_TR4HR_CSN425720("tr4hr 30x20x3")
profil.a     # 30.0
profil.b     # 20.0

nenalezen = StrojniSoucasti.profil_TR4HR_CSN425720("TR4HR 999x999x9")
nenalezen === nothing # true
```
