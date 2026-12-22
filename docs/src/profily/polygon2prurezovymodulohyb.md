## Funkce `polygon2prurezovymodulohyb`

Vypočítá elastický průřezový modul při samostatném ohybovém momentu kolem těžištních os `x` a `y` z bodů polygonu. Zahrnuje deviační kvadratický moment `Ixy`, takže zohlední i průřezy, jejichž osy `x` a `y` nejsou hlavní.

```julia
W = polygon2prurezovymodulohyb(body)
```

`body` může být vektor bodů, `Tuple` bodů, matice `Nx2` nebo kolekce polygonů `(obrys, otvor1, otvor2, ...)`, kde první polygon je obrys a další jsou volitelné otvory. Jednotky `Unitful` se zachovají. Pro `nothing` vrátí funkce `nothing`.

Výsledkem je `NamedTuple`:

- `Wx`, `Wy` — menší z modulů pro tah a tlak při kladném momentu kolem dané osy.
- `Wx_tension`, `Wx_compression` — modul pro největší tahové a tlakové napětí při kladném momentu kolem osy `x`.
- `Wy_tension`, `Wy_compression` — obdobné moduly při kladném momentu kolem osy `y`.

Pro osy, které nejsou hlavními osami průřezu, závisí napětí při čistém momentu kolem osy `x` nebo `y` na obou souřadnicích bodu průřezu. Funkce určí největší a nejmenší hodnotu tohoto lineárního rozložení v obrysových bodech. Obecná rovnice pružného ohybu obsahuje `Ix`, `Iy` a `Ixy`; [poznámky Mississippi State University](https://www.ae.msstate.edu/tupas/SA2/chA13.5_text.html) ji uvádějí pro nesymetrické průřezy. U kladného momentu se názvy `tension` a `compression` řídí znaménkovou konvencí použité rovnice.

Jednotky `Unitful` se zachovají. Pro `nothing` vrátí funkce `nothing`.
