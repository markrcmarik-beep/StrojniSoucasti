## funkce `hrana.jl`
## soubor `hrana.jl`
## Funkce Julia v1.13
###############################################################
## Popis funkce:
Funkce řeší sražené, zaoblené hrany strojních součástí. Vrací plochu vnitřní nebo vnější dle tvaru stažení, zaoblení. Pro zaoblení vrací délku stěny do špičky (k hraně vznikající bez zaoblení). Pro sražení rovnostranné možné nahrazující zaoblení.
## Vzor:
vystupni_promenne = hrana(rozmer::String, uhel::Real=pi/2, smer::String="out")
## Vstupní proměnné:
- rozmer - Textová hodnota rozměru. `::String` Např: "2x2", "3x45deg", "R5"
- uhel - Vstupní hodnota úhlu hrany. `::Real` [rad] Např: pi/2, pi/3, pi/4, 90deg, 60deg, pi/2rad, ...
- smer - Směr měření plochy. `::String`
    "in" Vnitřním plocha (uvnitř srážení, zaoblení)
    "out" Vnější plocha 
## Výstupní proměnné:
- hodn - Hodnota plochy alternativních rozměrů ::Dict{Symbol, Any}
    :info - Informace o typu hrany (sražení, zaoblení). `::String`
    :rozmer - Zadaný rozměr. `::String`
    :x1 - Rozměr 1 (např: délka sražení, poloměr zaoblení). [mm] `::Real`
    :x2 - Rozměr 2 (např: délka sražení, poloměr zaoblení). [mm] `::Real`
    :uhel - Zadaný úhel hrany. [rad] `::Real`
    :smer - Zadaný směr měření plochy ("in", "out"). `::String`
    :S - Hledaná plocha. [mm2] `::Real`
    :S_str - Vzorec pro výpočet plochy jako řetězec. `::String`
    :o - Délka zaoblení (obvod části kruhu). [mm] `::Real`
    :o_str - Vzorec pro výpočet délky zaoblení jako řetězec. `::String`
## Příklad:
```julia
A1 = hrana("2x2", π/2, "out")
```
