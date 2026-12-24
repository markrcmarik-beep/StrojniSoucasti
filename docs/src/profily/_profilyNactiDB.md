## Funkce `_profilyNactiDB`
## Soubor `_profilyNactiDB.jl`

Načte profil z databáze `profily.db` podle série a kódu. Volitelný parametr
`norma` rozlišuje profily se stejnou sérií a kódem pod různými normami. Bez něj
musí hledání vrátit nejvýše jeden profil; při nejednoznačnosti funkce vyhodí
`ArgumentError`.

Varianty profilu se identifikují textovým klíčem `varianta`. Zápis tvoří
rozměry ve formátu `název=hodnota`, oddělené `|`, například `b=50|t=3`.
Rozměry zapisuj v abecedním pořadí názvů a bez mezer.
Stávající parametr `tloustka` zůstává podporovaný a převádí se na klíč `t=...`.
Parametry `varianta` a `tloustka` nelze kombinovat.

Vrací `Dict{String,Any}` s označením, dostupnými materiály, hodnotami veličin
a jejich jednotkami a popisy. Pokud profil v databázi není, vrací `nothing`.

Série jsou evidované v tabulce `typ_profilu`; `profil.serie` na ni odkazuje
cizím klíčem. Novou sérii je proto možné přidat vložením jejího kódu a názvu
do `typ_profilu`, bez změny omezení tabulky `profil`. Vlastní rozměry a další
číselné veličiny se ukládají do `velicina` a `profil_velicina`.
Popisy a jednotky v `velicina` jsou výchozí. Tabulka `typ_velicina` může
přepsat název, jednotku nebo popis pro konkrétní sérii; loader vrací tyto
údaje v klíčích `<kod>_name`, `<kod>_unit` a `<kod>_info`. Nevyplněné pole se
přebírá z výchozí definice.

Při zápisu do databáze zapni na zapisovacím připojení také
`PRAGMA foreign_keys = ON`.
