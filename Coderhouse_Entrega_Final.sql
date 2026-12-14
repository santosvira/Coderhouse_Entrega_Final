USE RetailVentas;
GO

SELECT COUNT(*) AS total_registros,
       COUNT(*) - COUNT(Cantidad) AS cantidad_vacia,
       COUNT(*) - COUNT(MontoTotal) AS monto_vacio
FROM dbo.stg_ventas;


SELECT TransactionID, COUNT(*) AS veces
FROM dbo.stg_ventas
GROUP BY TransactionID
HAVING COUNT(*) > 1;
GO
DROP TABLE IF EXISTS dbo.ventas;
DROP TABLE IF EXISTS dbo.clientes;
DROP TABLE IF EXISTS dbo.productos;
GO
CREATE TABLE dbo.clientes (
    id_cliente VARCHAR(10) NOT NULL PRIMARY KEY, nombre NVARCHAR(100) NOT NULL, email VARCHAR(150) NULL,
    pais NVARCHAR(50) NOT NULL, ciudad NVARCHAR(80) NOT NULL, segmento NVARCHAR(20) NOT NULL, fecha_registro DATE NOT NULL);
CREATE TABLE dbo.productos (
    id_producto VARCHAR(10) NOT NULL PRIMARY KEY, nombre_producto NVARCHAR(100) NOT NULL,
    categoria NVARCHAR(50) NOT NULL, subcategoria NVARCHAR(50) NOT NULL, precio_unitario DECIMAL(10,2) NOT NULL);
CREATE TABLE dbo.ventas (
    id_venta INT NOT NULL PRIMARY KEY,
    id_transaccion VARCHAR(15) NOT NULL,
    id_cliente VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES dbo.clientes(id_cliente),
    id_producto VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES dbo.productos(id_producto),
    fecha_compra DATE NOT NULL, cantidad INT NOT NULL, total_venta DECIMAL(12,2) NOT NULL, medio_pago NVARCHAR(30) NOT NULL);
GO
INSERT INTO dbo.clientes (id_cliente, nombre, email, pais, ciudad, segmento, fecha_registro)
SELECT CustomerID, Nombre, Email, [País], Ciudad, Segmento, CAST(FechaRegistro AS DATE)
FROM dbo.stg_clientes;

INSERT INTO dbo.productos (id_producto, nombre_producto, categoria, subcategoria, precio_unitario)
SELECT ProductID, Nombre_Producto, [Categoría], [SubCategoría], CAST(PrecioUnitario AS DECIMAL(10,2))
FROM dbo.stg_productos;

INSERT INTO dbo.ventas (id_venta, id_transaccion, id_cliente, id_producto, fecha_compra, cantidad, total_venta, medio_pago)
SELECT
    ROW_NUMBER() OVER (ORDER BY s.FechaCompra, s.TransactionID) AS id_venta,
    s.TransactionID, s.CustomerID, s.ProductID,
    CAST(s.FechaCompra AS DATE),
    CASE WHEN s.Cantidad IS NULL THEN CAST(ROUND(s.MontoTotal / p.precio_unitario, 0) AS INT)
         ELSE s.Cantidad END,
    CASE WHEN s.MontoTotal IS NULL THEN s.Cantidad * p.precio_unitario
         ELSE CAST(s.MontoTotal AS DECIMAL(12,2)) END,
    s.MedioPago
FROM dbo.stg_ventas s
JOIN dbo.productos p ON p.id_producto = s.ProductID;
GO

SELECT COUNT(*) AS ventas_cargadas,
       COUNT(*) - COUNT(cantidad) AS cantidad_vacia,
       COUNT(*) - COUNT(total_venta) AS monto_vacio,
       MIN(fecha_compra) AS primera_venta, MAX(fecha_compra) AS ultima_venta,
       SUM(total_venta) AS facturacion_total
FROM dbo.ventas;




USE RetailVentas;
GO
SELECT c.nombre AS nombre_cliente,
       v.fecha_compra,
       v.total_venta
FROM dbo.ventas v
JOIN dbo.clientes c ON c.id_cliente = v.id_cliente
WHERE v.fecha_compra >= DATEADD(DAY, -29, (SELECT MAX(fecha_compra) FROM dbo.ventas))
ORDER BY v.fecha_compra DESC;



SELECT SUM(total_venta) FROM dbo.ventas;

UPDATE dbo.productos SET precio_unitario = precio_unitario / 100;
SELECT MAX(precio_unitario) FROM dbo.productos; 