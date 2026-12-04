-- ============================================
-- BASES DE DATOS - SISTEMA RESTAURANTE XYZ
-- ============================================

CREATE DATABASE IF NOT EXISTS ms_auth_db;
CREATE DATABASE IF NOT EXISTS ms_reservas_db;
CREATE DATABASE IF NOT EXISTS ms_productos_db;
CREATE DATABASE IF NOT EXISTS ms_pedidos_db;

-- ============================================
-- MICROSERVICIO: ms-auth
-- ============================================
USE ms_auth_db;

CREATE TABLE IF NOT EXISTS usuarios (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    rol ENUM('administrador', 'empleado') NOT NULL,
    token VARCHAR(255) NULL,
    sesion_activa BOOLEAN DEFAULT FALSE,
    estado ENUM('activo', 'inactivo') DEFAULT 'activo',
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
);

INSERT IGNORE INTO usuarios (nombre, correo, usuario, contrasena, rol, token, sesion_activa, estado, created_at, updated_at) VALUES
('Administrador General', 'admin@restaurante.com', 'admin', 'admin123', 'administrador', NULL, FALSE, 'activo', NOW(), NOW()),
('Empleado Restaurante', 'empleado@restaurante.com', 'empleado', 'empleado123', 'empleado', NULL, FALSE, 'activo', NOW(), NOW());

-- ============================================
-- MICROSERVICIO: ms-reservas
-- ============================================
USE ms_reservas_db;

CREATE TABLE IF NOT EXISTS mesas (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero VARCHAR(20) NOT NULL UNIQUE,
    capacidad INT NOT NULL,
    estado ENUM('disponible', 'reservada', 'ocupada', 'fuera_servicio') DEFAULT 'disponible',
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS reservas (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_cliente VARCHAR(150) NOT NULL,
    telefono_cliente VARCHAR(30) NOT NULL,
    cantidad_personas INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    observaciones TEXT NULL,
    estado ENUM('pendiente', 'confirmada', 'cancelada', 'finalizada') DEFAULT 'pendiente',
    mesa_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_reservas_mesas FOREIGN KEY (mesa_id) REFERENCES mesas(id)
);

INSERT IGNORE INTO mesas (numero, capacidad, estado, created_at, updated_at) VALUES
('MESA-1', 2, 'ocupada', NOW(), NOW()),
('MESA-2', 4, 'disponible', NOW(), NOW()),
('MESA-3', 6, 'disponible', NOW(), NOW()),
('MESA-4', 8, 'disponible', NOW(), NOW());

INSERT IGNORE INTO reservas (nombre_cliente, telefono_cliente, cantidad_personas, fecha, hora, observaciones, estado, mesa_id, created_at, updated_at) VALUES
('Carlos Ramirez', '3001234567', 4, '2027-06-10', '19:00:00', 'Reserva familiar', 'confirmada', 2, NOW(), NOW());

-- ============================================
-- MICROSERVICIO: ms-productos
-- ============================================
USE ms_productos_db;

CREATE TABLE IF NOT EXISTS categorias (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS productos (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT NULL,
    precio DECIMAL(10,2) NOT NULL,
    disponible BOOLEAN DEFAULT TRUE,
    categoria_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_productos_categorias FOREIGN KEY (categoria_id) REFERENCES categorias(id)
);

INSERT IGNORE INTO categorias (nombre, descripcion, created_at, updated_at) VALUES
('Entradas', 'Productos de entrada', NOW(), NOW()),
('Bebidas', 'Bebidas frías y calientes', NOW(), NOW()),
('Platos fuertes', 'Platos principales', NOW(), NOW()),
('Postres', 'Productos dulces', NOW(), NOW());

INSERT IGNORE INTO productos (nombre, descripcion, precio, disponible, categoria_id, created_at, updated_at) VALUES
('Hamburguesa Especial', 'Hamburguesa con queso y tocineta', 28000, TRUE, 3, NOW(), NOW()),
('Limonada Natural', 'Bebida natural de limón', 8000, TRUE, 2, NOW(), NOW()),
('Cheesecake', 'Postre de queso', 12000, TRUE, 4, NOW(), NOW());

-- ============================================
-- MICROSERVICIO: ms-pedidos
-- ============================================
USE ms_pedidos_db;

CREATE TABLE IF NOT EXISTS pedidos (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    mesa_id BIGINT UNSIGNED NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado ENUM('pendiente', 'en_preparacion', 'entregado', 'pagado', 'cancelado') DEFAULT 'pendiente',
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
);

CREATE TABLE IF NOT EXISTS detalles_pedidos (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    pedido_id BIGINT UNSIGNED NOT NULL,
    producto_id BIGINT UNSIGNED NOT NULL,
    nombre_producto VARCHAR(150) NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_detalles_pedidos_pedidos FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
);

INSERT IGNORE INTO pedidos (mesa_id, fecha, hora, subtotal, total, estado, created_at, updated_at) VALUES
(1, '2027-06-10', '20:00:00', 36000, 36000, 'pendiente', NOW(), NOW());

INSERT IGNORE INTO detalles_pedidos (pedido_id, producto_id, nombre_producto, cantidad, precio_unitario, subtotal, created_at, updated_at) VALUES
(1, 1, 'Hamburguesa Especial', 1, 28000, 28000, NOW(), NOW()),
(1, 2, 'Limonada Natural', 1, 8000, 8000, NOW(), NOW());