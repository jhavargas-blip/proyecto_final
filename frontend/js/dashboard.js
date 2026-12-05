// ============================================
// NUMEROS QUE SE MUESTRAN EN EL PANEL PRINCIPAL
// ============================================

class DashboardStats {
    async load() {
        try {
            const [mesas, reservas, productos, categorias, pedidos] = await Promise.all([
                api.getMesas(),
                api.getReservas(),
                api.getProductos(),
                api.getCategorias(),
                api.getPedidos()
            ]);

            const collections = { mesas, reservas, productos, categorias, pedidos };
            for (const [name, rows] of Object.entries(collections)) {
                if (!Array.isArray(rows)) {
                    throw new Error(`La respuesta de ${name} no tiene el formato esperado.`);
                }
            }

            const reservasHoy = reservas.filter(reserva => reserva.fecha === this.getToday());
            const stats = {
                'stat-mesas-total': mesas.length,
                'stat-mesas-disp': mesas.filter(mesa => mesa.estado === 'disponible').length,
                'stat-mesas-res': mesas.filter(mesa => mesa.estado === 'reservada').length,
                'stat-mesas-ocu': mesas.filter(mesa => mesa.estado === 'ocupada').length,
                'stat-reservas-hoy': reservasHoy.length,
                'stat-reservas-pend': reservasHoy.filter(reserva => reserva.estado === 'pendiente').length,
                'stat-reservas-conf': reservasHoy.filter(reserva => reserva.estado === 'confirmada').length,
                'stat-productos-total': productos.length,
                'stat-productos-disp': productos.filter(producto => producto.disponible).length,
                'stat-productos-cat': categorias.length,
                'stat-pedidos-pend': pedidos.filter(pedido => pedido.estado === 'pendiente').length,
                'stat-pedidos-prep': pedidos.filter(pedido => pedido.estado === 'en_preparacion').length,
                'stat-pedidos-listos': pedidos.filter(pedido => pedido.estado === 'entregado').length
            };

            Object.entries(stats).forEach(([id, value]) => {
                const element = document.getElementById(id);
                if (element) element.textContent = value;
            });
        } catch (error) {
            UI.showError('Error al cargar estadísticas: ' + error.message);
        }
    }

    getToday() {
        const today = new Date();
        const month = String(today.getMonth() + 1).padStart(2, '0');
        const day = String(today.getDate()).padStart(2, '0');
        return `${today.getFullYear()}-${month}-${day}`;
    }
}

window.dashboardStats = new DashboardStats();
