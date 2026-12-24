<?php
declare(strict_types=1);

session_start();

$remoteAddress = $_SERVER['REMOTE_ADDR'] ?? '';
if (!in_array($remoteAddress, ['127.0.0.1', '::1'], true)) {
    http_response_code(403);
    exit('Editor je dostupný pouze z tohoto počítače.');
}

$projectRoot = dirname(__DIR__, 2);
$databasePath = $projectRoot . '/src/profily/profily.db';
$backupDirectory = $projectRoot . '/.profily-editor-backups';

if (!is_file($databasePath)) {
    http_response_code(500);
    exit('Databáze profily.db nebyla nalezena.');
}

try {
    $pdo = new PDO('sqlite:' . $databasePath, null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_TIMEOUT => 5,
    ]);
    $pdo->exec('PRAGMA foreign_keys = ON');
    $pdo->exec('PRAGMA busy_timeout = 5000');
} catch (Throwable $exception) {
    http_response_code(500);
    exit('Databázi se nepodařilo otevřít: ' . htmlspecialchars($exception->getMessage(), ENT_QUOTES, 'UTF-8'));
}

if (!isset($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

function h(mixed $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function redirectTo(string $location): never
{
    header('Location: ' . $location);
    exit;
}

function requiredPost(string $key, string $label): string
{
    $value = trim((string)($_POST[$key] ?? ''));
    if ($value === '') {
        throw new RuntimeException("Pole „$label“ nesmí být prázdné.");
    }
    return $value;
}

function makeBackup(PDO $pdo, string $directory): string
{
    if (!is_dir($directory) && !mkdir($directory, 0770, true) && !is_dir($directory)) {
        throw new RuntimeException('Nepodařilo se vytvořit složku pro zálohy.');
    }

    $filename = 'profily-' . date('Ymd-His') . '-' . bin2hex(random_bytes(3)) . '.sqlite';
    $path = $directory . DIRECTORY_SEPARATOR . $filename;
    $pdo->exec('VACUUM INTO ' . $pdo->quote($path));
    return $filename;
}

function writeWithBackup(PDO $pdo, string $backupDirectory, callable $operation): mixed
{
    $backup = makeBackup($pdo, $backupDirectory);
    $pdo->beginTransaction();
    try {
        $result = $operation($pdo);
        $pdo->commit();
        return [$result, $backup];
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $exception;
    }
}

function canonicalThicknessVariant(float $thickness): string
{
    if (!is_finite($thickness) || $thickness < 0) {
        throw new RuntimeException('Tloušťka musí být konečné nezáporné číslo.');
    }
    if ($thickness == 0.0) {
        return '';
    }

    $number = json_encode($thickness, JSON_PRESERVE_ZERO_FRACTION);
    if ($number === false) {
        throw new RuntimeException('Tloušťku se nepodařilo převést na text.');
    }
    if (str_ends_with($number, '.0')) {
        $number = substr($number, 0, -2);
    }
    return 't=' . $number;
}

function postValue(array $posted, string $key, mixed $fallback = ''): string
{
    if (array_key_exists($key, $posted) && !is_array($posted[$key])) {
        return (string)$posted[$key];
    }
    return (string)$fallback;
}

function checkedNumber(string $raw, string $label): float
{
    if (!is_numeric($raw)) {
        throw new RuntimeException("Hodnota „$label“ musí být číslo.");
    }
    $value = (float)$raw;
    if (!is_finite($value)) {
        throw new RuntimeException("Hodnota „$label“ musí být konečné číslo.");
    }
    return $value;
}

$posted = [];
$error = null;
$tab = (string)($_GET['tab'] ?? 'profily');
if (!in_array($tab, ['profily', 'typy', 'veliciny'], true)) {
    $tab = 'profily';
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $posted = $_POST;
    $tab = (string)($_POST['tab'] ?? 'profily');
    if (!in_array($tab, ['profily', 'typy', 'veliciny'], true)) {
        $tab = 'profily';
    }

    try {
        $token = (string)($_POST['csrf_token'] ?? '');
        if (!hash_equals((string)$_SESSION['csrf_token'], $token)) {
            throw new RuntimeException('Platnost formuláře vypršela. Obnov stránku a zkus to znovu.');
        }

        $action = (string)($_POST['action'] ?? '');
        if ($action === 'save-type') {
            $oldSerie = trim((string)($_POST['old_serie'] ?? ''));
            $serie = strtoupper(requiredPost('serie', 'Série'));
            $name = requiredPost('type_name', 'Název typu');
            if (!preg_match('/^[A-Z0-9_-]+$/', $serie)) {
                throw new RuntimeException('Série může obsahovat pouze písmena A–Z, číslice, podtržítko a pomlčku.');
            }
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($oldSerie, $serie, $name): void {
                if ($oldSerie === '') {
                    $statement = $db->prepare('INSERT INTO typ_profilu (serie, nazev) VALUES (?, ?)');
                    $statement->execute([$serie, $name]);
                } else {
                    $statement = $db->prepare('UPDATE typ_profilu SET serie = ?, nazev = ? WHERE serie = ?');
                    $statement->execute([$serie, $name, $oldSerie]);
                    if ($statement->rowCount() === 0 && $oldSerie !== $serie) {
                        throw new RuntimeException('Upravovaný typ už neexistuje.');
                    }
                }
            });
            $_SESSION['flash'] = "Typ $serie byl uložen. Záloha: $backup";
            redirectTo('?tab=typy&serie=' . rawurlencode($serie));
        }

        if ($action === 'delete-type') {
            $serie = requiredPost('serie', 'Série');
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($serie): void {
                $statement = $db->prepare('DELETE FROM typ_profilu WHERE serie = ?');
                $statement->execute([$serie]);
                if ($statement->rowCount() !== 1) {
                    throw new RuntimeException('Typ už neexistuje.');
                }
            });
            $_SESSION['flash'] = "Typ $serie byl odstraněn. Záloha: $backup";
            redirectTo('?tab=typy');
        }

        if ($action === 'save-profile') {
            $id = max(0, (int)($_POST['id'] ?? 0));
            $serie = requiredPost('serie', 'Série');
            $norma = requiredPost('norma', 'Norma');
            $kod = requiredPost('kod', 'Kód');
            $nazev = requiredPost('nazev', 'Název');
            $varianta = trim((string)($_POST['varianta'] ?? ''));
            $tloustkaRaw = trim((string)($_POST['tloustka'] ?? ''));
            $tloustka = $tloustkaRaw === '' ? 0.0 : checkedNumber($tloustkaRaw, 'tloušťka');
            if ($tloustka < 0) {
                throw new RuntimeException('Tloušťka nesmí být záporná.');
            }
            if ($varianta === '' && $tloustka > 0) {
                $varianta = canonicalThicknessVariant($tloustka);
            } elseif (preg_match('/^t=/i', $varianta)) {
                if ($tloustka <= 0) {
                    throw new RuntimeException('Pro variantu t=... zadej také kladnou tloušťku.');
                }
                $varianta = canonicalThicknessVariant($tloustka);
            }
            $material = trim((string)($_POST['material'] ?? ''));
            $rawValues = $_POST['value'] ?? [];
            if (!is_array($rawValues)) {
                throw new RuntimeException('Veličiny profilu mají neplatný formát.');
            }

            [$profileId, $backup] = writeWithBackup(
                $pdo,
                $backupDirectory,
                function (PDO $db) use ($id, $serie, $norma, $kod, $nazev, $varianta, $tloustka, $material, $rawValues): int {
                    $typeCheck = $db->prepare('SELECT 1 FROM typ_profilu WHERE serie = ?');
                    $typeCheck->execute([$serie]);
                    if (!$typeCheck->fetchColumn()) {
                        throw new RuntimeException('Vybraný typ profilu neexistuje.');
                    }

                    if ($id === 0) {
                        $statement = $db->prepare(
                            'INSERT INTO profil (serie, norma, kod, tloustka, varianta, nazev, material) VALUES (?, ?, ?, ?, ?, ?, ?)'
                        );
                        $statement->execute([$serie, $norma, $kod, $tloustka, $varianta, $nazev, $material]);
                        $profileId = (int)$db->lastInsertId();
                    } else {
                        $statement = $db->prepare(
                            'UPDATE profil SET serie=?, norma=?, kod=?, tloustka=?, varianta=?, nazev=?, material=? WHERE id=?'
                        );
                        $statement->execute([$serie, $norma, $kod, $tloustka, $varianta, $nazev, $material, $id]);
                        if ($statement->rowCount() === 0) {
                            $exists = $db->prepare('SELECT 1 FROM profil WHERE id=?');
                            $exists->execute([$id]);
                            if (!$exists->fetchColumn()) {
                                throw new RuntimeException('Upravovaný profil už neexistuje.');
                            }
                        }
                        $profileId = $id;
                    }

                    $validIds = array_map('intval', $db->query('SELECT id FROM velicina')->fetchAll(PDO::FETCH_COLUMN));
                    $upsert = $db->prepare(
                        'INSERT INTO profil_velicina (profil_id, velicina_id, hodnota) VALUES (?, ?, ?) '
                        . 'ON CONFLICT(profil_id, velicina_id) DO UPDATE SET hodnota=excluded.hodnota'
                    );
                    $delete = $db->prepare('DELETE FROM profil_velicina WHERE profil_id=? AND velicina_id=?');
                    foreach ($rawValues as $quantityId => $rawValue) {
                        $quantityId = (int)$quantityId;
                        if (!in_array($quantityId, $validIds, true)) {
                            throw new RuntimeException('Formulář obsahuje neznámou veličinu.');
                        }
                        $rawValue = trim((string)$rawValue);
                        if ($rawValue === '') {
                            $delete->execute([$profileId, $quantityId]);
                        } else {
                            $upsert->execute([$profileId, $quantityId, checkedNumber($rawValue, 'hodnota veličiny')]);
                        }
                    }
                    return $profileId;
                }
            );
            $_SESSION['flash'] = "Profil byl uložen. Záloha: $backup";
            redirectTo('?tab=profily&id=' . $profileId);
        }

        if ($action === 'delete-profile') {
            $id = (int)($_POST['id'] ?? 0);
            if ($id < 1) {
                throw new RuntimeException('Profil nebyl vybrán.');
            }
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($id): void {
                $statement = $db->prepare('DELETE FROM profil WHERE id = ?');
                $statement->execute([$id]);
                if ($statement->rowCount() !== 1) {
                    throw new RuntimeException('Profil už neexistuje.');
                }
            });
            $_SESSION['flash'] = "Profil byl odstraněn. Záloha: $backup";
            redirectTo('?tab=profily');
        }

        if ($action === 'save-quantity') {
            $id = max(0, (int)($_POST['id'] ?? 0));
            $kod = requiredPost('kod', 'Kód veličiny');
            $nazev = requiredPost('nazev', 'Název veličiny');
            $jednotka = trim((string)($_POST['jednotka'] ?? ''));
            $popis = trim((string)($_POST['popis'] ?? ''));
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($id, $kod, $nazev, $jednotka, $popis): void {
                if ($id === 0) {
                    $statement = $db->prepare('INSERT INTO velicina (kod, nazev, jednotka, popis) VALUES (?, ?, ?, ?)');
                    $statement->execute([$kod, $nazev, $jednotka, $popis]);
                } else {
                    $statement = $db->prepare('UPDATE velicina SET kod=?, nazev=?, jednotka=?, popis=? WHERE id=?');
                    $statement->execute([$kod, $nazev, $jednotka, $popis, $id]);
                    if ($statement->rowCount() === 0) {
                        $exists = $db->prepare('SELECT 1 FROM velicina WHERE id=?');
                        $exists->execute([$id]);
                        if (!$exists->fetchColumn()) {
                            throw new RuntimeException('Veličina už neexistuje.');
                        }
                    }
                }
            });
            $_SESSION['flash'] = "Veličina byla uložena. Záloha: $backup";
            redirectTo('?tab=veliciny');
        }

        if ($action === 'delete-quantity') {
            $id = (int)($_POST['id'] ?? 0);
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($id): void {
                $statement = $db->prepare('DELETE FROM velicina WHERE id=?');
                $statement->execute([$id]);
                if ($statement->rowCount() !== 1) {
                    throw new RuntimeException('Veličina už neexistuje.');
                }
            });
            $_SESSION['flash'] = "Veličina byla odstraněna. Záloha: $backup";
            redirectTo('?tab=veliciny');
        }

        if ($action === 'save-overrides') {
            $serie = requiredPost('serie', 'Série');
            $rawOverrides = $_POST['override'] ?? [];
            if (!is_array($rawOverrides)) {
                throw new RuntimeException('Metadata mají neplatný formát.');
            }
            [, $backup] = writeWithBackup($pdo, $backupDirectory, function (PDO $db) use ($serie, $rawOverrides): void {
                $validIds = array_map('intval', $db->query('SELECT id FROM velicina')->fetchAll(PDO::FETCH_COLUMN));
                $upsert = $db->prepare(
                    'INSERT INTO typ_velicina (serie, velicina_id, nazev, jednotka, popis) VALUES (?, ?, ?, ?, ?) '
                    . 'ON CONFLICT(serie, velicina_id) DO UPDATE SET nazev=excluded.nazev, jednotka=excluded.jednotka, popis=excluded.popis'
                );
                $delete = $db->prepare('DELETE FROM typ_velicina WHERE serie=? AND velicina_id=?');
                foreach ($rawOverrides as $quantityId => $fields) {
                    $quantityId = (int)$quantityId;
                    if (!in_array($quantityId, $validIds, true) || !is_array($fields)) {
                        throw new RuntimeException('Formulář obsahuje neznámou veličinu.');
                    }
                    $name = trim((string)($fields['nazev'] ?? ''));
                    $unit = trim((string)($fields['jednotka'] ?? ''));
                    $info = trim((string)($fields['popis'] ?? ''));
                    if ($name === '' && $unit === '' && $info === '') {
                        $delete->execute([$serie, $quantityId]);
                    } else {
                        $upsert->execute([
                            $serie,
                            $quantityId,
                            $name === '' ? null : $name,
                            $unit === '' ? null : $unit,
                            $info === '' ? null : $info,
                        ]);
                    }
                }
            });
            $_SESSION['flash'] = "Metadata pro sérii $serie byla uložena. Záloha: $backup";
            redirectTo('?tab=typy&serie=' . rawurlencode($serie));
        }

        throw new RuntimeException('Neznámá operace formuláře.');
    } catch (Throwable $exception) {
        $error = $exception->getMessage();
    }
}

$flash = (string)($_SESSION['flash'] ?? '');
unset($_SESSION['flash']);
$types = $pdo->query('SELECT serie, nazev FROM typ_profilu ORDER BY serie')->fetchAll();
$allQuantities = $pdo->query('SELECT id, kod, nazev, jednotka, popis FROM velicina ORDER BY kod')->fetchAll();

$profileId = max(0, (int)($_GET['id'] ?? ($posted['id'] ?? 0)));
$profile = null;
if ($profileId > 0) {
    $statement = $pdo->prepare('SELECT * FROM profil WHERE id=?');
    $statement->execute([$profileId]);
    $profile = $statement->fetch() ?: null;
}

$profileFilterSerie = (string)($_GET['serie'] ?? ($posted['serie'] ?? ''));
$search = trim((string)($_GET['q'] ?? ''));
$sql = 'SELECT p.id, p.serie, p.norma, p.kod, p.varianta, p.nazev FROM profil p';
$conditions = [];
$parameters = [];
if ($profileFilterSerie !== '') {
    $conditions[] = 'p.serie = ?';
    $parameters[] = $profileFilterSerie;
}
if ($search !== '') {
    $conditions[] = '(p.kod LIKE ? OR p.nazev LIKE ? OR p.norma LIKE ?)';
    $pattern = '%' . $search . '%';
    array_push($parameters, $pattern, $pattern, $pattern);
}
if ($conditions !== []) {
    $sql .= ' WHERE ' . implode(' AND ', $conditions);
}
$sql .= ' ORDER BY p.serie, p.kod, p.norma, p.varianta LIMIT 250';
$profileListStatement = $pdo->prepare($sql);
$profileListStatement->execute($parameters);
$profileList = $profileListStatement->fetchAll();

$profileQuantityRows = [];
$quantityValues = [];
$profileSerieFallback = (string)($profile['serie'] ?? ($_GET['serie'] ?? ''));
if ($profileSerieFallback === '') {
    $profileSerieFallback = (string)($types[0]['serie'] ?? '');
}
$formProfileSerie = postValue($posted, 'serie', $profileSerieFallback);
$selectedProfileSerie = postValue(
    $posted,
    'serie',
    $profileSerieFallback
);
if ($selectedProfileSerie !== '') {
    $quantityStatement = $pdo->prepare(
        'SELECT v.id, v.kod, COALESCE(tv.nazev, v.nazev) AS nazev, '
        . 'COALESCE(tv.jednotka, v.jednotka) AS jednotka, '
        . 'COALESCE(tv.popis, v.popis) AS popis, pv.hodnota '
        . 'FROM velicina v '
        . 'LEFT JOIN typ_velicina tv ON tv.velicina_id=v.id AND tv.serie=? '
        . 'LEFT JOIN profil_velicina pv ON pv.velicina_id=v.id AND pv.profil_id=? '
        . 'ORDER BY v.kod'
    );
    $quantityStatement->execute([$selectedProfileSerie, $profileId]);
    $profileQuantityRows = $quantityStatement->fetchAll();
    foreach ($profileQuantityRows as $row) {
        $quantityValues[(int)$row['id']] = $row['hodnota'] === null ? '' : (string)$row['hodnota'];
    }
}

$selectedTypeSerie = (string)($_GET['serie'] ?? ($posted['serie'] ?? ($types[0]['serie'] ?? '')));
$selectedTypeOverrides = [];
if ($selectedTypeSerie !== '') {
    $overrideStatement = $pdo->prepare('SELECT * FROM typ_velicina WHERE serie=?');
    $overrideStatement->execute([$selectedTypeSerie]);
    foreach ($overrideStatement->fetchAll() as $row) {
        $selectedTypeOverrides[(int)$row['velicina_id']] = $row;
    }
}

function csrfField(): string
{
    return '<input type="hidden" name="csrf_token" value="' . h($_SESSION['csrf_token']) . '">';
}

?><!doctype html>
<html lang="cs">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Editor databáze profilů</title>
    <style>
        :root { color-scheme: light; font-family: system-ui, sans-serif; color: #17212b; background: #f3f5f7; }
        * { box-sizing: border-box; }
        body { margin: 0; }
        header { padding: 1.25rem 2rem; background: #18354b; color: white; }
        header h1 { margin: 0; font-size: 1.45rem; }
        header p { margin: .25rem 0 0; color: #d6e5ee; }
        nav { display: flex; gap: .5rem; padding: .6rem 2rem; background: #e4ebef; }
        nav a { padding: .55rem .9rem; border-radius: .35rem; color: #18354b; text-decoration: none; }
        nav a.active { background: #18354b; color: white; }
        main { max-width: 1500px; margin: 1.25rem auto; padding: 0 1.25rem 2rem; }
        .panel { background: white; padding: 1rem; border: 1px solid #d6dee4; border-radius: .5rem; margin-bottom: 1rem; }
        .grid { display: grid; grid-template-columns: minmax(320px, .9fr) minmax(480px, 1.1fr); gap: 1rem; align-items: start; }
        .row { display: flex; gap: .75rem; align-items: end; flex-wrap: wrap; }
        label { display: block; font-size: .88rem; font-weight: 650; margin: .4rem 0; }
        input, select, textarea { width: 100%; padding: .5rem .6rem; border: 1px solid #aebdc7; border-radius: .3rem; background: white; color: inherit; font: inherit; }
        input[type=number] { min-width: 7rem; }
        textarea { min-height: 4rem; }
        .field { flex: 1 1 10rem; min-width: 9rem; }
        button, .button { border: 0; border-radius: .3rem; padding: .55rem .85rem; background: #1d5e83; color: white; font: inherit; cursor: pointer; text-decoration: none; display: inline-block; }
        button.secondary, .button.secondary { background: #586b78; }
        button.danger { background: #a93636; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: .5rem .4rem; border-bottom: 1px solid #e2e8ec; text-align: left; vertical-align: middle; }
        th { font-size: .84rem; color: #465c6a; }
        td small { display: block; color: #617481; }
        .table-scroll { overflow-x: auto; }
        .selected { background: #eef7fb; }
        .notice { padding: .75rem 1rem; border-radius: .35rem; margin-bottom: 1rem; background: #e5f4e9; color: #17542b; }
        .error { padding: .75rem 1rem; border-radius: .35rem; margin-bottom: 1rem; background: #fff0ef; color: #842323; }
        .muted { color: #617481; }
        .small { font-size: .84rem; }
        .actions { display: flex; gap: .4rem; align-items: center; }
        .quantity-grid { display: grid; grid-template-columns: minmax(10rem, 1fr) minmax(7rem, .45fr) minmax(9rem, .8fr); gap: .5rem; align-items: center; }
        .quantity-grid .quantity-label { padding: .25rem 0; }
        .inline-form { display: contents; }
        @media (max-width: 950px) { .grid { grid-template-columns: 1fr; } }
        @media (max-width: 600px) { header, nav { padding-left: 1rem; padding-right: 1rem; } main { padding-left: .6rem; padding-right: .6rem; } }
    </style>
</head>
<body>
<header>
    <h1>Editor databáze profilů</h1>
    <p>Lokální editor pro <code>src/profily/profily.db</code></p>
</header>
<nav>
    <a class="<?= $tab === 'profily' ? 'active' : '' ?>" href="?tab=profily">Profily</a>
    <a class="<?= $tab === 'typy' ? 'active' : '' ?>" href="?tab=typy">Typy a metadata</a>
    <a class="<?= $tab === 'veliciny' ? 'active' : '' ?>" href="?tab=veliciny">Veličiny</a>
</nav>
<main>
    <?php if ($flash !== ''): ?><div class="notice"><?= h($flash) ?></div><?php endif; ?>
    <?php if ($error !== null): ?><div class="error"><?= h($error) ?></div><?php endif; ?>

    <?php if ($tab === 'profily'): ?>
        <div class="grid">
            <section class="panel">
                <h2>Seznam profilů</h2>
                <form method="get" class="row">
                    <input type="hidden" name="tab" value="profily">
                    <div class="field"><label for="filter-serie">Série</label>
                        <select id="filter-serie" name="serie">
                            <option value="">Všechny</option>
                            <?php foreach ($types as $type): ?>
                                <option value="<?= h($type['serie']) ?>" <?= $profileFilterSerie === $type['serie'] ? 'selected' : '' ?>><?= h($type['serie']) ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="field"><label for="search">Hledat</label><input id="search" name="q" value="<?= h($search) ?>" placeholder="kód, název, norma"></div>
                    <button type="submit">Filtrovat</button>
                </form>
                <p><a class="button" href="?tab=profily&amp;serie=<?= rawurlencode($profileFilterSerie) ?>">Nový profil</a></p>
                <div class="table-scroll">
                    <table>
                        <thead><tr><th>Série / kód</th><th>Norma</th><th>Název</th></tr></thead>
                        <tbody>
                        <?php foreach ($profileList as $item): ?>
                            <tr class="<?= (int)$item['id'] === $profileId ? 'selected' : '' ?>">
                                <td><a href="?tab=profily&amp;id=<?= (int)$item['id'] ?>"><?= h($item['serie']) ?> <?= h($item['kod']) ?></a><small><?= h($item['varianta']) ?></small></td>
                                <td><?= h($item['norma']) ?></td>
                                <td><?= h($item['nazev']) ?></td>
                            </tr>
                        <?php endforeach; ?>
                        <?php if ($profileList === []): ?><tr><td colspan="3" class="muted">Žádný profil neodpovídá filtru.</td></tr><?php endif; ?>
                        </tbody>
                    </table>
                </div>
                <p class="muted small">Zobrazuje se nejvýše 250 záznamů.</p>
            </section>

            <section class="panel">
                <h2><?= $profile ? 'Upravit profil' : 'Nový profil' ?></h2>
                <form method="post">
                    <?= csrfField() ?>
                    <input type="hidden" name="tab" value="profily">
                    <input type="hidden" name="action" value="save-profile">
                    <input type="hidden" name="id" value="<?= $profileId ?>">
                    <div class="row">
                        <div class="field"><label for="serie">Série</label>
                            <select id="serie" name="serie" required>
                                <?php foreach ($types as $type): ?>
                                    <option value="<?= h($type['serie']) ?>" <?= $formProfileSerie === $type['serie'] ? 'selected' : '' ?>><?= h($type['serie']) ?> — <?= h($type['nazev']) ?></option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                        <div class="field"><label for="norma">Norma</label><input id="norma" name="norma" required value="<?= h(postValue($posted, 'norma', $profile['norma'] ?? '')) ?>"></div>
                    </div>
                    <div class="row">
                        <div class="field"><label for="kod">Kód</label><input id="kod" name="kod" required value="<?= h(postValue($posted, 'kod', $profile['kod'] ?? '')) ?>"></div>
                        <div class="field"><label for="nazev">Název</label><input id="nazev" name="nazev" required value="<?= h(postValue($posted, 'nazev', $profile['nazev'] ?? '')) ?>"></div>
                    </div>
                    <div class="row">
                        <div class="field"><label for="varianta">Varianta</label><input id="varianta" name="varianta" value="<?= h(postValue($posted, 'varianta', $profile['varianta'] ?? '')) ?>" placeholder="např. b=50|t=3"></div>
                        <div class="field"><label for="tloustka">Tloušťka (legacy)</label><input id="tloustka" name="tloustka" type="number" step="any" min="0" value="<?= h(postValue($posted, 'tloustka', $profile['tloustka'] ?? '0')) ?>"></div>
                    </div>
                    <label for="material">Materiály</label>
                    <input id="material" name="material" value="<?= h(postValue($posted, 'material', $profile['material'] ?? '')) ?>" placeholder="např. 11 373|11 375">

                    <h3>Hodnoty veličin</h3>
                    <p class="muted small">Prázdné pole odstraní hodnotu profilu. Jednotky a popisy se přebírají z metadat veličiny.</p>
                    <?php if ($selectedProfileSerie === ''): ?>
                        <p class="muted">Nejprve vyber sérii profilu.</p>
                    <?php elseif ($profileQuantityRows === []): ?>
                        <p class="muted">V tabulce zatím nejsou žádné veličiny.</p>
                    <?php else: ?>
                        <div class="quantity-grid">
                            <?php foreach ($profileQuantityRows as $quantity): ?>
                                <?php
                                    $qid = (int)$quantity['id'];
                                    $postedValues = $posted['value'] ?? [];
                                    $value = is_array($postedValues) && array_key_exists($qid, $postedValues)
                                        ? (string)$postedValues[$qid]
                                        : (string)$quantityValues[$qid];
                                ?>
                                <div class="quantity-label"><strong><?= h($quantity['kod']) ?></strong> <?= h($quantity['nazev']) ?><small><?= h($quantity['jednotka']) ?></small></div>
                                <input aria-label="<?= h($quantity['kod']) ?>" name="value[<?= $qid ?>]" value="<?= h($value) ?>" inputmode="decimal">
                                <span class="small muted"><?= h($quantity['popis']) ?></span>
                            <?php endforeach; ?>
                        </div>
                    <?php endif; ?>
                    <p><button type="submit">Uložit profil</button></p>
                </form>
                <?php if ($profile): ?>
                    <form method="post" onsubmit="return confirm('Opravdu odstranit profil a jeho hodnoty?')">
                        <?= csrfField() ?>
                        <input type="hidden" name="tab" value="profily">
                        <input type="hidden" name="action" value="delete-profile">
                        <input type="hidden" name="id" value="<?= $profileId ?>">
                        <button class="danger" type="submit">Odstranit profil</button>
                    </form>
                <?php endif; ?>
            </section>
        </div>
    <?php elseif ($tab === 'typy'): ?>
        <section class="panel">
            <h2>Typy profilů</h2>
            <form method="post" class="row">
                <?= csrfField() ?>
                <input type="hidden" name="tab" value="typy">
                <input type="hidden" name="action" value="save-type">
                <input type="hidden" name="old_serie" value="">
                <div class="field"><label for="new-serie">Kód série</label><input id="new-serie" name="serie" required placeholder="např. UPN"></div>
                <div class="field"><label for="new-type-name">Název</label><input id="new-type-name" name="type_name" required></div>
                <button type="submit">Přidat typ</button>
            </form>
            <div class="table-scroll">
                <table>
                    <thead><tr><th>Série</th><th>Název</th><th>Akce</th></tr></thead>
                    <tbody>
                    <?php foreach ($types as $type): ?>
                        <tr>
                            <td><a href="?tab=typy&amp;serie=<?= rawurlencode($type['serie']) ?>"><?= h($type['serie']) ?></a></td>
                            <td>
                                <form method="post" class="row">
                                    <?= csrfField() ?>
                                    <input type="hidden" name="tab" value="typy">
                                    <input type="hidden" name="action" value="save-type">
                                    <input type="hidden" name="old_serie" value="<?= h($type['serie']) ?>">
                                    <div class="field"><input name="serie" aria-label="Kód série" required value="<?= h($type['serie']) ?>"></div>
                                    <div class="field"><input name="type_name" aria-label="Název typu" required value="<?= h($type['nazev']) ?>"></div>
                                    <button type="submit">Uložit</button>
                                </form>
                            </td>
                            <td>
                                <form method="post" onsubmit="return confirm('Odstranění typu selže, pokud ho používá profil.')">
                                    <?= csrfField() ?>
                                    <input type="hidden" name="tab" value="typy">
                                    <input type="hidden" name="action" value="delete-type">
                                    <input type="hidden" name="serie" value="<?= h($type['serie']) ?>">
                                    <button class="danger" type="submit">Odstranit</button>
                                </form>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </section>

        <?php if ($selectedTypeSerie !== ''): ?>
            <section class="panel">
                <h2>Metadata veličin pro sérii <?= h($selectedTypeSerie) ?></h2>
                <p class="muted small">Prázdné pole znamená převzít výchozí hodnotu z tabulky <code>velicina</code>.</p>
                <form method="post">
                    <?= csrfField() ?>
                    <input type="hidden" name="tab" value="typy">
                    <input type="hidden" name="action" value="save-overrides">
                    <input type="hidden" name="serie" value="<?= h($selectedTypeSerie) ?>">
                    <div class="table-scroll">
                        <table>
                            <thead><tr><th>Kód</th><th>Výchozí název / přepsat</th><th>Výchozí jednotka / přepsat</th><th>Výchozí popis / přepsat</th></tr></thead>
                            <tbody>
                            <?php foreach ($allQuantities as $quantity): ?>
                                <?php $qid = (int)$quantity['id']; $override = $selectedTypeOverrides[$qid] ?? []; ?>
                                <tr>
                                    <td><?= h($quantity['kod']) ?></td>
                                    <td><small><?= h($quantity['nazev']) ?></small><input name="override[<?= $qid ?>][nazev]" value="<?= h($override['nazev'] ?? '') ?>"></td>
                                    <td><small><?= h($quantity['jednotka']) ?></small><input name="override[<?= $qid ?>][jednotka]" value="<?= h($override['jednotka'] ?? '') ?>"></td>
                                    <td><small><?= h($quantity['popis']) ?></small><input name="override[<?= $qid ?>][popis]" value="<?= h($override['popis'] ?? '') ?>"></td>
                                </tr>
                            <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                    <p><button type="submit">Uložit metadata série</button></p>
                </form>
            </section>
        <?php endif; ?>
    <?php else: ?>
        <section class="panel">
            <h2>Výchozí veličiny</h2>
            <form method="post" class="row">
                <?= csrfField() ?>
                <input type="hidden" name="tab" value="veliciny">
                <input type="hidden" name="action" value="save-quantity">
                <input type="hidden" name="id" value="0">
                <div class="field"><label for="new-kod">Kód</label><input id="new-kod" name="kod" required></div>
                <div class="field"><label for="new-nazev">Název</label><input id="new-nazev" name="nazev" required></div>
                <div class="field"><label for="new-jednotka">Jednotka</label><input id="new-jednotka" name="jednotka"></div>
                <div class="field"><label for="new-popis">Popis</label><input id="new-popis" name="popis"></div>
                <button type="submit">Přidat veličinu</button>
            </form>
        </section>
        <?php foreach ($allQuantities as $quantity): ?>
            <section class="panel">
                <form method="post" class="row">
                    <?= csrfField() ?>
                    <input type="hidden" name="tab" value="veliciny">
                    <input type="hidden" name="action" value="save-quantity">
                    <input type="hidden" name="id" value="<?= (int)$quantity['id'] ?>">
                    <div class="field"><label>Kód</label><input name="kod" required value="<?= h($quantity['kod']) ?>"></div>
                    <div class="field"><label>Název</label><input name="nazev" required value="<?= h($quantity['nazev']) ?>"></div>
                    <div class="field"><label>Jednotka</label><input name="jednotka" value="<?= h($quantity['jednotka']) ?>"></div>
                    <div class="field"><label>Popis</label><input name="popis" value="<?= h($quantity['popis']) ?>"></div>
                    <button type="submit">Uložit</button>
                </form>
                <form method="post" onsubmit="return confirm('Odstranění selže, pokud veličinu používá nějaký profil.')">
                    <?= csrfField() ?>
                    <input type="hidden" name="tab" value="veliciny">
                    <input type="hidden" name="action" value="delete-quantity">
                    <input type="hidden" name="id" value="<?= (int)$quantity['id'] ?>">
                    <button class="danger" type="submit">Odstranit veličinu</button>
                </form>
            </section>
        <?php endforeach; ?>
    <?php endif; ?>
</main>
</body>
</html>
