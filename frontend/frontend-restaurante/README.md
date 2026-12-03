# Frontend - Yad Restaurante

Aplicación frontend desarrollada con HTML5, CSS3 y JavaScript Vanilla (ES6+) para el sistema de gestión de reservas y pedidos del restaurante Yad.

## Características

- **SPA (Single Page Application)** con routing basado en hash
- **Autenticación** con tokens simples (login/logout/validación)
- **Interfaz responsive** (mobile-first)
- **Dashboard** con estadísticas en tiempo real y gráficos
- **CRUD completo** para Mesas, Reservas, Categorías, Productos y Pedidos
- **Validación** cliente y servidor
- **Notificaciones** toast (éxito, error, warning, info)

## Requisitos

- Navegador moderno (ES6+ support)
- Servidor web (Apache/Nginx) o PHP Built-in Server
- Backend corriendo en puertos 8001-8004 (ver configuración)

## Configuración

### 1. Configurar API_BASE (js/api.js)

**Opción A: Apache (XAMPP) - Rutas completas**
```javascript
const API_BASE = {
    auth: 'http://localhost/proyecto_final/backend/ms-auth/public',
    reservas: 'http://localhost/proyecto_final/backend/ms-reservas/public',
    productos: 'http://localhost/proyecto_final/backend/ms-productos/public',
    pedidos: 'http://localhost/proyecto_final/backend/ms-pedidos/public'
};
```

**Opción B: PHP Built-in Server (puertos separados)**
```javascript
const API_BASE = {
    auth: 'http://localhost:8001',
    reservas: 'http://localhost:8002',
    productos: 'http://localhost:8003',
    pedidos: 'http://localhost:8004'
};
```

### 2. Credenciales de prueba
| Usuario | Contraseña | Rol |
|---------|------------|-----|
| `admin` | `admin123` | Administrador |
| `empleado` | `empleado123` | Empleado |

## Endpoints API

### Autenticación (ms-auth: 8001)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/login` | Iniciar sesión |
| POST | `/logout` | Cerrar sesión |
| GET | `/validate` | Validar token |
| GET | `/me` | Info usuario actual |
| GET | `/usuarios` | Listar usuarios |
| POST | `/usuarios` | Crear usuario |
| PUT | `/usuarios/{id}` | Actualizar usuario |
| DELETE | `/usuarios/{id}` | Eliminar usuario |

### Mesas (ms-reservas: 8002)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/mesas` | Listar mesas |
| GET | `/mesas/{id}` | Obtener mesa |
| POST | `/mesas` | Crear mesa |
| PUT | `/mesas/{id}` | Actualizar mesa |
| PATCH | `/mesas/{id}/estado` | Cambiar estado |
| DELETE | `/mesas/{id}` | Eliminar mesa |

### Reservas (ms-reservas: 8002)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/reservas` | Listar reservas |
| GET | `/reservas/buscar` | Buscar reservas (fecha, cliente, estado) |
| GET | `/reservas/{id}` | Obtener reserva |
| POST | `/reservas` | Crear reserva |
| PUT | `/reservas/{id}` | Actualizar reserva |
| PATCH | `/reservas/{id}/cancelar` | Cancelar reserva |
| DELETE | `/reservas/{id}` | Eliminar reserva |

### Categorías (ms-productos: 8003)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/categorias` | Listar categorías |
| GET | `/categorias/{id}` | Obtener categoría |
| POST | `/categorias` | Crear categoría |
| PUT | `/categorias/{id}` | Actualizar categoría |
| DELETE | `/categorias/{id}` | Eliminar categoría |

### Productos (ms-productos: 8003)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/productos` | Listar productos |
| GET | `/productos/buscar` | Buscar productos (categoría, disponible, nombre) |
| GET | `/productos/{id}` | Obtener producto |
| POST | `/productos` | Crear producto |
| PUT | `/productos/{id}` | Actualizar producto |
| DELETE | `/productos/{id}` | Eliminar producto |

### Pedidos (ms-pedidos: 8004)
| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/pedidos` | Listar pedidos |
| GET | `/pedidos/buscar` | Buscar pedidos (estado, mesa, fecha) |
| GET | `/pedidos/{id}` | Obtener pedido con detalles |
| POST | `/pedidos` | Crear pedido con productos |
| PUT | `/pedidos/{id}` | Actualizar pedido |
| PATCH | `/pedidos/{id}/estado` | Cambiar estado |
| POST | `/pedidos/{id}/productos` | Agregar producto al pedido |
| PUT | `/pedidos/{id}/productos/{detalle_id}` | Modificar cantidad |
| DELETE | `/pedidos/{id}/productos/{detalle_id}` | Quitar producto |
| DELETE | `/pedidos/{id}` | Eliminar pedido |

## Autenticación

El frontend maneja automáticamente:
- **Login**: POST `/login` → guarda token en localStorage
- **Token**: Se envía automáticamente en header `Authorization: Bearer <token>`
- **Validación**: Verifica token al cargar dashboard
- **Logout**: Invalida token en servidor y limpia localStorage

### Formato de respuesta login exitoso:
```json
{
  "id": 1,
  "nombre": "Administrador General",
  "correo": "admin@restaurante.com",
  "usuario": "admin",
  "rol": "administrador",
  "token": "abc123..."
}
```

## Estructura del Proyecto

```
frontend-restaurante/
├── index.html          # Login page
├── dashboard.html      # Dashboard SPA
├── css/
│   ├── index.css       # Estilos login
│   └── dashboard.css   # Estilos dashboard
├── js/
│   ├── api.js          # Cliente API centralizado
│   ├── auth.js         # Módulo autenticación
│   ├── ui.js           # Utilidades UI (toast, modals, tablas)
│   ├── app.js          # Router SPA + init
│   ├── mesas.js        # Módulo mesas
│   ├── reservas.js     # Módulo reservas
│   ├── categorias.js   # Módulo categorías
│   ├── productos.js    # Módulo productos
│   ├── pedidos.js      # Módulo pedidos
│   ├── dashboard-stats.js  # Estadísticas dashboard
│   └── app.js          # Router principal
├── css/
│   ├── index.css
│   └── dashboard.css
└── assets/
```

## Inicio Rápido

### Opción A: Apache (XAMPP) - Recomendado para producción
1. Iniciar Apache y MySQL en XAMPP Control Panel
2. Configurar `httpd.conf`: `LoadModule rewrite_module` + `AllowOverride All`
3. Acceder: `http://localhost/proyecto_final/frontend/frontend-restaurante/index.html`

### Opción B: PHP Built-in Server (Desarrollo rápido)
```bash
# Terminal 1 - Auth
cd backend/ms-auth/public && php -S localhost:8001

# Terminal 2 - Reservas
cd backend/ms-reservas/public && php -S localhost:8002

# Terminal 3 - Productos
cd backend/ms-productos/public && php -S localhost:8003

# Terminal 4 - Pedidos
cd backend/ms-pedidos/public && php -S localhost:8004

# Terminal 5 - Frontend
cd frontend/frontend-restaurante && php -S localhost:8080
```
Luego editar `js/api.js` para usar puertos 8001-8004.

### Credenciales de prueba
- **Admin**: `admin` / `admin123`
- **Empleado**: `empleado` / `empleado123`

## Estructura de Commits

Formato obligatorio:
```bash
git commit -m "usuario: [descripción del cambio]"
# Ejemplo: git commit -m "leonardo: [Fix login - Agregar ui.js en index.html]"
```

## 📁 .gitignore
```
vendor/
composer.lock
.env
*.log
node_modules/
dist/
build/
.env.local
.idea/
.vscode/
*.swp
*.swo
.DS_Store
Thumbs.db
```

## Licencia
Proyecto educativo - Examen Práctico Desarrollo Web