-- Jednorazová migrace profily.db: pevný CHECK pro serie nahradí katalogem.
-- Schéma profil se upraví přímo, protože DB obsahuje starší neplatné pohledy
-- nad tabulkami materiálů, které SQLite při DROP/RENAME tabulky znovu validuje.
PRAGMA foreign_keys = OFF;
BEGIN IMMEDIATE;

CREATE TABLE typ_profilu (
    serie TEXT PRIMARY KEY,
    nazev TEXT NOT NULL CHECK (length(trim(nazev)) > 0)
);

INSERT INTO typ_profilu (serie, nazev) VALUES
    ('I', 'I profil'),
    ('IPE', 'IPE profil'),
    ('TR4HR', 'Uzavřený profil TR4HR');

PRAGMA writable_schema = ON;
UPDATE sqlite_master
SET sql = replace(
    sql,
    'serie TEXT NOT NULL CHECK (serie IN (''I'', ''IPE'', ''TR4HR''))',
    'serie TEXT NOT NULL REFERENCES typ_profilu(serie) ON UPDATE CASCADE ON DELETE RESTRICT'
)
WHERE type = 'table' AND name = 'profil';
PRAGMA writable_schema = OFF;

COMMIT;
PRAGMA foreign_keys = ON;
