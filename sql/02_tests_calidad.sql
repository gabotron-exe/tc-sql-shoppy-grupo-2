-- ==========================================
-- TEST 1: Claves primarias duplicadas
-- ==========================================
SELECT id_categoria, COUNT(*) AS total
FROM Categorias
GROUP BY id_categoria
HAVING COUNT(*) > 1;

SELECT id_proveedor, COUNT(*) AS total
FROM Proveedores
GROUP BY id_proveedor
HAVING COUNT(*) > 1;

SELECT id_pieza, COUNT(*) AS total
FROM Piezas
GROUP BY id_pieza
HAVING COUNT(*) > 1;

SELECT id_suministro, COUNT(*) AS total
FROM Suministros
GROUP BY id_suministro
HAVING COUNT(*) > 1;


-- ==========================================
-- TEST 2: Campos vacíos o nulos
-- ==========================================
SELECT *
FROM Categorias
WHERE nombre IS NULL OR TRIM(nombre) = '';

SELECT *
FROM Proveedores
WHERE nombre IS NULL OR TRIM(nombre) = ''
   OR direccion IS NULL OR TRIM(direccion) = ''
   OR ciudad IS NULL OR TRIM(ciudad) = ''
   OR provincia IS NULL OR TRIM(provincia) = '';

SELECT *
FROM Piezas
WHERE nombre IS NULL OR TRIM(nombre) = ''
   OR cod_categoria IS NULL
   OR color IS NULL OR TRIM(color) = ''
   OR precio IS NULL;

SELECT *
FROM Suministros
WHERE cod_proveedor IS NULL
   OR cod_pieza IS NULL
   OR fecha IS NULL OR TRIM(fecha) = ''
   OR cantidad IS NULL;


-- ==========================================
-- TEST 3: Claves foráneas huérfanas
-- ==========================================
SELECT p.*
FROM Piezas p
LEFT JOIN Categorias c ON p.cod_categoria = c.id_categoria
WHERE c.id_categoria IS NULL;

SELECT s.*
FROM Suministros s
LEFT JOIN Proveedores pr ON s.cod_proveedor = pr.id_proveedor
WHERE pr.id_proveedor IS NULL;

SELECT s.*
FROM Suministros s
LEFT JOIN Piezas pi ON s.cod_pieza = pi.id_pieza
WHERE pi.id_pieza IS NULL;


-- ==========================================
-- TEST 4: Valores imposibles (precio, cantidad, fecha futura)
-- ==========================================
SELECT *
FROM Piezas
WHERE precio < 0;

SELECT *
FROM Suministros
WHERE cantidad <= 0;

SELECT *
FROM Suministros
WHERE DATE(fecha) > DATE('now');
