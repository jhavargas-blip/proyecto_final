<?php

function loadEnvironmentFile(string $path): void
{
    if (!is_file($path)) {
        return;
    }

    $lines = file($path, FILE_IGNORE_NEW_LINES);
    if ($lines === false) {
        throw new RuntimeException("No se pudo leer el archivo de entorno: {$path}");
    }

    foreach ($lines as $line) {
        $line = trim($line);
        if ($line === '' || $line[0] === '#') {
            continue;
        }

        $separator = strpos($line, '=');
        if ($separator === false) {
            throw new RuntimeException("Entrada de entorno invalida en {$path}: {$line}");
        }

        $name = trim(substr($line, 0, $separator));
        if (!preg_match('/^[A-Za-z_][A-Za-z0-9_]*$/', $name)) {
            throw new RuntimeException("Nombre de variable de entorno invalido en {$path}: {$name}");
        }

        $value = trim(substr($line, $separator + 1));
        if (
            strlen($value) >= 2
            && (($value[0] === '"' && substr($value, -1) === '"')
                || ($value[0] === "'" && substr($value, -1) === "'"))
        ) {
            $value = substr($value, 1, -1);
        }

        $existingValue = getenv($name);
        if ($existingValue !== false) {
            $_ENV[$name] = $existingValue;
            continue;
        }

        if (array_key_exists($name, $_ENV)) {
            continue;
        }

        $_ENV[$name] = $value;
        putenv($name . '=' . $value);
    }
}
