<?php

use Slim\Factory\AppFactory;
use Dotenv\Dotenv;

require __DIR__ . '/../vendor/autoload.php';

date_default_timezone_set('America/Bogota');

Dotenv::createImmutable(__DIR__ . '/..')->safeLoad();

require __DIR__ . '/../app/Config/database_config.php';

$app = AppFactory::create();

$app->addBodyParsingMiddleware();
$app->addErrorMiddleware(true, true, true);

$cors = require __DIR__ . '/../app/Middleware/cors.php';
$cors($app);

$endpoints = require __DIR__ . '/../app/Routes/endpoints.php';
$endpoints($app);

$app->run();