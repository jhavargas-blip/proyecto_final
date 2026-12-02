#!/bin/bash
set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_step() {
    echo -e "\n${BLUE}[$1/6] $2${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}   INSTALADOR COMPLETO - RESTAURANTE XYZ (Linux/Mac)${NC}"
echo -e "${BLUE}   Instala dependencias + Base de Datos + Configuración${NC}"
echo -e "${BLUE}============================================================${NC}\n"

# ============================================================
# VERIFICAR REQUISITOS
# ============================================================
print_step "1" "Verificando prerequisitos..."

command -v php >/dev/null 2>&1 || { print_error "PHP no encontrado. Instala PHP 8.1+"; exit 1; }
PHP_VERSION=$(php -r "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION;")
if (( $(echo "$PHP_VERSION < 8.1" | bc -l) )); then
    print_warning "PHP version antigua detectada ($PHP_VERSION). Se recomienda 8.1+"
fi

command -v composer >/dev/null 2>&1 || { print_error "Composer no encontrado. Instala: https://getcomposer.org/download/"; exit 1; }

command -v mysql >/dev/null 2>&1 || { print_warning "mysql no en PATH. Asegúrate que MySQL/MariaDB esté instalado."; }

print_success "Prerequisitos OK"

# ============================================================
# INSTALAR DEPENDENCIAS COMPOSER
# ============================================================
print_step "2" "Instalando dependencias Composer (4 microservicios)"

SERVICES=("ms-auth" "ms-reservas" "ms-productos" "ms-pedidos")
for i in "${!SERVICES[@]}"; do
    SERVICE="${SERVICES[$i]}"
    echo -e "\n[2.$((i+1))/4] Instalando $SERVICE..."
    cd "$BASE_DIR/backend/$SERVICE"
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
    if [ $? -ne 0 ]; then
        print_error "ERROR en $SERVICE"
        exit 1
    fi
    print_success "$SERVICE listo"
done

echo -e "\n${GREEN}✓ Todas las dependencias instaladas${NC}"

# ============================================================
# CREAR ARCHIVOS .ENV
# ============================================================
print_step "3" "Configurando archivos .env"

for SERVICE in "${SERVICES[@]}"; do
    ENV_FILE="$BASE_DIR/backend/$SERVICE/.env"
    EXAMPLE_FILE="$BASE_DIR/backend/$SERVICE/.env.example"
    if [ ! -f "$ENV_FILE" ] && [ -f "$EXAMPLE_FILE" ]; then
        cp "$EXAMPLE_FILE" "$ENV_FILE"
        print_success "$SERVICE/.env creado"
    elif [ -f "$ENV_FILE" ]; then
        print_warning "$SERVICE/.env ya existe (se omite)"
    else
        print_warning "No se encuentra $EXAMPLE_FILE"
    fi
done

# ============================================================
# CREAR BASES DE DATOS EN MYSQL
# ============================================================
print_step "4" "Creando bases de datos en MySQL/MariaDB"

# Verificar conexión MySQL
print_step "4.1" "Verificando conexión MySQL..."
if ! mysql -u root -e "SELECT 1;" >/dev/null 2>&1; then
    print_error "No se puede conectar a MySQL"
    echo "Posibles causas:"
    echo "  - MySQL/MariaDB no está corriendo"
    echo "  - Usuario root sin password (default) o password diferente"
    echo "  - Puerto 3306 ocupado"
    echo ""
    echo "Solución:"
    echo "  1. Inicia MySQL/MariaDB: sudo systemctl start mysql  (o mariadb)"
    echo "  2. Verifica: mysql -u root -p -e 'SELECT 1;'"
    echo "  3. Vuelve a ejecutar este instalador"
    exit 1
fi
print_success "Conexión MySQL OK"

print_step "4.2" "Creando bases de datos..."
mysql -u root -e "
    CREATE DATABASE IF NOT EXISTS ms_auth_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE DATABASE IF NOT EXISTS ms_reservas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE DATABASE IF NOT EXISTS ms_productos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE DATABASE IF NOT EXISTS ms_pedidos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
"
if [ $? -ne 0 ]; then
    print_error "Error creando bases de datos"
    exit 1
fi
print_success "Bases de datos creadas"

# ============================================================
# EJECUTAR SCRIPT SQL
# ============================================================
print_step "5" "Ejecutando script SQL (tablas + datos de prueba)"

SQL_FILE="$BASE_DIR/database_setup.sql"
if [ ! -f "$SQL_FILE" ]; then
    print_error "No se encuentra database_setup.sql"
    exit 1
fi

mysql -u root < "$SQL_FILE"
if [ $? -ne 0 ]; then
    print_error "Error ejecutando script SQL"
    echo "Ejecuta manualmente: mysql -u root < $SQL_FILE"
    exit 1
fi
print_success "Tablas y datos de prueba creados"

# ============================================================
# VERIFICAR INSTALACIÓN
# ============================================================
print_step "6" "Verificando instalación"

echo -e "\nVerificando vendor/ en microservicios..."
for SERVICE in "${SERVICES[@]}"; do
    if [ -f "$BASE_DIR/backend/$SERVICE/vendor/autoload.php" ]; then
        print_success "$SERVICE/vendor"
    else
        print_error "$SERVICE/vendor FALTA"
    fi
done

echo -e "\nVerificando archivos .env..."
for SERVICE in "${SERVICES[@]}"; do
    if [ -f "$BASE_DIR/backend/$SERVICE/.env" ]; then
        print_success "$SERVICE/.env"
    else
        print_warning "$SERVICE/.env no existe"
    fi
done

echo -e "\nVerificando bases de datos..."
mysql -u root -e "SHOW DATABASES LIKE 'ms_%';" 2>/dev/null

# ============================================================
# RESUMEN FINAL
# ============================================================
echo -e "\n${BLUE}============================================================${NC}"
echo -e "${GREEN}   ✅ INSTALACIÓN COMPLETADA EXITOSAMENTE${NC}"
echo -e "${BLUE}============================================================${NC}\n"

echo -e "${YELLOW}PRÓXIMOS PASOS:${NC}\n"

echo "1. CONFIGURAR SERVIDOR WEB:"
echo "   Opción A - Apache/Nginx (recomendado producción):"
echo "     - Configura virtual hosts apuntando a backend/*/public"
echo "     - Habilita mod_rewrite / rewrite rules"
echo ""
echo "   Opción B - PHP Built-in Server (desarrollo rápido):"
echo "     cd backend/ms-auth/public      && php -S localhost:8001"
echo "     cd backend/ms-reservas/public  && php -S localhost:8002"
echo "     cd backend/ms-productos/public && php -S localhost:8003"
echo "     cd backend/ms-pedidos/public   && php -S localhost:8004"
echo ""

echo "2. VERIFICAR HEALTH CHECKS:"
echo "   curl http://localhost:8001/health"
echo "   curl http://localhost:8002/health"
echo "   curl http://localhost:8003/health"
echo "   curl http://localhost:8004/health"
echo ""

echo "3. ACCEDER A LA APP:"
echo "   Frontend:  http://localhost/proyecto_final/frontend/frontend-restaurante/index.html"
echo "   Dashboard: http://localhost/proyecto_final/frontend/frontend-restaurante/dashboard.html"
echo ""

echo "4. CREDENCIALES DEMO:"
echo "   Usuario: admin      | Password: admin123      (Administrador)"
echo "   Usuario: empleado   | Password: empleado123   (Empleado)"
echo ""

echo -e "${BLUE}============================================================${NC}"
echo -e "${GREEN}   ¡INSTALACIÓN COMPLETADA! 🎉${NC}"
echo -e "${BLUE}============================================================${NC}\n"