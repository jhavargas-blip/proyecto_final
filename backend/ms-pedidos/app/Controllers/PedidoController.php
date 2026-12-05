<?php

namespace App\Controllers;

use App\Models\Pedido;
use App\Models\DetallePedido;
use App\Models\Mesa;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Capsule\Manager as Capsule;

class PedidoController
{
    // Consulta los pedidos y carga los productos asociados.
    public function getAll(): Collection
    {
        return Pedido::with(['detalles' => function ($q) {
            $q->orderBy('created_at');
        }])->orderBy('fecha', 'desc')->orderBy('hora', 'desc')->get();
    }

    public function getById(int $id): Pedido
    {
        return Pedido::with('detalles')->findOrFail($id);
    }

    public function search(array $filters): Collection
    {
        $query = Pedido::with('detalles');

        if (!empty($filters['estado'])) {
            $query->where('estado', $filters['estado']);
        }

        if (!empty($filters['mesa_id'])) {
            $query->where('mesa_id', $filters['mesa_id']);
        }

        if (!empty($filters['fecha'])) {
            $query->where('fecha', $filters['fecha']);
        }

        return $query->orderBy('fecha', 'desc')->orderBy('hora', 'desc')->get();
    }

    public function create(array $data): Pedido
    {
        // Comprobamos primero que el pedido tenga mesa y productos.
        $this->validatePedidoData($data);

        return Capsule::transaction(function () use ($data) {
            $mesa = Mesa::findOrFail($data['mesa_id']);
            
            if (!in_array($mesa->estado, ['ocupada', 'reservada'], true)) {
                throw new Exception("Solo se pueden crear pedidos para mesas ocupadas o reservadas");
            }
            $mesa->estado = 'ocupada';
            $mesa->save();

            $pedido = new Pedido();
            $pedido->mesa_id = $data['mesa_id'];
            $pedido->fecha = $data['fecha'] ?? date('Y-m-d');
            $pedido->hora = $data['hora'] ?? date('H:i:s');
            $pedido->subtotal = 0;
            $pedido->total = 0;
            $pedido->estado = 'pendiente';
            $pedido->save();

            if (!empty($data['productos']) && is_array($data['productos'])) {
                foreach ($data['productos'] as $item) {
                    $this->addProducto($pedido->id, $item);
                }
            }

            $this->recalculate($pedido);
            
            return $pedido->load('detalles');
        });
    }

    public function update(int $id, array $data): Pedido
    {
        return Capsule::transaction(function () use ($id, $data) {
            $pedido = Pedido::findOrFail($id);

            if (in_array($pedido->estado, ['entregado', 'pagado', 'cancelado'], true)) {
                throw new Exception("No se puede modificar un pedido en estado {$pedido->estado}");
            }

            $mesaAnteriorId = (int) $pedido->mesa_id;
            $mesaCambio = isset($data['mesa_id']) && (int) $data['mesa_id'] !== $mesaAnteriorId;
            if ($mesaCambio) {
                $mesaNueva = Mesa::findOrFail($data['mesa_id']);
                if (!in_array($mesaNueva->estado, ['ocupada', 'reservada'], true)) {
                    throw new Exception("El pedido solo puede asignarse a una mesa ocupada o reservada");
                }
                $pedido->mesa_id = $mesaNueva->id;
                $mesaNueva->estado = 'ocupada';
                $mesaNueva->save();
            }

            if (isset($data['fecha'])) {
                $pedido->fecha = $data['fecha'];
            }
            if (isset($data['hora'])) {
                $pedido->hora = $data['hora'];
            }

            $pedido->save();
            if ($mesaCambio) {
                $this->releaseMesaIfNoActiveOrders($mesaAnteriorId);
            }

            return $pedido->load('detalles');
        });
    }

    public function changeState(int $id, string $estado): Pedido
    {
        $estadosValidos = ['pendiente', 'en_preparacion', 'entregado', 'pagado', 'cancelado'];
        if (!in_array($estado, $estadosValidos)) {
            throw new Exception("Estado inválido. Valores: " . implode(', ', $estadosValidos));
        }

        $pedido = Pedido::findOrFail($id);
        
        $transiciones = [
            'pendiente' => ['en_preparacion', 'cancelado'],
            'en_preparacion' => ['entregado', 'cancelado'],
            'entregado' => ['pagado', 'cancelado'],
            'pagado' => [],
            'cancelado' => [],
        ];
        if ($pedido->estado !== $estado && !in_array($estado, $transiciones[$pedido->estado] ?? [], true)) {
            throw new Exception("No se permite cambiar el pedido de {$pedido->estado} a {$estado}");
        }

        $pedido->estado = $estado;
        $pedido->save();

        if (in_array($estado, ['pagado', 'cancelado'], true)) {
            $this->releaseMesaIfNoActiveOrders((int) $pedido->mesa_id);
        }

        return $pedido->load('detalles');
    }

    public function addProducto(int $pedidoId, array $data): DetallePedido
    {
        $pedido = Pedido::findOrFail($pedidoId);

        if (in_array($pedido->estado, ['entregado', 'pagado', 'cancelado'])) {
            throw new Exception("No se pueden agregar productos a un pedido en estado {$pedido->estado}");
        }

        if (!isset($data['producto_id']) || !isset($data['nombre_producto']) || !isset($data['cantidad']) || !isset($data['precio_unitario'])) {
            throw new Exception("Campos requeridos: producto_id, nombre_producto, cantidad, precio_unitario");
        }

        if ($data['cantidad'] < 1) {
            throw new Exception("La cantidad debe ser mayor o igual a 1");
        }
        if (!is_numeric($data['precio_unitario']) || $data['precio_unitario'] <= 0) {
            throw new Exception("El precio unitario debe ser mayor a cero");
        }

        $existing = DetallePedido::where('pedido_id', $pedidoId)
            ->where('producto_id', $data['producto_id'])
            ->first();

        if ($existing) {
            $existing->cantidad += $data['cantidad'];
            $existing->subtotal = $existing->cantidad * $existing->precio_unitario;
            $existing->save();
            $detalle = $existing;
        } else {
            $detalle = new DetallePedido();
            $detalle->pedido_id = $pedidoId;
            $detalle->producto_id = $data['producto_id'];
            $detalle->nombre_producto = $data['nombre_producto'];
            $detalle->cantidad = $data['cantidad'];
            $detalle->precio_unitario = $data['precio_unitario'];
            $detalle->subtotal = $data['cantidad'] * $data['precio_unitario'];
            $detalle->save();
        }

        $this->recalculate($pedido);

        return $detalle;
    }

    public function updateDetalle(int $pedidoId, int $detalleId, array $data): DetallePedido
    {
        $pedido = Pedido::findOrFail($pedidoId);

        if (in_array($pedido->estado, ['entregado', 'pagado', 'cancelado'])) {
            throw new Exception("No se pueden modificar productos en un pedido {$pedido->estado}");
        }

        $detalle = DetallePedido::where('pedido_id', $pedidoId)
            ->where('id', $detalleId)
            ->firstOrFail();

        if (isset($data['cantidad'])) {
            if ($data['cantidad'] < 1) {
                throw new Exception("La cantidad debe ser mayor o igual a 1");
            }
            $detalle->cantidad = $data['cantidad'];
            $detalle->subtotal = $detalle->cantidad * $detalle->precio_unitario;
            $detalle->save();
        }

        $this->recalculate($pedido);

        return $detalle->fresh();
    }

    public function removeDetalle(int $pedidoId, int $detalleId): bool
    {
        $pedido = Pedido::findOrFail($pedidoId);

        if (in_array($pedido->estado, ['entregado', 'pagado', 'cancelado'])) {
            throw new Exception("No se pueden quitar productos de un pedido {$pedido->estado}");
        }

        $detalle = DetallePedido::where('pedido_id', $pedidoId)
            ->where('id', $detalleId)
            ->firstOrFail();

        $detalle->delete();

        $this->recalculate($pedido);

        return true;
    }

    public function delete(int $id): Pedido
    {
        return Capsule::transaction(function () use ($id) {
            $pedido = Pedido::findOrFail($id);
            $mesaId = (int) $pedido->mesa_id;
            DetallePedido::where('pedido_id', $id)->delete();
            $pedido->delete();
            $this->releaseMesaIfNoActiveOrders($mesaId);
            return $pedido;
        });
    }

    private function releaseMesaIfNoActiveOrders(int $mesaId): void
    {
        $mesa = Mesa::find($mesaId);
        if (!$mesa || $mesa->estado !== 'ocupada') {
            return;
        }

        $hasActiveOrders = Pedido::where('mesa_id', $mesaId)
            ->whereNotIn('estado', ['cancelado', 'pagado'])
            ->exists();
        if (!$hasActiveOrders) {
            $mesa->estado = 'disponible';
            $mesa->save();
        }
    }

    private function recalculate(Pedido $pedido): void
    {
        $pedido->load('detalles');
        $subtotal = $pedido->detalles->sum('subtotal');
        $pedido->subtotal = $subtotal;
        $pedido->total = $subtotal; // sin impuestos por ahora
        $pedido->save();
    }

    private function validatePedidoData(array $data): void
    {
        if (!isset($data['mesa_id']) || empty($data['mesa_id'])) {
            throw new Exception("El campo mesa_id es requerido");
        }

        if (!isset($data['productos']) || !is_array($data['productos']) || count($data['productos']) === 0) {
            throw new Exception("El pedido debe tener al menos un producto");
        }

        foreach ($data['productos'] as $item) {
            if (!isset($item['producto_id']) || !isset($item['nombre_producto']) || !isset($item['cantidad']) || !isset($item['precio_unitario'])) {
                throw new Exception("Cada producto requiere: producto_id, nombre_producto, cantidad, precio_unitario");
            }
            if ($item['cantidad'] < 1) {
                throw new Exception("La cantidad debe ser mayor o igual a 1");
            }
            if ($item['precio_unitario'] <= 0) {
                throw new Exception("El precio unitario debe ser mayor a cero");
            }
        }
    }
}