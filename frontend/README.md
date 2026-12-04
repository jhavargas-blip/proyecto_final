# Frontend - Yad Restaurante

Aplicación frontend desarrollada con HTML5, CSS3 y JavaScript Vanilla (ES6+) para el sistema de gestión de reservas y pedidos del restaurante Yad.

## Características

- **Páginas HTML independientes** para cada operación, con navegación compartida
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

`js/api.js` ya apunta a `http://localhost:8001`–`8004`. Al ejecutar `start_all.bat` desde la carpeta raíz del repositorio no es necesario editar esas URLs.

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
frontend/
├── index.html          # Inicio de sesión
├── dashboard.html      # Panel principal
├── mesas.html          # Gestión de mesas
├── reservas.html       # Gestión de reservas
├── pedidos.html        # Gestión de pedidos
├── productos.html      # Gestión de productos
├── categorias.html     # Gestión de categorías
├── css/
│   ├── index.css       # Estilos de inicio de sesión
│   └── dashboard.css   # Estilos del panel
├── js/
│   ├── api.js          # Cliente API centralizado
│   ├── app.js          # Inicialización y navegación entre páginas
│   ├── auth.js         # Autenticación
│   ├── categorias.js
│   ├── mesas.js
│   ├── pedidos.js
│   ├── productos.js
│   ├── reservas.js
│   └── ui.js           # Utilidades de interfaz
└── README.md
```

## Inicio Rápido

Desde la carpeta raíz del proyecto descargado desde GitHub:

1. Inicia MySQL desde XAMPP Control Panel.
2. Ejecuta `install_all.bat` para instalar Composer y crear los archivos `.env`. Si MySQL esta activo, el instalador ofrece importar `db/database_setup.sql`; evita repetir esa importacion si ya hay datos.
3. Ejecuta `start_all.bat` para iniciar o reutilizar los cuatro servicios y el frontend.
4. Abre `http://localhost:8080`.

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