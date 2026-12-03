// ============================================
// APP - Router SPA + Inicialización
// ============================================

class App {
    constructor() {
        this.currentRoute = 'dashboard';
        this.sidebarCollapsed = false;
        this.init();
    }

    init() {
        // Detectar en qué página estamos
        const isLoginPage = window.location.pathname.includes('index.html') || window.location.pathname.endsWith('/');
        const isDashboardPage = window.location.pathname.includes('dashboard.html');

        if (isLoginPage) {
            this.initLoginPage();
        } else if (isDashboardPage) {
            this.initDashboard();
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

    initDashboard() {
        // Mobile menu toggle
        this.initMobileMenu();

        // Sidebar toggle
        this.initSidebarToggle();

        // Navigation
        document.querySelectorAll('[data-route]').forEach(link => {
            link.addEventListener('click', (e) => {
                e.preventDefault();
                this.navigate(link.dataset.route);
                // Close sidebar on mobile after navigation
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

        // Logout buttons
        document.getElementById('btn-logout')?.addEventListener('click', () => window.auth?.logout());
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
                btn.innerHTML = '☰';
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
        const navAuth = document.getElementById('nav-auth');
        const userInfo = document.getElementById('user-info');
        const sidebarUserName = document.getElementById('sidebar-user-name');
        const sidebarUserRole = document.getElementById('sidebar-user-role');
        const sidebarUserAvatar = document.getElementById('sidebar-user-avatar');
        const userAvatar = document.getElementById('user-avatar');
        const userName = document.getElementById('user-name');
        
        if (user) {
            // Header user info
            if (userInfo && navAuth) {
                const nombre = user.nombre.length > 20 ? user.nombre.substring(0, 18) + '...' : user.nombre;
                userInfo.textContent = `${nombre} (${user.rol})`;
                navAuth.style.display = 'flex';
            }
            
            // Sidebar user info
            if (sidebarUserName) sidebarUserName.textContent = user.nombre;
            if (sidebarUserRole) sidebarUserRole.textContent = user.rol;
            if (sidebarUserAvatar) sidebarUserAvatar.textContent = user.nombre.charAt(0).toUpperCase();
            
            // Header user menu
            if (userAvatar) userAvatar.textContent = user.nombre.charAt(0).toUpperCase();
            if (userName) userName.textContent = user.nombre;
            
            // Show user menu
            document.getElementById('user-menu')?.style.setProperty('display', 'flex', 'important');
        }
        
        const hash = window.location.hash.slice(1) || 'dashboard';
        this.navigate(hash);
    }

    navigate(route) {
        const validRoutes = ['dashboard', 'mesas', 'reservas', 'categorias', 'productos', 'pedidos'];
        if (!validRoutes.includes(route)) route = 'dashboard';
        
        if (route !== 'dashboard' && !window.auth?.isAuthenticated()) {
            window.location.href = 'index.html';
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

        const view = document.getElementById(`view-${route}`);
        if (view) {
            view.style.display = 'block';
            view.classList.add('active');
        }

        this.currentRoute = route;
        window.location.hash = route;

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
    if (window.app && window.location.pathname.includes('dashboard.html')) {
        const hash = window.location.hash.slice(1);
        if (hash) window.app.navigate(hash);
    }
});

// Handle window resize
window.addEventListener('resize', () => {
    if (window.innerWidth > 1024) {
        document.querySelector('.sidebar')?.classList.remove('open');
        document.querySelector('.sidebar-overlay')?.classList.remove('show');
    }
});