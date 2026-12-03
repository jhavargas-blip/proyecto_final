# Yad - Sistema Web de Reservas y Pedidos

## Arquitectura
```
proyecto_final/
├── backend/                    # 4 Microservicios independientes
│   ├── ms-auth/               # Autenticación (login, token, sesión)
│   ├── ms-reservas/           # Mesas + Reservas
│   ├── ms-productos/          # Categorías + Productos
│   └── ms-pedidos/            # Pedidos + Detalles
└── frontend/
    └── frontend-restaurante/  # SPA Vanilla JS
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
3. Ejecuta `install_all.bat` una vez. Instala las dependencias Composer de los cuatro servicios, crea sus `.env` desde `.env.example` y configura las bases de datos.
4. Ejecuta `start_all.bat`. Si faltan dependencias o `.env`, los prepara y levanta los servicios y el frontend.
5. Abre `http://localhost:8080`.

El instalador detecta XAMPP en `C:\xampp`, `D:\xampp` o `E:\xampp`, o usa la variable `XAMPP_HOME`. Si MySQL tiene credenciales distintas de `root` sin contraseña, actualiza los archivos `.env` y la configuracion correspondiente del instalador antes de instalar.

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
- `backend/ms-auth/README.md`
- `backend/ms-reservas/README.md`
- `backend/ms-productos/README.md`
- `backend/ms-pedidos/README.md`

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