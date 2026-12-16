# Changelog

Přehled změn balíčku `StrojniSoucasti` podle verzí zaznamenaných v historii `Project.toml`. Změny mezi vydáními jsou shrnuté podle historie repozitáře.

## [nové] - 2026-__-__

### Přidáno

### Upraveno
- nápověda pro `dovoleneNapeti, _materialyNactiDB`
- funkce `dovoleneNapeti` nyní podporuje vstup Re, Rm, Rp0.1, Rp0.2 s jednotkou i bez jednotky (MPa se doplní automaticky)
    Načítá vzorce pro dovolené napětí z databáze materiálů podle zadaného druhu (tabulky) materiálu a způsobu namáhání z databáze v souboru .toml.
- funkce `gammaM` přejmenována na `bezpecnostgammaM`.
- funkce `bezpecnostgammaM` nyní podporuje kombinované zatížení a namáhání.
- funkce `profilytvar` nyní podporuje výpočet profilů volných tvarů ("PLO", "OBD", "4HR", "KR", "TRKR", "6HR", "TR4HR").
- funkce `profilytvar` nyní podporuje výpočet profilů tabulkových tvarů ("TR4HR", "I", "IPE") nutno ještě opravit.
- přidán soubor profilyvlcn.toml s daty (vzorci výpočtu) profilů volných tvarů. Pro funkce `profilyvlcnS.jl`, `profilyvlcnJ.jl`, `profilyvlcnJ.jl`, `profilyvlcnS.jl`, `profilyvlcneo.jl`, `profilyvlcnWk.jl`, `profilyvlcnWo.jl`.

## [0.1.25] - 2026-11-06

### Přidáno
- Nápověda a dokumentace k načítání databáze materiálů a k datům podle norem DIN, EN, ISO a ČSN.
- Soubor nápovědy balíčku `StrojniSoucasti.md`
### Upraveno
- Drobné opravy kompaktního zápisu a načítání databáze materiálů.
- Odstraněno verzování používaných balíčků.

## [0.1.24] - 2026-10-27

### Upraveno
- Zkrácena a zpřehledněna dokumentace funkce `materialy()`.
- Pokračovalo uspořádání dat materiálů, zejména ocelí a litin.

## [0.1.23] - 2026-08-30

### Přidáno
- Rozšířena databáze ocelí podle ČSN a implementace pro načítání těchto materiálů.

## [0.1.22] - 2026-08-02

### Upraveno
- Odstraněny starší, nepoužívané implementace profilů.
- Rozšířena práce s normalizovanými profily a jejich tvary.

## [0.1.18–0.1.21]

Tyto verze nejsou v dostupné historii repozitáře samostatně zaznamenané. Mezi verzemi 0.1.17 a 0.1.22 pokračoval vývoj profilů a jejich geometrie.

## [0.1.17] - 2026-06-08

### Přidáno
- Rozšíření výpočtů profilů a jejich geometrických charakteristik.
- Podpora normovaných profilů a generování jejich obrysových bodů.

## [0.1.16] - 2026-05-28

### Přidáno
- Další rozšíření výpočtů a práce s profily.

## [0.1.15] - 2026-04-09

### Přidáno
- Výpočty profilů I a související geometrické funkce.
### Upraveno
- Úpravy práce s profily a jejich vnitřními výpočty.

## [0.1.14] - 2026-03-31

### Přidáno
- Funkce `hridel()` pro výpočty hřídele.
- Rozšíření funkcí pro výpočet namáhání, materiálů a tolerancí.
- Další práce s profily.

## [0.1.13] - 2026-03-17

### Přidáno
- Základ funkce `tolerance()` pro práci s tolerancemi.
- Podpora jednotek ve výpočtech.
- Přiřazování materiálů a dovolených napětí do výpočtů namáhání.

## [0.1.12] - 2026-03-07

### Přidáno
- Rozšíření výpočtů namáhání a podpory materiálů včetně dovolených napětí.
- Výpočty ohybu a torzní charakteristiky profilů TR.
- README a licence projektu.

## [0.1.11] - 2026-02-09

### Přidáno
- Rozšíření databáze materiálů a souvisejících funkcí.

## [0.1.10] - 2026-02-05

### Upraveno
- Pokračující rozšiřování výpočtů a databáze materiálů.

## [0.1.9] - 2026-01-25

### Upraveno
- Opravy a rozšíření funkcí pro práci s materiály a výpočty namáhání.

## [0.1.8] - 2026-01-17

### Upraveno
- Úprava závislostí a oddělení balíčku od závislosti na `SpravaSouboru`.

## [0.1.7] - 2026-01-11

### Přidáno
- Základní výpočty kombinovaného namáhání.
- Rozvoj funkcí pro práci s materiály.

## [0.1.6] - 2026-01-04

### Upraveno
- Aktualizace projektové konfigurace a závislostí.

## [0.1.5] - 2026-01-03

### Upraveno
- Průběžné opravy a úpravy základních výpočtových funkcí.

## [0.1.4] - 2026-01-03

### Upraveno
- Úpravy základní struktury balíčku a počátečních funkcí.

## [0.1.3] - 2026-01-01

### Přidáno
- První zaznamenaná verze balíčku s počáteční sadou technických výpočtů.
