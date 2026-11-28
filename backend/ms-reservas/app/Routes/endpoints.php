<?php

use App\Controllers\MesaRepository;
use App\Controllers\ReservaRepository;
use App\Middleware\AuthMiddleware;
use Slim\App;
use Slim\Routing\RouteCollectorProxy;

return function (App $app) {
    $app->group('', function (RouteCollectorProxy $group) {
        $group->get('/mesas', [MesaRepository::class, 'all']);
        $group->get('/mesas/{id}', [MesaRepository::class, 'get']);
        $group->post('/mesas', [MesaRepository::class, 'create']);
        $group->put('/mesas/{id}', [MesaRepository::class, 'update']);
        $group->patch('/mesas/{id}/estado', [MesaRepository::class, 'changeState']);
        $group->delete('/mesas/{id}', [MesaRepository::class, 'delete']);

        $group->get('/reservas', [ReservaRepository::class, 'all']);
        $group->get('/reservas/buscar', [ReservaRepository::class, 'search']);
        $group->get('/reservas/{id}', [ReservaRepository::class, 'get']);
        $group->post('/reservas', [ReservaRepository::class, 'create']);
        $group->put('/reservas/{id}', [ReservaRepository::class, 'update']);
        $group->patch('/reservas/{id}/cancelar', [ReservaRepository::class, 'cancel']);
        $group->delete('/reservas/{id}', [ReservaRepository::class, 'delete']);
    })->add(AuthMiddleware::class);

    $app->get('/health', function ($request, $response) {
        $response->getBody()->write(json_encode(['status' => 'ok', 'service' => 'ms-reservas']));
        return $response->withHeader('Content-Type', 'application/json');
    });
};