# Yad - Sistema Web de Reservas y Pedidos

## Arquitectura
```
proyecto_final/
├── backend/                    # 4 microservicios independientes
│   ├── load_env.php
│   ├── ms-auth/                # Autenticación
│   ├── ms-reservas/            # Mesas y reservas
│   ├── ms-productos/           # Categorías y productos
│   └── ms-pedidos/             # Pedidos y detalles
├── db/
│   └── database_setup.sql      # Esquema y datos de prueba
├── docs/                       # Índice de documentación
├── frontend/                   # SPA Vanilla JS
│   ├── css/
│   ├── js/
│   ├── index.html
│   └── dashboard.html
└── scripts/                    # Instalación y arranque
```

## Tecnologías
- **Backend:** PHP 8+, Slim Framework 4, Eloquent ORM, MySQL
- **Frontend:** HTML5, CSS3, JavaScript Vanilla (ES6+)
- **Auth:** Token simple en BD (sin JWT)
- **Comunicación:** REST API + fetch()

## Requisitos
- Windows con PHP 8+ (PHP incluido en XAMPP es compatible)
- Composer 2+
- MySQL; XAMPP es la opcion recomendada

## Instalación Rápida

1. Descarga el repositorio desde GitHub o clonalo en el equipo.
2. Instala XAMPP y Composer 2. En XAMPP Control Panel, inicia MySQL.
3. Ejecuta `install_all.bat` una vez. Instala las dependencias Composer de los cuatro servicios y crea sus `.env` sin sobrescribir una configuracion existente.
4. Si MySQL esta activo, el instalador pregunta si deseas importar `db/database_setup.sql`. En una instalacion nueva acepta; si ya hay datos, selecciona `N` para evitar repetir datos de ejemplo.
5. Ejecuta `start_all.bat`. Si faltan dependencias o `.env`, los prepara, inicia los servicios disponibles y abre el frontend.
6. Abre `http://localhost:8080`.

El arranque detecta PHP en el `PATH` o en XAMPP (`C:\xampp`, `D:\xampp`, `E:\xampp` o `F:\xampp`); Composer debe estar instalado y disponible en el `PATH`. Tambien puedes definir `XAMPP_HOME`. Si MySQL usa credenciales distintas de las de ejemplo, responde `N` a la primera importacion, ajusta `DB_HOST`, `DB_USER` y `DB_PASS` en los cuatro archivos `.env` y ejecuta `install_all.bat` de nuevo. El arranque no detiene procesos que ya ocupen los puertos.

Para iniciar directamente con un solo clic, ejecuta `INICIAR_PROYECTO.bat`; es un acceso al mismo flujo de `start_all.bat`.

## URLs
| Servicio | URL |
|----------|-----|
| Login | `http://localhost:8080/index.html` |
| Dashboard | `http://localhost:8080/dashboard.html` |
| ms-auth | `http://localhost:8001` |
| ms-reservas | `http://localhost:8002` |
| ms-productos | `http://localhost:8003` |
| ms-pedidos | `http://localhost:8004` |

## Credenciales Demo
| Usuario | Contraseña | Rol |
|---------|------------|-----|
| `admin` | `admin123` | administrador |
| `empleado` | `empleado123` | empleado |

## Endpoints Principales
```
ms-auth:       POST /login, POST /logout, GET /validate, GET /me
ms-reservas:   CRUD /mesas, CRUD /reservas, PATCH /mesas/{id}/estado, PATCH /reservas/{id}/cancelar
ms-productos:  CRUD /categorias, CRUD /productos, GET /productos/buscar
ms-pedidos:    CRUD /pedidos, POST /pedidos/{id}/productos, PATCH /pedidos/{id}/estado
```

## Documentación Detallada
- [Índice de documentación](docs/README.md)
- `backend/ms-auth/README.md`
- `backend/ms-reservas/README.md`
- `backend/ms-productos/README.md`
- `backend/ms-pedidos/README.md`
- `frontend/README.md`

## Estructura de BD (4 bases)
- `ms_auth_db` → usuarios
- `ms_reservas_db` → mesas, reservas
- `ms_productos_db` → categorias, productos
- `ms_pedidos_db` → pedidos, detalles_pedidos

## Health Checks
```bash
curl http://localhost:8001/health
curl http://localhost:8002/health
curl http://localhost:8003/health
curl http://localhost:8004/health
```

## Licencia
Proyecto educativo - Examen Práctico Desarrollo Web