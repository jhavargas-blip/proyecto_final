<?php

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Slim\Factory\AppFactory;

date_default_timezone_set('America/Bogota');

require __DIR__ . '/../vendor/autoload.php';
require __DIR__ . '/../app/Config/database_config.php';

$cors = require __DIR__ . '/../app/Middleware/CorsMiddleware.php';
$routes = require __DIR__ . '/../app/Routes/endpoints.php';

$app = AppFactory::create();
$app->setBasePath(dirname($_SERVER['SCRIPT_NAME']));
$app->addBodyParsingMiddleware([
    'application/json' => fn($input) => json_decode($input, true),
]);

$cors($app);

$routes($app);

$app->run();