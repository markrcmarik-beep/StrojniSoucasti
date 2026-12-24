# StrojniSoucasti

`StrojniSoucasti` je balíček v jazyce Julia pro technické výpočty ve strojírenství.
Zaměřuje se hlavně na:

- výpočty namáhání strojních součástí (tah, tlak, krut, střih, ohyb, kombinované namáhání),
- práci s materiály a dovolenými napětími,
- práci s profily,
- pomocné funkce pro ukládání výstupů a závity.

## Instalace

Balíček lze nainstalovat přes správce balíčků Julia:

```julia
using Pkg
Pkg.add(url="https://github.com/markrcmarik-beep/StrojniSoucasti")
```

## Rychlý start

```julia
using StrojniSoucasti
```

## Dokumentace

Doplňující dokumentace je ve složce `docs/`.

## Editor databáze profilů

Lokální webový editor databáze `profily.db` je ve složce
[`tools/profily-editor`](tools/profily-editor/README.md). Vyžaduje PHP 8.1+
s rozšířením `pdo_sqlite`.

## Kompatibilita

- Julia `1.13`

## Licence

Projekt je licencován pod licencí MIT. Podrobnosti viz soubor [LICENSE](LICENSE).
