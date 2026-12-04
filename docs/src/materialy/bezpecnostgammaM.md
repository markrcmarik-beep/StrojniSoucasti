## funkce `bezpecnostgammaM`
## soubor `bezpecnostgammaM.jl`
###############################################################
## Popis funkce:
Vrátí bezpečnostní faktor γM pro zadaný způsob zatížení a druh namáhání.
Podporuje jednoduché i kombinované zatížení a namáhání.
## Vzor:
```julia
gamma = bezpecnostgammaM(Z, N)
```
## Vstupní proměnné:
- `Z` - způsob zatížení, například `"statický"`, `"pulzní"` nebo jejich
  kombinace `"statický-dynamický"`.
- `N` - druh namáhání, například `"tah"`, `"střih"` nebo jejich kombinace
  `"tah-střih"`.

Argumenty lze zadat také v opačném pořadí: `bezpecnostgammaM(N, Z)`. U kombinovaného
namáhání lze zadat jednoduché zatížení; například `bezpecnostgammaM("statický",
"tah-střih")` použije kombinaci `"statický-statický"`.
## Výstupní proměnné:
- `gamma` - bezrozměrný bezpečnostní faktor γM.

Pokud kombinace zatížení a namáhání není podporována, funkce vyvolá chybu.
## Příklad:
```julia
using StrojniSoucasti

bezpecnostgammaM("statický", "tah")
# => 1.3

bezpecnostgammaM("statický", "tah-střih")
# => 1.73
```
