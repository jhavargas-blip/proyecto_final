<?php
/**
 * Router para PHP Built-in Server - ms-reservas
 * Permite usar rutas de Slim Framework sin Apache/.htaccess
 */

$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$uri = rawurldecode($uri);

$basePath = dirname($_SERVER['SCRIPT_NAME']);
if ($basePath !== '/' && $basePath !== '\\') {
    $basePath = rtrim($basePath, '/\\');
    if (strpos($uri, $basePath) === 0) {
        $uri = substr($uri, strlen($basePath));
    }
}

if ($uri === '' || $uri === '/') {
    $uri = '/';
}

$_SERVER['REQUEST_URI'] = $uri;
$_SERVER['PATH_INFO'] = $uri;

require __DIR__ . '/vendor/autoload.php';

date_default_timezone_set('America/Bogota');

$app = require __DIR__ . '/app/bootstrap.php';

$app->run();