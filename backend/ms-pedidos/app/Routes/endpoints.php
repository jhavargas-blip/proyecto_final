<?php

use App\Controllers\PedidoRepository;
use App\Middleware\AuthMiddleware;
use Slim\App;
use Slim\Routing\RouteCollectorProxy;

return function (App $app) {
    $app->group('', function (RouteCollectorProxy $group) {
        $group->get('/pedidos', [PedidoRepository::class, 'all']);
        $group->get('/pedidos/buscar', [PedidoRepository::class, 'search']);
        $group->get('/pedidos/{id}', [PedidoRepository::class, 'get']);
        $group->post('/pedidos', [PedidoRepository::class, 'create']);
        $group->put('/pedidos/{id}', [PedidoRepository::class, 'update']);
        $group->patch('/pedidos/{id}/estado', [PedidoRepository::class, 'changeState']);
        $group->delete('/pedidos/{id}', [PedidoRepository::class, 'delete']);

        $group->post('/pedidos/{id}/productos', [PedidoRepository::class, 'addProducto']);
        $group->put('/pedidos/{id}/productos/{detalle_id}', [PedidoRepository::class, 'updateDetalle']);
        $group->delete('/pedidos/{id}/productos/{detalle_id}', [PedidoRepository::class, 'removeDetalle']);
    })->add(AuthMiddleware::class);

    $app->get('/health', function ($request, $response) {
        $response->getBody()->write(json_encode(['status' => 'ok', 'service' => 'ms-pedidos']));
        return $response->withHeader('Content-Type', 'application/json');
    });
};