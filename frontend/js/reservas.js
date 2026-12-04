// ============================================
// RESERVAS MODULE - CRUD + Búsqueda + Cancelar
// ============================================

class ReservasModule {
    constructor() {
        this.reservas = [];
        this.mesas = [];
        this.estados = ['pendiente', 'confirmada', 'cancelada', 'finalizada'];
    }

    async load() {
        UI.showLoading(document.getElementById('reservas-table'), 'Cargando reservas...');
        try {
            [this.reservas, this.mesas] = await Promise.all([
                api.getReservas(),
                api.getMesas()
            ]);
            this.render();
        } catch (e) {
            UI.showError('Error al cargar: ' + e.message);
        }
    }

    async search(filters) {
        UI.showLoading(document.getElementById('reservas-table'), 'Buscando...');
        try {
            this.reservas = await api.searchReservas(filters);
            this.render();
        } catch (e) {
            UI.showError('Error al buscar: ' + e.message);
        }
    }

    render() {
        const columns = [
            { key: 'id', label: 'ID', render: (r) => `#${r.id}` },
            { key: 'nombre_cliente', label: 'Cliente' },
            { key: 'telefono_cliente', label: 'Teléfono' },
            { key: 'cantidad_personas', label: 'Personas', render: (r) => `${r.cantidad_personas} 👥` },
            { key: 'fecha', label: 'Fecha', render: (r) => UI.formatDate(r.fecha) },
            { key: 'hora', label: 'Hora', render: (r) => UI.formatTime(r.hora) },
            { key: 'mesa', label: 'Mesa', render: (r) => r.mesa ? `<strong>${this.escapeHtml(r.mesa.numero)}</strong> (${this.escapeHtml(r.mesa.capacidad)} pers.)` : '—' },
            { key: 'estado', label: 'Estado', render: (r) => UI.getEstadoBadge(r.estado) },
            { key: 'created_at', label: 'Registrada', render: (r) => UI.formatRelativeTime(r.created_at) }
        ];

        const actions = [
            { label: 'Editar', class: 'btn-primary', action: 'edit', handler: (id) => this.openEditModal(id) },
            { label: 'Cancelar', class: 'btn-warning', action: 'cancel', handler: (id) => this.cancelReserva(id) },
            { label: 'Eliminar', class: 'btn-danger', action: 'delete', handler: (id) => this.deleteReserva(id) }
        ];

        UI.renderTable('reservas-table', columns, this.reservas, actions);
        this.renderSearchForm();
    }

    renderSearchForm() {
        const form = document.getElementById('reservas-search');
        if (!form || form.dataset.bound) return;
        form.dataset.bound = 'true';
        form.addEventListener('submit', event => {
            event.preventDefault();
            this.doSearch();
        });
        form.addEventListener('reset', () => setTimeout(() => this.load(), 0));
    }

    doSearch() {
        const filters = {};
        const fecha = document.getElementById('reservas-search-fecha').value;
        const cliente = document.getElementById('reservas-search-cliente').value;
        const estado = document.getElementById('reservas-search-estado').value;
        
        if (fecha) filters.fecha = fecha;
        if (cliente) filters.nombre_cliente = cliente;
        if (estado) filters.estado = estado;
        
        this.search(filters);
    }

    openCreateModal() {
        const mesasDisponibles = this.mesas.filter(m => m.estado !== 'fuera_servicio');
        
        if (mesasDisponibles.length === 0) {
            UI.showWarning('No hay mesas disponibles para reservar');
            return;
        }

        const hoy = new Date().toISOString().split('T')[0];

        const modal = UI.createTemplateFormModal('Nueva Reserva', 'reservas-form-template', async (data) => {
            data.cantidad_personas = parseInt(data.cantidad_personas);
            data.mesa_id = parseInt(data.mesa_id);
            delete data.estado;
            try {
                await api.createReserva(data);
                UI.showSuccess('Reserva creada correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        const form = modal.querySelector('#modal-form');
        this.populateMesaSelect(form.querySelector('[name="mesa_id"]'), mesasDisponibles);
        form.querySelector('[name="fecha"]').value = hoy;
        form.querySelector('[data-reserva-estado]').hidden = true;
    }

    openEditModal(id) {
        const reserva = this.reservas.find(r => r.id == id);
        if (!reserva) return;

        const mesasDisponibles = this.mesas.filter(m => m.estado !== 'fuera_servicio' || m.id == reserva.mesa_id);
        
        const modal = UI.createTemplateFormModal('Editar Reserva', 'reservas-form-template', async (data) => {
            data.cantidad_personas = parseInt(data.cantidad_personas);
            data.mesa_id = parseInt(data.mesa_id);
            try {
                await api.updateReserva(id, data);
                UI.showSuccess('Reserva actualizada correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        const form = modal.querySelector('#modal-form');
        this.populateMesaSelect(form.querySelector('[name="mesa_id"]'), mesasDisponibles, reserva.mesa_id);
        form.querySelector('[name="nombre_cliente"]').value = reserva.nombre_cliente;
        form.querySelector('[name="telefono_cliente"]').value = reserva.telefono_cliente;
        form.querySelector('[name="cantidad_personas"]').value = reserva.cantidad_personas;
        form.querySelector('[name="fecha"]').value = reserva.fecha;
        form.querySelector('[name="hora"]').value = UI.formatTime(reserva.hora);
        form.querySelector('[name="observaciones"]').value = reserva.observaciones || '';
        form.querySelector('[name="estado"]').value = reserva.estado;
        form.querySelector('[data-reserva-estado]').hidden = false;
    }

    populateMesaSelect(select, mesas, selectedValue = '') {
        select.innerHTML = '<option value="">Seleccionar mesa</option>' +
            mesas.map(m => `<option value="${this.escapeHtml(m.id)}">${this.escapeHtml(m.numero)} (Cap: ${this.escapeHtml(m.capacidad)})</option>`).join('');
        select.value = selectedValue;
    }

    async cancelReserva(id) {
        const reserva = this.reservas.find(r => r.id == id);
        if (!reserva) return;

        if (reserva.estado === 'cancelada') {
            UI.showWarning('Esta reserva ya está cancelada');
            return;
        }
        if (reserva.estado === 'finalizada') {
            UI.showError('No se puede cancelar una reserva finalizada');
            return;
        }

        UI.createModal('Cancelar Reserva', 
            `¿Cancelar la reserva de <strong>${this.escapeHtml(reserva.nombre_cliente)}</strong>?<br><small>La mesa quedará disponible si no hay otras reservas.</small>`, 
            async () => {
                try {
                    await api.cancelReserva(id);
                    UI.showSuccess('Reserva cancelada correctamente');
                    this.load();
                } catch (e) {
                    UI.showError(e.message);
                }
            }, 'Cancelar Reserva', 'btn-warning');
    }

    async deleteReserva(id) {
        UI.createModal('Eliminar Reserva', 
            '¿Eliminar definitivamente esta reserva?<br><small class="text-danger">Esta acción no se puede deshacer.</small>', 
            async () => {
                try {
                    await api.deleteReserva(id);
                    UI.showSuccess('Reserva eliminada');
                    this.load();
                } catch (e) {
                    UI.showError(e.message);
                }
            }, 'Eliminar', 'btn-danger');
    }

    escapeHtml(text) {
        return String(text).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#039;');
    }
}

window.reservasModule = new ReservasModule();