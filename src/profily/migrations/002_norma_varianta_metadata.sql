-- Rozšíření identity profilu a metadat veličin.
-- Tabulku profil je nutné přestavět kvůli změně unikátního klíče.
-- writable_schema dovolí migraci i přes starší neplatné pohledy na materiály.
PRAGMA foreign_keys = OFF;
PRAGMA writable_schema = ON;
BEGIN IMMEDIATE;

CREATE TABLE profil_new (
    id INTEGER PRIMARY KEY,
    serie TEXT NOT NULL,
    norma TEXT NOT NULL,
    kod TEXT NOT NULL,
    tloustka REAL NOT NULL DEFAULT 0 CHECK (tloustka >= 0),
    varianta TEXT NOT NULL DEFAULT '',
    nazev TEXT NOT NULL,
    material TEXT NOT NULL DEFAULT '',
    UNIQUE (serie, norma, kod, varianta),
    FOREIGN KEY (serie) REFERENCES typ_profilu(serie)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

INSERT INTO profil_new (id, serie, norma, kod, tloustka, varianta, nazev, material)
SELECT
    id,
    serie,
    norma,
    kod,
    tloustka,
    CASE
        WHEN tloustka = 0 THEN ''
        ELSE 't=' || rtrim(rtrim(CAST(tloustka AS TEXT), '0'), '.')
    END,
    nazev,
    material
FROM profil;

DROP TABLE profil;
ALTER TABLE profil_new RENAME TO profil;

CREATE INDEX idx_profil_lookup
    ON profil (serie, kod, varianta, norma);

CREATE TABLE typ_velicina (
    serie TEXT NOT NULL,
    velicina_id INTEGER NOT NULL,
    nazev TEXT,
    jednotka TEXT,
    popis TEXT,
    PRIMARY KEY (serie, velicina_id),
    CHECK (nazev IS NOT NULL OR jednotka IS NOT NULL OR popis IS NOT NULL),
    FOREIGN KEY (serie) REFERENCES typ_profilu(serie)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (velicina_id) REFERENCES velicina(id)
        ON DELETE CASCADE
);

CREATE INDEX idx_typ_velicina_velicina
    ON typ_velicina (velicina_id);

COMMIT;
PRAGMA writable_schema = OFF;
PRAGMA foreign_keys = ON;
