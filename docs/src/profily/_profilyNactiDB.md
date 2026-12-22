## Funkce `_profilyNactiDB`
## Soubor `_profilyNactiDB.jl`

Načte profil z databáze `profily.db` podle série a kódu. Volitelný parametr
`tloustka` vybírá konkrétní variantu profilu, například u profilů TR4HR.

Vrací `Dict{String,Any}` s označením, dostupnými materiály, hodnotami veličin
a jejich jednotkami a popisy. Pokud profil v databázi není, vrací `nothing`.
