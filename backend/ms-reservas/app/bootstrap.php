<?php

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Slim\Factory\AppFactory;

require __DIR__ . '/../vendor/autoload.php';
require __DIR__ . '/Config/database_config.php';

date_default_timezone_set('America/Bogota');

$app = AppFactory::create();
$app->setBasePath('/');

$cors = require __DIR__ . '/Middleware/CorsMiddleware.php';
$routes = require __DIR__ . '/Routes/endpoints.php';

$app->addBodyParsingMiddleware([
    'application/json' => fn($input) => json_decode($input, true),
]);

$cors = $cors($app);

$routes($app);

return $app;