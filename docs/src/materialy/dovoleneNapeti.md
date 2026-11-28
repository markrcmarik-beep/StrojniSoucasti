## funkce `dovoleneNapeti` 
## soubor `dovoleneNapeti.jl`
###############################################################
## Popis funkce:
Vrátí dovolené napětí materiálu podle jedné z veličin v daném pořadí
(`Re`, `Rm`, `Rp0.1`, `Rp0.2`) , druhu namáhání `N`, způsobu zatížení `Z`.
## Vzor:
```julia
sigma = dovoleneNapeti(N, Z; druh, mez, mat)
```
## Vstupní proměnné:
- `N`- druh namáhání jako řetězec (např. `"tah"`, `"tlak"`, `"střih"`,
  `"ohyb"`, `"krut"`, kombinace jako `"tah-střih"`).
- `Z`- způsob zatížení jako řetězec (např. `"statický"`, `"pulzní"`,
  `"dynamický"`, `"rázový"`, kombinace jako `"statický-dynamický"`).
- `druh` - druh materiálu dle tabulky (`"ocel"`, `"litina"`, `"kov"`, `"plast"`, `"pryž"`, `"dřevo"`)
- `mez`- Zapsat: `Re=...`, `Rm=...`, `Rp0.1=...`, `Rp0.2=...` mez bez jednotky (např. `250`), pokud je bez jednotky, jednotka MPa se doplní. Mez s jednotkou (např. `250u"MPa"`) Nepovinné pokud je zadáno `mat`.
    `Re`- mez kluzu
    `Rm`- mez pevnosti
    `Rp0.1`- mez kluzu při 0,1% deformaci
    `Rp0.2`- mez kluzu při 0,2% deformaci
    `Re_min`- mez kluzu
    `Rm_min` - mez pevnosti
    `Rm_tah` - mez pevnosti při tahu
    `Rm_tlak` - mez pevnosti při tlaku
    `tau_lim` - mezní smykové napětí
- `mat`- výstup z funkce `materialy(...)`. Zapsat: `mat=...`. Pokud není zadáno `mez`, použije se `mat`. Nepovinné pokud je zadáno pomocí `mez`.
## Výstupní proměnné:
- `sigma` - dovolené napětí s jednotkou [`MPa`].
## Bezpečnostní faktor:
Samostatná funkce `gammaM(Z, N)` vrátí faktor γM pro způsob zatížení a druh
namáhání. Argumenty lze zadat i v opačném pořadí: `gammaM(N, Z)`.
## Příklad:
```julia
dovoleneNapeti(250u"MPa", "tah", "statický")
```
vrátí dovolené napětí pro materiál s mezí kluzu 250 MPa při statickém tahu
```julia
=> 192.3076923076923 MPa
```
```julia
dovoleneNapeti(250u"MPa", "střih", "dynamický")
```
vrátí dovolené napětí pro materiál s mezí kluzu 250 MPa při dynamickém střihu
```julia
=> 57.73502691896258 MPa
```
