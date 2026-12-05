// ============================================
// MODULO PARA ADMINISTRAR LOS PRODUCTOS
// ============================================

class ProductosModule {
    constructor() {
        this.productos = [];
        this.categorias = [];
    }

    async load() {
        UI.showLoading(document.getElementById('productos-table'), 'Cargando productos...');
        try {
            [this.productos, this.categorias] = await Promise.all([
                api.getProductos(),
                api.getCategorias()
            ]);
            this.render();
        } catch (e) {
            UI.showError('Error al cargar: ' + e.message);
        }
    }

    async search(filters) {
        UI.showLoading(document.getElementById('productos-table'), 'Buscando...');
        try {
            this.productos = await api.searchProductos(filters);
            this.render();
        } catch (e) {
            UI.showError('Error al buscar: ' + e.message);
        }
    }

    render() {
        const columns = [
            { key: 'id', label: 'ID', render: (r) => `#${r.id}` },
            { key: 'nombre', label: 'Producto', render: (r) => `<strong>${this.escapeHtml(r.nombre)}</strong>` },
            { key: 'categoria', label: 'Categoría', render: (r) => r.categoria ? `<span class="badge badge-info">${this.escapeHtml(r.categoria.nombre)}</span>` : '—' },
            { key: 'precio', label: 'Precio', render: (r) => `<span class="currency">${UI.formatCurrency(r.precio)}</span>` },
            { key: 'disponible', label: 'Disponible', render: (r) => r.disponible 
                ? '<span class="badge badge-success">Sí</span>' 
                : '<span class="badge badge-secondary">No</span>' }
        ];

        const actions = [
            { label: 'Editar', class: 'btn-primary', action: 'edit', handler: (id) => this.openEditModal(id) },
            { label: 'Eliminar', class: 'btn-danger', action: 'delete', handler: (id) => this.deleteProducto(id) }
        ];

        UI.renderTable('productos-table', columns, this.productos, actions);
        this.renderSearchForm();
    }

    renderSearchForm() {
        const form = document.getElementById('productos-search');
        const categorySelect = document.getElementById('productos-search-categoria');
        if (!form || !categorySelect) return;

        const selectedCategory = categorySelect.value;
        categorySelect.innerHTML = '<option value="">Todas las categorías</option>' +
            this.categorias.map(c => `<option value="${this.escapeHtml(c.id)}">${this.escapeHtml(c.nombre)}</option>`).join('');
        categorySelect.value = selectedCategory;

        if (form.dataset.bound) return;
        form.dataset.bound = 'true';
        form.addEventListener('submit', event => {
            event.preventDefault();
            this.doSearch();
        });
        form.addEventListener('reset', () => setTimeout(() => this.load(), 0));
    }

    doSearch() {
        const filters = {};
        const nombre = document.getElementById('productos-search-nombre').value;
        const categoria_id = document.getElementById('productos-search-categoria').value;
        const disponible = document.getElementById('productos-search-disponible').value;
        
        if (nombre) filters.nombre = nombre;
        if (categoria_id) filters.categoria_id = parseInt(categoria_id);
        if (disponible !== '') filters.disponible = disponible === 'true';
        
        this.search(filters);
    }

    openCreateModal() {
        if (this.categorias.length === 0) {
            UI.showError('No hay categorías disponibles. Crea una categoría primero.');
            return;
        }

        const modal = UI.createTemplateFormModal('Nuevo Producto', 'productos-form-template', async (data) => {
            data.precio = parseFloat(data.precio);
            data.categoria_id = parseInt(data.categoria_id);
            data.disponible = modal.querySelector('[name="disponible"]').checked;
            try {
                await api.createProducto(data);
                UI.showSuccess('Producto creado correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        this.populateCategorySelect(modal.querySelector('[name="categoria_id"]'));
    }

    openEditModal(id) {
        const producto = this.productos.find(p => p.id == id);
        if (!producto) return;

        const modal = UI.createTemplateFormModal('Editar Producto', 'productos-form-template', async (data) => {
            data.precio = parseFloat(data.precio);
            data.categoria_id = parseInt(data.categoria_id);
            data.disponible = modal.querySelector('[name="disponible"]').checked;
            try {
                await api.updateProducto(id, data);
                UI.showSuccess('Producto actualizado correctamente');
                this.load();
            } catch (e) {
                UI.showError(e.message);
            }
        });
        const form = modal.querySelector('#modal-form');
        this.populateCategorySelect(form.querySelector('[name="categoria_id"]'), producto.categoria_id);
        form.querySelector('[name="nombre"]').value = producto.nombre;
        form.querySelector('[name="descripcion"]').value = producto.descripcion || '';
        form.querySelector('[name="precio"]').value = producto.precio;
        form.querySelector('[name="disponible"]').checked = Boolean(producto.disponible);
    }

    populateCategorySelect(select, selectedValue = '') {
        select.innerHTML = '<option value="">Seleccionar categoría</option>' +
            this.categorias.map(c => `<option value="${this.escapeHtml(c.id)}">${this.escapeHtml(c.nombre)}</option>`).join('');
        select.value = selectedValue;
    }

    async deleteProducto(id) {
        const producto = this.productos.find(p => p.id == id);
        if (!producto) return;

        UI.createModal('Eliminar Producto', 
            `¿Eliminar el producto <strong>${this.escapeHtml(producto.nombre)}</strong>?<br><small class="text-danger">Esta acción no se puede deshacer.</small>`, 
            async () => {
                try {
                    await api.deleteProducto(id);
                    UI.showSuccess('Producto eliminado correctamente');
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

window.productosModule = new ProductosModule();