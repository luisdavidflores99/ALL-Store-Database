
# ===================== FASE 2 (CREACIÓN BD) =====================
# Se creó la base de datos con su nombre
# Se crearon las tablas aplicando las reglas de normalización.
# Todas las PK son AUTO_INCREMENT excepto las llaves compuestas.
# Se agregaron FK para unir clientes, productos, proveedores, compras y carritos.
# Se añadieron CHECK para validar datos como precio > 0.
# Se usaron ENUM para estados y métodos de pago para evitar errores del usuario.
# Se organizaron tablas puente para manejar relaciones muchos-a-muchos.

# ===================== PARA QUÉ SIRVE CADA TABLA =====================
# CATEGORIA: Clasifica los productos.
# CLIENTE: Guarda información del cliente.
# PRODUCTO: Lista de productos con precio, stock y categoría.
# PROVEEDOR: Datos comerciales de proveedores.
# PROVEEDOR_PRODUCTO: Relación proveedor–producto con precio y condiciones.
# DIRECCION: Direcciones del cliente (envío/factura).
# COMPRA: Encabezado general de una compra.
# DETALLE_COMPRA: Productos incluidos en cada compra.
# PAGO: Pagos recibidos por cada compra.
# CARRITO: Carrito del cliente antes de comprar.
# CARRITO_PRODUCTO: Productos agregados al carrito.
# INVENTARIO: Registro de entradas y salidas.
# RESENA: Opiniones y calificaciones de productos.

# ===================== DATOS =====================
# Se insertaron registros de categorías, productos, clientes y proveedores.
# Cada producto se conectó con uno o varios proveedores.
# Se registraron compras simuladas, con detalles y pagos reales.
# Las inserciones respetan llaves foráneas y el orden correcto.
# Los datos prueban cada módulo del sistema: ventas, compras, inventario, reseñas.

# ===================== CONSULTAS (FASE 2) =====================
# JOIN: Se usaron JOIN para unir clientes, compras, detalles, productos y categorías.
# GROUP BY / HAVING: Para obtener productos más vendidos y totales por categoría.
# WHERE: Para filtrar compras, productos con bajo stock y clientes activos.
# Funciones SUM, COUNT, AVG: Se obtuvieron totales de ventas y análisis de ingresos.
# Subconsultas: Productos sin stock, clientes sin compras, proveedores más usados.

# ===================== (FASE 3) TRANSACCIONES =====================
# Se recomienda usar transacciones cuando se registra una compra completa.
# Ejemplo de flujo:
#   1) Crear compra → 2) Insertar detalles → 3) Registrar pago → 4) Actualizar inventario.
# Si alguna parte falla, se realiza ROLLBACK.
# Esto evita que se reste inventario sin una compra válida.
# Útil para ventas, devoluciones y ajustes.

# ===================== (FASE 3) TRIGGERS Y PROCEDIMIENTOS =====================
# Se puede usar un trigger que reste inventario automáticamente al registrar detalle de compra.
# Otro trigger puede evitar eliminar clientes con compras activas.
# Procedimientos ayudan a automatizar:
#   - Registrar compras completas
#   - Actualizar estados
#   - Generar reportes de ventas y stock
# Reducen errores y hacen el sistema más rápido.










-- Fase 2 CREACIÓN DE BASE DE DATOS - Leydi Diaz
-- Crear la base de datos con las sentencias CREATE DATABASE y CREATE TABLE.
CREATE DATABASE Tienda_Onliness;
USE Tienda_Onliness;

CREATE TABLE Categoria (
    ID_categoria INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(40) NOT NULL UNIQUE,
    Descripcion TEXT
);

CREATE TABLE Cliente (
    ID_cliente INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(75) NOT NULL,
    Apellido VARCHAR(75) NOT NULL,
    Correo VARCHAR(100) NOT NULL UNIQUE,
    Contrasena VARCHAR(255) NOT NULL, 
    Telefono VARCHAR(13)
);

CREATE TABLE Producto (
    ID_producto INT AUTO_INCREMENT PRIMARY KEY,
    ID_categoria INT,
    Nombre_producto VARCHAR(100) NOT NULL UNIQUE,
    Precio DECIMAL(10,2) NOT NULL CHECK (Precio > 0),
    Cantidad INT NOT NULL CHECK (Cantidad >= 0),
    Descripcion TEXT,
    FOREIGN KEY (ID_categoria) REFERENCES Categoria(ID_categoria)
        ON DELETE RESTRICT 
);

CREATE TABLE Proveedor (
    ID_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(40) NOT NULL,
    Direccion TEXT,
    Telefono VARCHAR(13),
    Correo VARCHAR(100)
);

CREATE TABLE Proveedor_producto (
    ID_proveedor INT,
    ID_producto INT,
    Condiciones TEXT,
    Precio_compra DECIMAL(10,2),
    PRIMARY KEY (ID_proveedor, ID_producto),
    FOREIGN KEY (ID_proveedor) REFERENCES Proveedor(ID_proveedor)
        ON DELETE CASCADE, 
    FOREIGN KEY (ID_producto) REFERENCES Producto(ID_producto)
        ON DELETE CASCADE 
);

CREATE TABLE Direccion (
    ID_direccion INT AUTO_INCREMENT PRIMARY KEY,
    ID_cliente INT,
    Direccion TEXT,
    Tipo ENUM('Envio', 'Facturacion') NOT NULL,
    FOREIGN KEY (ID_cliente) REFERENCES Cliente(ID_cliente)
        ON DELETE CASCADE
);

CREATE TABLE Compra (
    ID_compra INT AUTO_INCREMENT PRIMARY KEY,
    ID_cliente INT,
    ID_direccion INT,
    Metodo ENUM('Tarjeta', 'Transferencia', 'Efectivo', 'PayPal') NOT NULL,
    Fecha DATE NOT NULL,
    Estado ENUM('Pendiente', 'Pagado', 'Cancelado') DEFAULT 'Pendiente',
    Total DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Total >= 0), 
    FOREIGN KEY (ID_cliente) REFERENCES Cliente(ID_cliente)
        ON DELETE RESTRICT, 
    FOREIGN KEY (ID_direccion) REFERENCES Direccion(ID_direccion)
        ON DELETE RESTRICT
);

CREATE TABLE Detalle_compra (
    ID_detalle INT AUTO_INCREMENT PRIMARY KEY,
    ID_compra INT,
    ID_producto INT,
    Cantidad INT CHECK (Cantidad > 0),
    Precio_unitario DECIMAL(10,2) NOT NULL CHECK (Precio_unitario >= 0),
    Subtotal DECIMAL(10,2) AS (Cantidad * Precio_unitario) STORED, 
    FOREIGN KEY (ID_compra) REFERENCES Compra(ID_compra)
        ON DELETE CASCADE, 
    FOREIGN KEY (ID_producto) REFERENCES Producto(ID_producto)
        ON DELETE RESTRICT 
);

CREATE TABLE Pago (
    ID_pago INT AUTO_INCREMENT PRIMARY KEY,
    ID_compra INT,
    Monto DECIMAL(10,2) NOT NULL CHECK (Monto > 0),
    Fecha DATE NOT NULL,
    Metodo_Pago ENUM('Tarjeta', 'Transferencia', 'Efectivo', 'PayPal') NOT NULL,
    FOREIGN KEY (ID_compra) REFERENCES Compra(ID_compra)
        ON DELETE CASCADE -- Añadido
);

CREATE TABLE Carrito (
    ID_carrito INT AUTO_INCREMENT PRIMARY KEY,
    ID_cliente INT,
    Fecha DATE NOT NULL,
    Estado ENUM('Activo', 'Comprado', 'Abandonado') DEFAULT 'Activo',
    FOREIGN KEY (ID_cliente) REFERENCES Cliente(ID_cliente)
        ON DELETE CASCADE 
);

CREATE TABLE Carrito_producto (
    ID_carrito INT,
    ID_producto INT,
    Cantidad INT NOT NULL CHECK (Cantidad > 0),
    PRIMARY KEY (ID_carrito, ID_producto),
    FOREIGN KEY (ID_carrito) REFERENCES Carrito(ID_carrito)
        ON DELETE CASCADE,
    FOREIGN KEY (ID_producto) REFERENCES Producto(ID_producto)
        ON DELETE CASCADE
);

CREATE TABLE Inventario (
    ID_inventario INT AUTO_INCREMENT PRIMARY KEY,
    ID_producto INT,
    Tipo ENUM('entrada', 'salida') NOT NULL,
    Cantidad INT NOT NULL CHECK (Cantidad > 0),
    Fecha DATE NOT NULL,
    FOREIGN KEY (ID_producto) REFERENCES Producto(ID_producto)
        ON DELETE CASCADE 
);

CREATE TABLE Resena (
    ID_resena INT AUTO_INCREMENT PRIMARY KEY,
    ID_cliente INT,
    ID_producto INT,
    Calificacion INT CHECK (Calificacion BETWEEN 1 AND 5),
    Comentario TEXT,
    Fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ID_cliente) REFERENCES Cliente(ID_cliente)
        ON DELETE CASCADE, 
    FOREIGN KEY (ID_producto) REFERENCES Producto(ID_producto)
        ON DELETE CASCADE 
);


-- Insertar al menos 20 registros distribuidos entre las tablas.

INSERT INTO Categoria (Nombre, Descripcion) VALUES
('Electrónica', 'Dispositivos electrónicos y accesorios tecnológicos'),
('Ropa', 'Prendas de vestir para todas las edades y estilos'),
('Hogar', 'Artículos para el hogar, muebles y decoración'),
('Deportes', 'Equipamiento deportivo y ropa para actividad física'),
('Libros', 'Libros educativos, novelas y literatura general'),
('Juguetes', 'Juguetes educativos y de entretenimiento'),
('Belleza', 'Productos de cuidado personal y cosméticos'),
('Alimentos', 'Productos alimenticios y bebidas no perecederas');

INSERT INTO Cliente (Nombre, Apellido, Correo, Contrasena, Telefono) VALUES
('Angel', 'Heredia', 'angel.heredia@gmail.com', '$2y$10$AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdef', '809-123-4567'),
('Luis', 'Flores', 'luis.flores@gmail.com', '$2y$10$BcDeFgHiJkLmNoPqRsTuVwXyZ1234567890abcdefg', '809-234-5678'),
('Leydi', 'Diaz', 'leydi.diaz@gmail.com', '$2y$10$CdEfGhIjKlMnOpQrStUvWxYz0123456789abcdefh', '809-345-6789'),
('Juan', 'Martínez', 'juan.martinez@gmail.com', '$2y$10$DeFgHiJkLmNoPqRsTuVwXyZ1234567890abcdefgh', '809-456-7890'),
('Laura', 'Hernández', 'laura.hernandez@gmail.com', '$2y$10$EfGhIjKlMnOpQrStUvWxYz0123456789abcdefghi', '809-567-8901'),
('Carlos', 'Ramírez', 'carlos.ramirez@gmail.com', '$2y$10$FgHiJkLmNoPqRsTuVwXyZ1234567890abcdefghij', '809-678-9012'),
('Ana', 'Torres', 'ana.torres@gmail.com', '$2y$10$GhIjKlMnOpQrStUvWxYz0123456789abcdefghijk', '809-789-0123'),
('Miguel', 'Sánchez', 'miguel.sanchez@gmail.com', '$2y$10$HiJkLmNoPqRsTuVwXyZ1234567890abcdefghijkl', '809-890-1234'),
('Sofía', 'García', 'sofia.garcia@gmail.com', '$2y$10$IjKlMnOpQrStUvWxYz0123456789abcdefghijklm', '809-901-2345'),
('Pedro', 'López', 'pedro.lopez@gmail.com', '$2y$10$JkLmNoPqRsTuVwXyZ1234567890abcdefghijklmn', '809-012-3456');

INSERT INTO Producto (ID_categoria, Nombre_producto, Precio, Cantidad, Descripcion) VALUES
(1, 'Laptop HP Pavilion', 850.00, 15, 'Laptop 15.6 pulgadas, 8GB RAM, 512GB SSD'),
(1, 'Smartphone Samsung Galaxy S23', 700.00, 25, 'Teléfono Android, 128GB, cámara 50MP'),
(1, 'Tablet Amazon Fire HD', 150.00, 30, 'Tablet 8 pulgadas, ideal para lectura'),
(2, 'Camiseta Básica Algodón', 12.50, 100, 'Camiseta unisex 100% algodón, varios colores'),
(2, 'Jeans Slim Fit Azul', 45.00, 50, 'Jeans ajustados, color azul oscuro'),
(3, 'Set de Ollas Antiadherentes', 89.99, 20, 'Set de 3 ollas con revestimiento antiadherente'),
(3, 'Lámpara de Mesa LED', 34.50, 35, 'Lámpara moderna con luz regulable'),
(4, 'Pelota de Fútbol Oficial', 29.99, 40, 'Pelota tamaño 5, material sintético'),
(4, 'Raqueta de Tenis Profesional', 120.00, 15, 'Raqueta ligera de fibra de carbono'),
(5, 'Cien Años de Soledad', 18.99, 60, 'Novela clásica de Gabriel García Márquez'),
(5, 'El Principito', 12.50, 80, 'Libro infantil filosófico'),
(6, 'Set de Bloques de Construcción', 45.00, 25, '200 piezas de construcción para niños'),
(7, 'Kit de Maquillaje Profesional', 65.00, 30, 'Set completo con 12 sombras y labiales'),
(8, 'Café Molido Premium', 15.99, 100, 'Café 100% arábica, tostado medio'),
(1, 'Auriculares Inalámbricos', 79.99, 40, 'Auriculares Bluetooth con cancelación de ruido'),
(2, 'Chaqueta Impermeable', 55.00, 35, 'Chaqueta para lluvia, unisex'),
(3, 'Juego de Toallas de Baño', 42.50, 25, 'Set de 4 toallas de algodón egipcio'),
(4, 'Cinta para Correr Plegable', 350.00, 8, 'Cinta de correr para casa, motor 2.5HP'),
(5, 'Diccionario Inglés-Español', 25.00, 45, 'Diccionario bilingüe completo'),
(6, 'Puzzle 1000 Piezas', 22.00, 30, 'Puzzle paisaje montañoso');

INSERT INTO Proveedor (Nombre, Direccion, Telefono, Correo) VALUES
('TechImport SA', 'Av. Tecnológica 123, Santo Domingo', '809-111-2222', 'ventas@techimport.com'),
('ModaExpress RD', 'Calle Moda 456, Santiago', '809-222-3333', 'contacto@modaexpress.com'),
('HogarTotal', 'Blvd. del Hogar 789, La Vega', '809-333-4444', 'info@hogartotal.com'),
('DeportesMax', 'Calle Deportiva 101, San Cristóbal', '809-444-5555', 'pedidos@deportesmax.com'),
('LibrosyMás', 'Av. Cultural 202, Puerto Plata', '809-555-6666', 'clientes@librosymas.com');

INSERT INTO Proveedor_producto (ID_proveedor, ID_producto, Condiciones, Precio_compra) VALUES
(1, 1, 'Garantía 1 año', 650.00),
(1, 2, 'Garantía 2 años', 550.00),
(1, 3, 'Sin garantía', 100.00),
(2, 4, 'Mínimo 50 unidades', 8.00),
(2, 5, 'Personalización disponible', 30.00),
(3, 6, 'Entrega gratuita', 65.00),
(3, 7, 'Cambio por defectos', 25.00),
(4, 8, 'Certificación oficial', 20.00),
(4, 9, 'Incluye funda', 85.00),
(5, 10, 'Edición especial', 12.00),
(5, 11, 'Tapa dura disponible', 8.00);

INSERT INTO Direccion (ID_cliente, Direccion, Tipo) VALUES
(1, 'Calle Principal #123, Azua', 'Envio'),
(1, 'Av. Comercial #456, Azua', 'Facturacion'),
(2, 'Calle Central #789, Santiago', 'Envio'),
(3, 'Av. Independencia #101, Santo Domingo', 'Envio'),
(3, 'Calle Sánchez #202, Santo Domingo', 'Facturacion'),
(4, 'Calle Duarte #303, Cibao', 'Envio'),
(5, 'Av. San Cristóbal #404, San Cristóbal', 'Envio'),
(6, 'Calle Principal #505, La Vega', 'Envio'),
(7, 'Av. del Puerto #606, Puerto Plata', 'Envio'),
(8, 'Calle Turística #707, Higüey', 'Envio');

INSERT INTO Compra (ID_cliente, ID_direccion, Metodo, Fecha, Estado, Total) VALUES
(1, 1, 'Tarjeta', '2025-01-15', 'Pagado', 850.00),
(2, 3, 'Transferencia', '2025-01-18', 'Pagado', 145.00),
(3, 4, 'PayPal', '2025-01-20', 'Pagado', 279.49),
(4, 6, 'Efectivo', '2025-01-22', 'Pendiente', 89.99),
(1, 1, 'Tarjeta', '2025-01-25', 'Pagado', 195.00),
(5, 7, 'Transferencia', '2025-01-28', 'Pagado', 700.00),
(6, 8, 'Tarjeta', '2025-02-01', 'Pagado', 175.50),
(7, 9, 'PayPal', '2025-02-03', 'Cancelado', 120.00),
(3, 4, 'Tarjeta', '2025-02-05', 'Pagado', 45.00),
(8, 10, 'Efectivo', '2025-02-08', 'Pendiente', 22.00);

INSERT INTO Detalle_compra (ID_compra, ID_producto, Cantidad, Precio_unitario) VALUES
(1, 1, 1, 850.00),
(2, 4, 3, 12.50),
(2, 5, 1, 45.00),
(2, 11, 2, 12.50),
(3, 3, 1, 150.00),
(3, 8, 1, 29.99),
(3, 14, 2, 15.99),
(4, 6, 1, 89.99),
(5, 16, 1, 55.00),
(5, 17, 2, 42.50),
(6, 2, 1, 700.00),
(7, 7, 3, 34.50),
(8, 9, 1, 120.00),
(9, 15, 1, 79.99),
(10, 20, 1, 22.00);

INSERT INTO Pago (ID_compra, Monto, Fecha, Metodo_Pago) VALUES
(1, 850.00, '2025-01-15', 'Tarjeta'),
(2, 145.00, '2025-01-18', 'Transferencia'),
(3, 279.49, '2025-01-20', 'PayPal'),
(5, 195.00, '2025-01-25', 'Tarjeta'),
(6, 700.00, '2025-01-28', 'Transferencia'),
(7, 175.50, '2025-02-01', 'Tarjeta'),
(9, 45.00, '2025-02-05', 'Tarjeta');

INSERT INTO Carrito (ID_cliente, Fecha, Estado) VALUES
(1, '2025-02-10', 'Activo'),
(2, '2025-02-09', 'Comprado'),
(3, '2025-02-08', 'Activo'),
(4, '2025-02-07', 'Abandonado'),
(5, '2025-02-06', 'Comprado'),
(6, '2025-02-05', 'Activo');

INSERT INTO Carrito_producto (ID_carrito, ID_producto, Cantidad) VALUES
(1, 10, 2),
(1, 13, 1),
(2, 2, 1),
(2, 15, 1),
(3, 4, 3),
(3, 5, 1),
(4, 18, 1),
(5, 7, 2),
(5, 8, 1),
(6, 11, 1),
(6, 19, 1);

INSERT INTO Inventario (ID_producto, Tipo, Cantidad, Fecha) VALUES
(1, 'entrada', 20, '2024-12-10'),
(1, 'salida', 5, '2025-01-15'),
(2, 'entrada', 30, '2024-12-12'),
(2, 'salida', 5, '2025-01-28'),
(4, 'entrada', 120, '2024-12-15'),
(4, 'salida', 25, '2025-01-18'),
(6, 'entrada', 25, '2024-12-18'),
(6, 'salida', 5, '2025-01-22'),
(14, 'entrada', 150, '2024-12-20'),
(14, 'salida', 10, '2025-01-20');

INSERT INTO Resena (ID_cliente, ID_producto, Calificacion, Comentario) VALUES
(1, 1, 5, 'Excelente laptop, muy rápida y buena para trabajo'),
(2, 4, 4, 'Buenas camisetas, calidad aceptable por el precio'),
(3, 3, 3, 'Tablet buena para el precio, pero la batería no dura mucho'),
(1, 6, 5, 'Ollas de excelente calidad, antiadherente perfecto'),
(4, 11, 5, 'Libro hermoso, mi hijo lo ama'),
(5, 2, 4, 'Buen teléfono, la cámara es espectacular'),
(6, 7, 2, 'Lámpara se dañó después de un mes de uso'),
(7, 9, 5, 'Raqueta profesional, muy ligera y resistente'),
(3, 14, 4, 'Café delicioso, aroma increíble'),
(8, 20, 5, 'Puzzle desafiante y entretenido');

-- 
-- CONSULTAS
-- 

## 1. JOIN (entre varias tablas) - Historial de compras con detalles
SELECT 
    c.ID_compra AS 'Nmero Compra',
    CONCAT(cl.Nombre, ' ', cl.Apellido) AS 'Cliente',
    p.Nombre_producto AS 'Producto',
    cat.Nombre AS 'Categoria',
    dc.Cantidad,
    dc.Precio_unitario AS 'Precio Unitario',
    dc.Subtotal AS 'Subtotal',
    c.Fecha AS 'Fecha Compra',
    c.Estado AS 'Estado Compra'
FROM Compra c
JOIN Cliente cl ON c.ID_cliente = cl.ID_cliente
JOIN Detalle_compra dc ON c.ID_compra = dc.ID_compra
JOIN Producto p ON dc.ID_producto = p.ID_producto
JOIN Categoria cat ON p.ID_categoria = cat.ID_categoria
WHERE c.Estado = 'Pagado'
ORDER BY c.Fecha DESC;

## 2. GROUP BY, HAVING - Productos mas vendidos por categoria
SELECT 
    cat.Nombre AS 'Categoria',
    p.Nombre_producto AS 'Producto',
    SUM(dc.Cantidad) AS 'total Vendido',
    SUM(dc.Subtotal) AS 'ingresos Totales',
    COUNT(DISTINCT c.ID_cliente) AS 'Clientes diferentes'
FROM Categoria cat
JOIN Producto p ON cat.ID_categoria = p.ID_categoria
JOIN Detalle_compra dc ON p.ID_producto = dc.ID_producto
JOIN Compra c ON dc.ID_compra = c.ID_compra
WHERE c.Estado = 'Pagado'
GROUP BY cat.ID_categoria, p.ID_producto, cat.Nombre, p.Nombre_producto
HAVING SUM(dc.Cantidad) > 1
ORDER BY SUM(dc.Subtotal) DESC;

## 3) Subconsultas - Clientes que gastaron mas que el promedio
SELECT 
    CONCAT(Nombre, ' ', Apellido) AS 'Cliente',
    Correo,
    (SELECT COUNT(*) FROM Compra WHERE ID_cliente = cl.ID_cliente AND Estado = 'Pagado') AS 'Compras Realizadas',
    (SELECT SUM(Total) FROM Compra WHERE ID_cliente = cl.ID_cliente AND Estado = 'Pagado') AS 'Total Gastado'
FROM Cliente cl
WHERE (SELECT SUM(Total) FROM Compra WHERE ID_cliente = cl.ID_cliente AND Estado = 'Pagado') > 
      (SELECT AVG(Total) FROM Compra WHERE Estado = 'Pagado')
ORDER BY (SELECT SUM(Total) FROM Compra WHERE ID_cliente = cl.ID_cliente AND Estado = 'Pagado') DESC;

## 4. Funciones de ventana - un top de productos por precio
SELECT 
    Nombre_producto AS 'Producto',
    Nombre AS 'Categoría',
    Precio,
    RANK() OVER (PARTITION BY p.ID_categoria ORDER BY Precio DESC) AS 'Top en categria',
    RANK() OVER (ORDER BY Precio DESC) AS 'Top Global'
FROM Producto p
JOIN Categoria c ON p.ID_categoria = c.ID_categoria
ORDER BY Precio DESC;

## 5. CTE  - Analisis de carritos de compra
WITH CarritosDetallados AS (
    SELECT 
        cr.ID_carrito,
        cr.Estado,
        cr.ID_cliente,
        COUNT(cp.ID_producto) AS Productos_en_Carrito,
        SUM(cp.Cantidad) AS Total_Items,
        SUM(cp.Cantidad * p.Precio) AS Valor_total
    FROM Carrito cr
    LEFT JOIN Carrito_producto cp ON cr.ID_carrito = cp.ID_carrito
    LEFT JOIN Producto p ON cp.ID_producto = p.ID_producto
    GROUP BY cr.ID_carrito, cr.Estado, cr.ID_cliente
)
SELECT 
    Estado AS Tipo_Carrito,
    COUNT(ID_carrito) AS Cantidad_Carritos,
    SUM(Productos_en_Carrito) AS Total_Productos,
    SUM(Total_Items) AS Total_Items,
    AVG(Valor_total) AS Valor_Promedio,
    SUM(Valor_total) AS Valor_Total_Todos
FROM CarritosDetallados
GROUP BY Estado;

## 6. analisis de pagos por metodo
SELECT 
    Metodo_Pago AS 'Metodo de Pago',
    COUNT(*) AS 'Numero de Pagos',
    SUM(Monto) AS 'Total Recaudado',
    AVG(Monto) AS 'Promedio por Pago',
    MIN(Monto) AS 'Pago Minimo',
    MAX(Monto) AS 'Pago Maximo'
FROM Pago
GROUP BY Metodo_Pago
ORDER BY SUM(Monto) DESC;



-- -- FASE 3: Transacciones y Operaciones Avanzadas
-- Luis David Flores Del Rosario
-- Base de datos: Tienda_Online

-- ============================================================
-- 1. TRANSACCIONES QUE AFECTAN DOS O MAS TABLAS
-- ============================================================

-- Ejemplo 1: Actualizar stock y registrar movimiento de inventario

START TRANSACTION;

-- actualizo el stock del producto 15 (resto 1 porque se vendio)
UPDATE Producto 
SET Cantidad = Cantidad - 1 
WHERE ID_producto = 15;

-- registro la salida en el inventario
INSERT INTO Inventario (ID_producto, Tipo, Cantidad, Fecha)
VALUES (15, 'salida', 1, CURDATE());

COMMIT;

-- verifico
SELECT Nombre_producto, Cantidad FROM Producto WHERE ID_producto = 15;


-- Ejemplo 2: Actualizar una compra y su pago

START TRANSACTION;

-- cambio el estado de una compra existente
UPDATE Compra 
SET Estado = 'Pagado' 
WHERE ID_compra = 4;

-- registro el pago de esa compra
INSERT INTO Pago (ID_compra, Monto, Fecha, Metodo_Pago)
VALUES (4, 89.99, CURDATE(), 'Efectivo');

COMMIT;

-- verifico
SELECT * FROM Compra WHERE ID_compra = 4;
SELECT * FROM Pago WHERE ID_compra = 4;


-- Ejemplo 3: Agregar resena y actualizar calificacion promedio (conceptual)

START TRANSACTION;

-- el cliente 5 deja una resena del producto 2
INSERT INTO Resena (ID_cliente, ID_producto, Calificacion, Comentario)
VALUES (5, 2, 5, 'Excelente telefono, muy rapido');

-- podria actualizar un campo de calificacion promedio en Producto
-- (si existiera esa columna)

COMMIT;

-- verifico
SELECT * FROM Resena WHERE ID_cliente = 5 AND ID_producto = 2;


-- ============================================================
-- 2. SIMULACION DE ERRORES CON ROLLBACK
-- ============================================================

-- Ejemplo 1: Intento actualizar un producto que no existe

START TRANSACTION;

-- intento actualizar el producto 9999 (no existe)
UPDATE Producto 
SET Precio = 100.00 
WHERE ID_producto = 9999;

-- como no existe, no se actualiza nada, hago rollback
ROLLBACK;

SELECT 'ROLLBACK: Producto no existe' AS Resultado;


-- Ejemplo 2: Intento eliminar una categoria que tiene productos

START TRANSACTION;

-- intento borrar la categoria 1 (Electronica)
-- pero tiene productos asociados, esto viola foreign key
DELETE FROM Categoria WHERE ID_categoria = 1;

-- da error de foreign key, cancelo
ROLLBACK;

SELECT 'ROLLBACK: No puedo borrar categoria con productos' AS Resultado;

-- verifico que la categoria sigue ahi
SELECT * FROM Categoria WHERE ID_categoria = 1;


-- Ejemplo 3: Intento insertar un pago con compra inexistente

START TRANSACTION;

-- intento registrar pago de compra que no existe (ID_compra = 9999)
INSERT INTO Pago (ID_compra, Monto, Fecha, Metodo_Pago)
VALUES (9999, 100.00, CURDATE(), 'Tarjeta');

-- error de foreign key, cancelo
ROLLBACK;

SELECT 'ROLLBACK: La compra no existe' AS Resultado;


-- ============================================================
-- 3. OPERACIONES DE CONJUNTOS
-- ============================================================

-- UNION: Nombres de clientes y proveedores

SELECT CONCAT(Nombre, ' ', Apellido) AS Nombre_Completo, 'Cliente' AS Tipo
FROM Cliente
UNION
SELECT Nombre AS Nombre_Completo, 'Proveedor' AS Tipo
FROM Proveedor
ORDER BY Tipo;


-- UNION ALL: Productos de varias categorias

SELECT Nombre_producto, 'Electronica' AS Categoria
FROM Producto
WHERE ID_categoria = 1
UNION ALL
SELECT Nombre_producto, 'Ropa' AS Categoria
FROM Producto
WHERE ID_categoria = 2
UNION ALL
SELECT Nombre_producto, 'Hogar' AS Categoria
FROM Producto
WHERE ID_categoria = 3
ORDER BY Categoria;


-- INTERSECT simulado: Productos que estan en compras Y en carritos

SELECT DISTINCT p.Nombre_producto
FROM Producto p
WHERE p.ID_producto IN (SELECT ID_producto FROM Detalle_compra)
  AND p.ID_producto IN (SELECT ID_producto FROM Carrito_producto);


-- EXCEPT simulado: Productos que se vendieron pero NO tienen resenas

SELECT DISTINCT p.Nombre_producto
FROM Producto p
WHERE p.ID_producto IN (SELECT ID_producto FROM Detalle_compra)
  AND p.ID_producto NOT IN (SELECT ID_producto FROM Resena);


-- UNION: Clientes con compras pagadas y clientes con compras pendientes

SELECT DISTINCT CONCAT(c.Nombre, ' ', c.Apellido) AS Cliente, 'Compra Pagada' AS Estado
FROM Cliente c
JOIN Compra co ON c.ID_cliente = co.ID_cliente
WHERE co.Estado = 'Pagado'
UNION
SELECT DISTINCT CONCAT(c.Nombre, ' ', c.Apellido) AS Cliente, 'Compra Pendiente' AS Estado
FROM Cliente c
JOIN Compra co ON c.ID_cliente = co.ID_cliente
WHERE co.Estado = 'Pendiente'
ORDER BY Cliente;


-- UNION: Todos los metodos de pago usados en compras y pagos

SELECT DISTINCT Metodo AS 'Metodo de Pago'
FROM Compra
UNION
SELECT DISTINCT Metodo_Pago
FROM Pago
ORDER BY 1;


-- ============================================================
-- VERIFICACIONES FINALES
-- ============================================================

-- ver cuantos productos hay por categoria
SELECT c.Nombre AS Categoria, COUNT(p.ID_producto) AS Total_Productos
FROM Categoria c
LEFT JOIN Producto p ON c.ID_categoria = p.ID_categoria
GROUP BY c.ID_categoria, c.Nombre
ORDER BY Total_Productos DESC;


-- clientes que mas han comprado
SELECT c.Nombre, c.Apellido, COUNT(co.ID_compra) AS Total_Compras
FROM Cliente c
JOIN Compra co ON c.ID_cliente = co.ID_cliente
WHERE co.Estado = 'Pagado'
GROUP BY c.ID_cliente, c.Nombre, c.Apellido
ORDER BY Total_Compras DESC
LIMIT 5;


-- productos mas caros
SELECT Nombre_producto, Precio
FROM Producto
ORDER BY Precio DESC
LIMIT 5;


-- FIN
SELECT '*** FASE 3 COMPLETADA ***' AS Resultado;
