## Funkce `polygon2T`

Vypočítá souřadnice těžiště polygonálního průřezu z jeho obrysových bodů. U průřezu s otvory se použije plocha obrysu po odečtení ploch otvorů.

```julia
T = polygon2T(body)
```

### Vstup

`body` může být:

- polygon jako vektor bodů `(x, y)` nebo `[x, y]`,
- matice bodů `Nx2`,
- pojmenovaná struktura `(obrys=..., otvory=...)`.

`otvory` může obsahovat jeden polygon, matici `Nx2`, nebo kolekci polygonů. Pořadí vrcholů může být po směru i proti směru hodinových ručiček. Souřadnice mohou používat jednotky `Unitful`.

### Výstup

Vrací dvojici `(x, y)` se souřadnicemi těžiště. Jednotky odpovídají vstupním souřadnicím. Pro `nothing` vrací `nothing`; degenerovaný polygon nebo průřez s nulovou či zápornou výslednou plochou vyvolá `ArgumentError`.

### Příklady

```julia
body = [(0, 0), (4, 0), (4, 3), (0, 3)]
T = polygon2T(body) # (2.0, 1.5)

body_s_otvorem = (
    obrys = [(0, 0), (10, 0), (10, 10), (0, 10)],
    otvory = [[(7, 4), (9, 4), (9, 6), (7, 6)]],
)
T = polygon2T(body_s_otvorem) # (4.875, 5.0)
```
