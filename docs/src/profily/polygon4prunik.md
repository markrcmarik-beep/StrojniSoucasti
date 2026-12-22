`polygon4prunik(body)` ověřuje, že jeden polygon nebo kolekce polygonů tvoří
jednoduché uzavřené obrazce bez průsečíků jejich hran. Sdílené vrcholy
sousedních hran jsou povolené; dotyk nebo křížení nesousedních hran, stejně
jako dotyk hran různých polygonů, vrací `false`. Vnořené obrazce jsou povolené.
Neplatný vstup vrací `false`.
