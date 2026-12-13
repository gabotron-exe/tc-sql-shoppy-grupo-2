-- 04_tests_calidad.sql · Tests de calidad de la carga en BigQuery
-- El notebook imprime cuantas filas devuelve cada consulta.
-- Tests 1 y 2: 0 filas = todo correcto (cada fila devuelta es un problema).
-- Test 3: devuelve siempre 4 filas, filas debe ser igual a esperadas_sqlite.
-- Test 4: informativo, devuelve 1 fila con el rango de fechas.

-- 1) Claves primarias duplicadas (BigQuery no las hace cumplir)
SELECT 'categorias' AS tabla, id_categoria AS id, COUNT(*) AS veces
FROM shoppy.categorias GROUP BY id_categoria HAVING COUNT(*) > 1
UNION ALL
SELECT 'proveedores', id_proveedor, COUNT(*)
FROM shoppy.proveedores GROUP BY id_proveedor HAVING COUNT(*) > 1
UNION ALL
SELECT 'piezas', id_pieza, COUNT(*)
FROM shoppy.piezas GROUP BY id_pieza HAVING COUNT(*) > 1
UNION ALL
SELECT 'suministros', id_suministro, COUNT(*)
FROM shoppy.suministros GROUP BY id_suministro HAVING COUNT(*) > 1;

-- 2) Claves foraneas huerfanas (referencian algo que no existe)
SELECT 'piezas.cod_categoria' AS relacion, p.id_pieza AS id
FROM shoppy.piezas AS p
LEFT JOIN shoppy.categorias AS c ON c.id_categoria = p.cod_categoria
WHERE c.id_categoria IS NULL
UNION ALL
SELECT 'suministros.cod_proveedor', s.id_suministro
FROM shoppy.suministros AS s
LEFT JOIN shoppy.proveedores AS pr ON pr.id_proveedor = s.cod_proveedor
WHERE pr.id_proveedor IS NULL
UNION ALL
SELECT 'suministros.cod_pieza', s.id_suministro
FROM shoppy.suministros AS s
LEFT JOIN shoppy.piezas AS p ON p.id_pieza = s.cod_pieza
WHERE p.id_pieza IS NULL;

-- 3) Cuadre de filas con SQLite (30, 6, 100 y 3000 segun data/shoppy.db)
SELECT 'categorias' AS tabla, COUNT(*) AS filas, 6 AS esperadas_sqlite FROM shoppy.categorias
UNION ALL
SELECT 'proveedores', COUNT(*), 30 FROM shoppy.proveedores
UNION ALL
SELECT 'piezas', COUNT(*), 100 FROM shoppy.piezas
UNION ALL
SELECT 'suministros', COUNT(*), 3000 FROM shoppy.suministros;

-- 4) Cobertura de fechas (las consultas piden 2025 y el 30/11/2026)
SELECT
  MIN(fecha) AS primera_fecha,
  MAX(fecha) AS ultima_fecha
FROM shoppy.suministros;