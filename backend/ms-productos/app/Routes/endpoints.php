<?php

use App\Controllers\CategoriaRepository;
use App\Controllers\ProductoRepository;
use App\Middleware\AuthMiddleware;
use Slim\App;
use Slim\Routing\RouteCollectorProxy;

return function (App $app) {
    $app->group('', function (RouteCollectorProxy $group) {
        $group->get('/categorias', [CategoriaRepository::class, 'all']);
        $group->get('/categorias/{id}', [CategoriaRepository::class, 'get']);
        $group->post('/categorias', [CategoriaRepository::class, 'create']);
        $group->put('/categorias/{id}', [CategoriaRepository::class, 'update']);
        $group->delete('/categorias/{id}', [CategoriaRepository::class, 'delete']);

        $group->get('/productos', [ProductoRepository::class, 'all']);
        $group->get('/productos/buscar', [ProductoRepository::class, 'search']);
        $group->get('/productos/{id}', [ProductoRepository::class, 'get']);
        $group->post('/productos', [ProductoRepository::class, 'create']);
        $group->put('/productos/{id}', [ProductoRepository::class, 'update']);
        $group->delete('/productos/{id}', [ProductoRepository::class, 'delete']);
    })->add(AuthMiddleware::class);

    $app->get('/health', function ($request, $response) {
        $response->getBody()->write(json_encode(['status' => 'ok', 'service' => 'ms-productos']));
        return $response->withHeader('Content-Type', 'application/json');
    });
};