# Editor databáze profilů

Lokální PHP webový editor souboru `src/profily/profily.db`. Nepotřebuje Composer
ani další knihovny; PHP musí mít rozšíření `pdo_sqlite`.

## Spuštění

Z kořene balíčku `StrojniSoucasti` spusť:

```sh
php -S 127.0.0.1:8080 -t tools/profily-editor
```

Otevři <http://127.0.0.1:8080>. Server nech navázaný pouze na `127.0.0.1`.
Editor odmítá požadavky z jiných adres.

## Co lze upravovat

- typy profilů a jejich série,
- profily, normy, varianty, materiály a číselné hodnoty,
- výchozí definice veličin,
- přepsání názvu, jednotky a popisu veličiny pro vybranou sérii.

Každý zápis nejdřív vytvoří konzistentní SQLite kopii pomocí `VACUUM INTO` do
složky `.profily-editor-backups/` v kořeni balíčku. Zálohy jsou mimo webový
kořen aplikace, ignorují se v Gitu a změny databáze se provádějí s aktivními
cizími klíči a v transakci.

## Požadavky a omezení

- PHP 8.1 nebo novější s `pdo_sqlite`.
- Editor je určen pro tuto strukturu databáze a pro lokální použití.
- Před otevřením editoru ukonči jiné zapisující programy pracující s databází.
