`polygon4test(body, rozmer=2)` ověří, zda `body` obsahuje jeden polygon nebo
neprázdnou kolekci polygonů. Polygon je vektor nebo tuple alespoň tří bodů;
každý bod musí mít přesně `rozmer` číselných souřadnic. Podporována je také
matice bodů s `rozmer` sloupci. Funkce vrací `true` pro platnou strukturu a
`false` jinak.
