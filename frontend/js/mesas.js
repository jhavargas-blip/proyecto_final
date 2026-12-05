// ============================================
// MODULO PARA ADMINISTRAR LAS MESAS
// ============================================

class MesasModule {
    constructor() {
        this.mesas = [];
        this.estados = ['disponible', 'reservada', 'ocupada', 'fuera_servicio'];
    }

    async load() {
        UI.showLoading(document.getElementById('mesas-table'), 'Cargando mesas...');
        try {
            this.mesas = await api.getMesas();
            this.render();
        } catch (e) {
            UI.showError('Error al cargar mesas: ' + e.message);
            document.getElementById('mesas-table').innerHTML = '';
        }
    }

    render() {
        const columns = [
            { key: 'numero', label: 'Número' },
            { key: 'capacidad', label: 'Capacidad', render: (r) => `${r.capacidad} personas` },
            { key: 'estado', label: 'Estado', render: (r) => UI.getEstadoBadge(r.estado) },
            { key: 'created_at', label: 'Creada', render: (r) => UI.formatRelativeTime(r.created_at) }
        ];

        const actions = [
            { label: 'Editar', class: 'btn-primary', action: 'edit', handler: (id) => this.openEditModal(id) },
            { label: 'Estado', class: 'btn-warning', action: 'state', handler: (id) => this.openStateModal(id) },
            { label: 'Eliminar', class: 'btn-danger', action: 'delete', handler: (id) => this.deleteMesa(id) }
        ];

        UI.renderTable('mesas-table', columns, this.mesas, actions);
    }

    openCreateModal() {
        const modal = UI.createTemplateFormModal('Nueva Mesa', 'mesas-form-template', async (data) => {
            data.capacidad = parseInt(data.capacidad);
            try {
                await api.createMesa(data);
                UI.showSuccess('Mesa creada correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        modal.querySelector('[name="estado"]').value = 'disponible';
    }

    openEditModal(id) {
        const mesa = this.mesas.find(m => m.id == id);
        if (!mesa) return;

        const modal = UI.createTemplateFormModal('Editar Mesa', 'mesas-form-template', async (data) => {
            data.capacidad = parseInt(data.capacidad);
            try {
                await api.updateMesa(id, data);
                UI.showSuccess('Mesa actualizada correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        modal.querySelector('[name="numero"]').value = mesa.numero;
        modal.querySelector('[name="capacidad"]').value = mesa.capacidad;
        modal.querySelector('[name="estado"]').value = mesa.estado;
    }

    openStateModal(id) {
        const mesa = this.mesas.find(m => m.id == id);
        if (!mesa) return;

        const modal = UI.createTemplateFormModal(`Cambiar Estado: ${mesa.numero}`, 'mesas-state-form-template', async (data) => {
            try {
                await api.changeMesaState(id, data.estado);
                UI.showSuccess('Estado actualizado correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        }, 'Cambiar');
        modal.querySelector('[name="estado"]').value = mesa.estado;
    }

    async deleteMesa(id) {
        const mesa = this.mesas.find(m => m.id == id);
        if (!mesa) return;

        UI.createModal('Eliminar Mesa', 
            `¿Estás seguro de eliminar la mesa <strong>${this.escapeHtml(mesa.numero)}</strong>?<br><small class="text-muted">Esta acción no se puede deshacer.</small>`, 
            async () => {
                try {
                    await api.deleteMesa(id);
                    UI.showSuccess('Mesa eliminada correctamente');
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

window.mesasModule = new MesasModule();