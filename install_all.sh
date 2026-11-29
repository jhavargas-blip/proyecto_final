#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================"
echo "Instalando dependencias Composer (4 microservicios)"
echo "============================================"

for service in ms-auth ms-reservas ms-productos ms-pedidos; do
    echo "[*] Instalando $service..."
    cd "$BASE_DIR/backend/$service"
    composer install --no-interaction --prefer-dist --optimize-autoloader
    echo "✓ $service listo"
done

echo ""
echo "============================================"
echo "¡Todas las dependencias instaladas!"
echo "============================================"
echo ""
echo "Pasos siguientes:"
echo "1. Iniciar MySQL (XAMPP: sudo /opt/lampp/lampp startmysql)"
echo "2. Ejecutar: mysql -u root < database_setup.sql"
echo "3. Copiar .env.example a .env en cada microservicio"
echo "3. Configurar credenciales BD en .env si es necesario"
echo ""
echo "Ejemplo:"
echo "  cp backend/ms-auth/.env.example backend/ms-auth/.env"
echo "  cp backend/ms-reservas/.env.example backend/ms-reservas/.env"
echo "  cp backend/ms-productos/.env.example backend/ms-productos/.env"
echo "  cp backend/ms-pedidos/.env.example backend/ms-pedidos/.env"