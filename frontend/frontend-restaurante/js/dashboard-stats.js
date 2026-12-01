// ============================================
// DASHBOARD STATS - Real-time statistics
// ============================================

class DashboardStats {
    constructor() {
        this.stats = {
            mesas: { total: 0, disponibles: 0, ocupadas: 0, reservadas: 0, fuera: 0 },
            reservas: { hoy: 0, pendientes: 0, confirmadas: 0, total: 0 },
            productos: { total: 0, disponibles: 0, categorias: 0 },
            pedidos: { pendientes: 0, preparacion: 0, listos: 0, total: 0 }
        };
        this.charts = {};
        this.refreshInterval = null;
    }

    async load() {
        try {
            await Promise.all([
                this.loadMesas(),
                this.loadReservas(),
                this.loadProductos(),
                this.loadPedidos()
            ]);
            this.render();
            this.initCharts();
        } catch (e) {
            console.error('Error cargando dashboard:', e);
            UI.showError('Error cargando estadísticas del dashboard');
        }
    }

    async loadMesas() {
        try {
            const mesas = await api.getMesas();
            this.stats.mesas.total = mesas.length;
            this.stats.mesas.disponibles = mesas.filter(m => m.estado === 'disponible').length;
            this.stats.mesas.ocupadas = mesas.filter(m => m.estado === 'ocupada').length;
            this.stats.mesas.reservadas = mesas.filter(m => m.estado === 'reservada').length;
            this.stats.mesas.fuera = mesas.filter(m => m.estado === 'fuera_servicio').length;
        } catch (e) {
            console.warn('Error cargando mesas:', e);
        }
    }

    async loadReservas() {
        try {
            const hoy = new Date().toISOString().split('T')[0];
            const [todas, hoyReservas] = await Promise.all([
                api.getReservas(),
                api.searchReservas({ fecha: hoy })
            ]);
            this.stats.reservas.total = todas.length;
            this.stats.reservas.hoy = hoyReservas.length;
            this.stats.reservas.pendientes = hoyReservas.filter(r => r.estado === 'pendiente').length;
            this.stats.reservas.confirmadas = hoyReservas.filter(r => r.estado === 'confirmada').length;
        } catch (e) {
            console.warn('Error cargando reservas:', e);
        }
    }

    async loadProductos() {
        try {
            const [productos, categorias] = await Promise.all([
                api.getProductos(),
                api.getCategorias()
            ]);
            this.stats.productos.total = productos.length;
            this.stats.productos.disponibles = productos.filter(p => p.disponible).length;
            this.stats.productos.categorias = categorias.length;
        } catch (e) {
            console.warn('Error cargando productos:', e);
        }
    }

    async loadPedidos() {
        try {
            const [pendientes, preparacion, listos, todos] = await Promise.all([
                api.searchPedidos({ estado: 'pendiente' }),
                api.searchPedidos({ estado: 'en_preparacion' }),
                api.searchPedidos({ estado: 'entregado' }),
                api.getPedidos()
            ]);
            this.stats.pedidos.pendientes = pendientes.length;
            this.stats.pedidos.preparacion = preparacion.length;
            this.stats.pedidos.listos = listos.length;
            this.stats.pedidos.total = todos.length;
        } catch (e) {
            console.warn('Error cargando pedidos:', e);
        }
    }

    render() {
        // Mesas
        this.updateElement('stat-mesas-total', this.stats.mesas.total);
        this.updateElement('stat-mesas-disp', this.stats.mesas.disponibles);
        this.updateElement('stat-mesas-ocu', this.stats.mesas.ocupadas);
        this.updateElement('stat-mesas-res', this.stats.mesas.reservadas);

        // Reservas
        this.updateElement('stat-reservas-hoy', this.stats.reservas.hoy);
        this.updateElement('stat-reservas-pend', this.stats.reservas.pendientes);
        this.updateElement('stat-reservas-conf', this.stats.reservas.confirmadas);

        // Productos
        this.updateElement('stat-productos-total', this.stats.productos.total);
        this.updateElement('stat-productos-disp', this.stats.productos.disponibles);
        this.updateElement('stat-productos-cat', this.stats.productos.categorias);

        // Pedidos
        this.updateElement('stat-pedidos-pend', this.stats.pedidos.pendientes);
        this.updateElement('stat-pedidos-prep', this.stats.pedidos.preparacion);
        this.updateElement('stat-pedidos-listos', this.stats.pedidos.listos);

        // Animate numbers
        this.animateCounters();
    }

    updateElement(id, value) {
        const el = document.getElementById(id);
        if (el) {
            el.textContent = value;
            el.dataset.target = value;
        }
    }

    animateCounters() {
        document.querySelectorAll('[data-target]').forEach(el => {
            const target = parseInt(el.dataset.target) || 0;
            const duration = 800;
            const start = parseInt(el.textContent) || 0;
            const increment = target / (duration / 16);
            let current = start;

            const animate = () => {
                current += increment;
                if (current >= target) {
                    el.textContent = target;
                    return;
                }
                el.textContent = Math.floor(current);
                requestAnimationFrame(animate);
            };
            animate();
        });
    }

    initCharts() {
        this.renderMesasChart();
        this.renderPedidosChart();
    }

    renderMesasChart() {
        const container = document.getElementById('chart-mesas');
        if (!container) return;

        const total = this.stats.mesas.total || 1;
        const disp = Math.round((this.stats.mesas.disponibles / total) * 100);
        const ocu = Math.round((this.stats.mesas.ocupadas / total) * 100);
        const res = Math.round((this.stats.mesas.reservadas / total) * 100);
        const fue = Math.round((this.stats.mesas.fuera / total) * 100);

        container.innerHTML = `
            <div class="chart-legend">
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--success)"></span>
                    <span>Disponibles (${disp}%)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--warning)"></span>
                    <span>Reservadas (${res}%)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--danger)"></span>
                    <span>Ocupadas (${ocu}%)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--gray)"></span>
                    <span>Fuera (${fue}%)</span>
                </div>
            </div>
            <div class="chart-donut" style="--disp: ${disp}%; --ocu: ${ocu}%; --res: ${res}%; --fue: ${fue}%;">
                <div class="donut-segment success" style="--p: ${disp}%"></div>
                <div class="donut-segment warning" style="--p: ${res}%"></div>
                <div class="donut-segment danger" style="--p: ${ocu}%"></div>
                <div class="donut-segment secondary" style="--p: ${fue}%"></div>
                <div class="donut-center">${this.stats.mesas.total}</div>
            </div>
        `;
    }

    renderPedidosChart() {
        const container = document.getElementById('chart-pedidos');
        if (!container) return;

        const total = this.stats.pedidos.total || 1;
        const pend = Math.round((this.stats.pedidos.pendientes / total) * 100);
        const prep = Math.round((this.stats.pedidos.preparacion / total) * 100);
        const listo = Math.round((this.stats.pedidos.listos / total) * 100);

        container.innerHTML = `
            <div class="chart-legend">
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--warning)"></span>
                    <span>Pendientes (${pend}%)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--info)"></span>
                    <span>En Preparación (${prep}%)</span>
                </div>
                <div class="legend-item">
                    <span class="legend-color" style="background: var(--success)"></span>
                    <span>Listos/Entregados (${listo}%)</span>
                </div>
            </div>
            <div class="chart-bars">
                <div class="bar-item">
                    <span class="bar-label">Pendientes</span>
                    <div class="bar-track"><div class="bar-fill warning" style="width: ${pend}%"></div></div>
                    <span class="bar-value">${this.stats.pedidos.pendientes}</span>
                </div>
                <div class="bar-item">
                    <span class="bar-label">En Preparación</span>
                    <div class="bar-track"><div class="bar-fill info" style="width: ${prep}%"></div></div>
                    <span class="bar-value">${this.stats.pedidos.preparacion}</span>
                </div>
                <div class="bar-item">
                    <span class="bar-label">Listos</span>
                    <div class="bar-track"><div class="bar-fill success" style="width: ${listo}%"></div></div>
                    <span class="bar-value">${this.stats.pedidos.listos}</span>
                </div>
            </div>
        `;
    }

    startAutoRefresh(interval = 30000) {
        this.stopAutoRefresh();
        this.refreshInterval = setInterval(() => this.load(), interval);
    }

    stopAutoRefresh() {
        if (this.refreshInterval) {
            clearInterval(this.refreshInterval);
            this.refreshInterval = null;
        }
    }
}

window.dashboardStats = new DashboardStats();