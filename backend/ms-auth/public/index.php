<?php

use Slim\Factory\AppFactory;
use Dotenv\Dotenv;

require __DIR__ . '/../vendor/autoload.php';

// .env no se versiona: si no existe, se usan los valores por defecto.
Dotenv::createImmutable(__DIR__ . '/..')->safeLoad();

date_default_timezone_set($_ENV['APP_TIMEZONE'] ?? 'America/Bogota');

require __DIR__ . '/../app/Config/database_config.php';

$app = AppFactory::create();

$app->addBodyParsingMiddleware();
$app->addErrorMiddleware(true, true, true);

$cors = require __DIR__ . '/../app/Middleware/cors.php';
$cors($app);

$endpoints = require __DIR__ . '/../app/Routes/endpoints.php';
$endpoints($app);

$app->run();