-- 1) Los cinco proveedores con mas importe suministrado en 2025
SELECT
  id_proveedor,
  proveedor,
  ROUND(SUM(importe), 2) AS importe_2025
FROM shoppy.vw_resumen_mensual_proveedor
WHERE EXTRACT(YEAR FROM mes) = 2025
GROUP BY id_proveedor, proveedor
ORDER BY importe_2025 DESC
LIMIT 5;

-- 2) Unidades suministradas por categoria y año
SELECT
  categoria,
  EXTRACT(YEAR FROM fecha) AS anio,
  SUM(cantidad)            AS unidades
FROM shoppy.vw_suministros_detalle
GROUP BY categoria, anio
ORDER BY categoria, anio;

-- 3) Las diez piezas de riesgo (un unico proveedor) con mas unidades
SELECT
  id_pieza,
  pieza,
  categoria,
  unico_proveedor,
  unidades_totales
FROM shoppy.vw_riesgo_proveedor_unico
ORDER BY unidades_totales DESC
LIMIT 10;

-- 4) Las diez piezas con mas dias sin suministro a 30/11/2026
SELECT
  id_pieza,
  ANY_VALUE(pieza)                                      AS pieza,
  MAX(fecha)                                            AS ultimo_suministro,
  DATE_DIFF(DATE '2026-11-30', MAX(fecha), DAY)         AS dias_sin_suministro
FROM shoppy.vw_suministros_detalle
WHERE fecha <= DATE '2026-11-30'
GROUP BY id_pieza
ORDER BY dias_sin_suministro DESC
LIMIT 10;

-- 5) Proveedor principal (mas importe) de cada categoria
-- WHERE TRUE: QUALIFY exige WHERE, GROUP BY o HAVING en la misma consulta
-- ROW_NUMBER desempata de forma arbitraria si hay dos proveedores con el mismo importe
WITH por_categoria AS (
  SELECT
    categoria,
    id_proveedor,
    ANY_VALUE(proveedor) AS proveedor,
    SUM(importe)         AS importe
  FROM shoppy.vw_suministros_detalle
  GROUP BY categoria, id_proveedor
)
SELECT
  categoria,
  proveedor,
  ROUND(importe, 2) AS importe
FROM por_categoria
WHERE TRUE
QUALIFY ROW_NUMBER() OVER (PARTITION BY categoria ORDER BY importe DESC) = 1
ORDER BY categoria;