// ============================================
// ARCHIVO PRINCIPAL DE LA PAGINA
// Este archivo detecta en que pagina estamos y inicia el codigo necesario.
// ============================================

class App {
    constructor() {
        this.currentRoute = 'dashboard';
        this.sidebarCollapsed = false;
        this.init();
    }

    init() {
        // Primero averiguamos en que pagina esta abierto el navegador.
        const isLoginPage = window.location.pathname.includes('index.html') || window.location.pathname.endsWith('/');
        const page = window.location.pathname.split('/').pop().replace(/\.html$/, '');
        const managementPages = ['dashboard', 'mesas', 'reservas', 'categorias', 'productos', 'pedidos'];

        if (isLoginPage) {
            this.initLoginPage();
        } else if (managementPages.includes(page)) {
            this.currentRoute = page;
            this.initDashboard().catch(error => {
                console.error('Error al inicializar el panel:', error);
                UI.showError('No se pudo inicializar el panel: ' + error.message);
            });
        }
    }

    initLoginPage() {
        // Login form
        const loginForm = document.getElementById('form-login');
        if (loginForm) {
            loginForm.addEventListener('submit', async (e) => {
                e.preventDefault();
                await this.handleLogin();
            });
        }

        // Demo credentials click-to-fill
        document.querySelectorAll('.demo-credentials .cred-item').forEach(item => {
            item.style.cursor = 'pointer';
            item.onclick = () => {
                const creds = item.dataset.creds;
                if (creds) {
                    const [user, pass] = creds.split('/');
                    document.getElementById('username').value = user.trim();
                    document.getElementById('password').value = pass.trim();
                }
            };
        });

        // Verificar si ya está autenticado
        this.checkAuthAndRedirect();
    }

    async checkAuthAndRedirect() {
        const isValid = await window.auth?.validateSession();
        if (isValid) {
            window.location.href = 'dashboard.html';
        } else {
            window.auth?.renderLoginForm?.();
        }
    }

    async handleLogin() {
        const username = document.getElementById('username')?.value?.trim();
        const password = document.getElementById('password')?.value;
        const errorEl = document.getElementById('login-error');
        const btn = document.querySelector('#form-login button[type="submit"]');

        if (!username || !password) {
            if (errorEl) {
                errorEl.textContent = 'Por favor ingrese usuario y contraseña';
                errorEl.style.display = 'block';
            }
            return;
        }

        UI.setLoading(btn, true);
        if (errorEl) errorEl.style.display = 'none';

        try {
            await window.auth?.login(username, password);
            UI.showSuccess('Bienvenido, ' + window.auth?.getUser()?.nombre);
            window.location.href = 'dashboard.html';
        } catch (e) {
            if (errorEl) {
                errorEl.textContent = e.message;
                errorEl.style.display = 'block';
            }
        } finally {
            UI.setLoading(btn, false);
        }
    }

    async initDashboard() {
        // Mobile menu toggle
        this.initMobileMenu();

        // Sidebar toggle
        this.initSidebarToggle();

        // Close the mobile sidebar before navigating to another page.
        document.querySelectorAll('[data-route]').forEach(link => {
            link.addEventListener('click', () => {
                if (window.innerWidth <= 1024) {
                    this.closeSidebar();
                }
            });
        });

        // Create buttons
        const createButtons = {
            'btn-create-mesa': () => window.mesasModule?.openCreateModal(),
            'btn-create-reserva': () => window.reservasModule?.openCreateModal(),
            'btn-create-categoria': () => window.categoriasModule?.openCreateModal(),
            'btn-create-producto': () => window.productosModule?.openCreateModal(),
            'btn-create-pedido': () => window.pedidosModule?.openCreateModal()
        };

        Object.entries(createButtons).forEach(([id, handler]) => {
            document.getElementById(id)?.addEventListener('click', handler);
        });

        // Refresh dashboard
        document.getElementById('btn-refresh-dashboard')?.addEventListener('click', () => {
            window.dashboardStats?.load();
            UI.showInfo('Actualizando dashboard...');
        });

        // Logout buttons (sidebar only)
        document.getElementById('btn-logout-sidebar')?.addEventListener('click', () => window.auth?.logout());

        // Check auth and load
        this.checkAuthAndLoadDashboard();
    }

    initMobileMenu() {
        // Create mobile menu button if not exists
        if (!document.getElementById('mobile-menu-btn')) {
            const header = document.querySelector('.top-header');
            if (header) {
                const btn = document.createElement('button');
                btn.id = 'mobile-menu-btn';
                btn.className = 'mobile-menu-btn';
                btn.innerHTML = `
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="3" y1="12" x2="21" y2="12"></line>
                        <line x1="3" y1="6" x2="21" y2="6"></line>
                        <line x1="3" y1="18" x2="21" y2="18"></line>
                    </svg>
                `;
                btn.style.display = 'none';
                btn.onclick = () => this.toggleSidebar();
                header.querySelector('.header-left')?.prepend(btn);
            }
        }
    }

    initSidebarToggle() {
        const sidebar = document.querySelector('.sidebar');
        const overlay = document.querySelector('.sidebar-overlay');
        
        if (overlay) {
            overlay.addEventListener('click', () => this.closeSidebar());
        }

        // Check localStorage for collapsed state
        const collapsed = localStorage.getItem('sidebarCollapsed') === 'true';
        if (collapsed) {
            document.querySelector('.sidebar')?.classList.add('collapsed');
        }
    }

    toggleSidebar() {
        const sidebar = document.querySelector('.sidebar');
        const overlay = document.querySelector('.sidebar-overlay');
        
        if (sidebar) {
            sidebar.classList.toggle('open');
        }
        
        if (overlay) {
            overlay.classList.toggle('show');
        }
    }

    closeSidebar() {
        document.querySelector('.sidebar')?.classList.remove('open');
        document.querySelector('.sidebar-overlay')?.classList.remove('show');
    }

    async checkAuthAndLoadDashboard() {
        const isValid = await window.auth?.validateSession();
        if (!isValid) {
            window.location.href = 'index.html';
            return;
        }
        
        const user = window.auth?.getUser();
        const sidebarUserName = document.getElementById('sidebar-user-name');
        const sidebarUserRole = document.getElementById('sidebar-user-role');
        
        if (user) {
            // Sidebar user info
            if (sidebarUserName) sidebarUserName.textContent = user.nombre;
            if (sidebarUserRole) sidebarUserRole.textContent = user.rol;
        }
        
        const currentPage = window.location.pathname.split('/').pop().replace(/\.html$/, '');
        const legacyRoute = currentPage === 'dashboard' ? window.location.hash.slice(1) : '';
        this.navigate(legacyRoute || currentPage || 'dashboard');
    }

    navigate(route) {
        const validRoutes = ['dashboard', 'mesas', 'reservas', 'categorias', 'productos', 'pedidos'];
        if (!validRoutes.includes(route)) route = 'dashboard';
        
        if (route !== 'dashboard' && !window.auth?.isAuthenticated()) {
            window.location.href = 'index.html';
            return;
        }

        const view = document.getElementById(`view-${route}`);
        if (!view) {
            window.location.href = `${route}.html`;
            return;
        }

        // Update active nav link
        document.querySelectorAll('[data-route]').forEach(link => {
            link.classList.toggle('active', link.dataset.route === route);
        });

        // Show/hide views
        document.querySelectorAll('.view').forEach(view => {
            view.style.display = 'none';
            view.classList.remove('active');
        });

        view.style.display = 'block';
        view.classList.add('active');

        this.currentRoute = route;

        // Close mobile menu
        this.closeSidebar();

        // Update page title
        const titles = {
            dashboard: 'Panel de Control',
            mesas: 'Gestión de Mesas',
            reservas: 'Gestión de Reservas',
            categorias: 'Gestión de Categorías',
            productos: 'Gestión de Productos',
            pedidos: 'Gestión de Pedidos'
        };
        document.getElementById('page-title').textContent = titles[route] || 'Panel de Control';

        // Initialize module
        const modules = {
            dashboard: () => window.dashboardStats?.load(),
            mesas: () => window.mesasModule?.load(),
            reservas: () => window.reservasModule?.load(),
            categorias: () => window.categoriasModule?.load(),
            productos: () => window.productosModule?.load(),
            pedidos: () => window.pedidosModule?.load()
        };

        if (modules[route]) {
            modules[route]();
        }
    }
}

// Initialize on DOM ready
document.addEventListener('DOMContentLoaded', () => {
    window.app = new App();
});

// Handle hash changes
window.addEventListener('hashchange', () => {
    if (window.app) {
        const hash = window.location.hash.slice(1);
        if (hash && hash !== window.app.currentRoute) window.app.navigate(hash);
    }
});

// Handle window resize
window.addEventListener('resize', () => {
    if (window.innerWidth > 1024) {
        document.querySelector('.sidebar')?.classList.remove('open');
        document.querySelector('.sidebar-overlay')?.classList.remove('show');
    }
});