-- 1) Un lote por fila, con todo el contexto
CREATE OR REPLACE VIEW shoppy.vw_suministros_detalle AS
SELECT
  s.id_suministro,
  s.fecha,
  DATE_TRUNC(s.fecha, MONTH) AS mes,
  s.cod_proveedor AS id_proveedor,
  pr.nombre AS proveedor,
  pr.ciudad,
  pr.provincia,
  s.cod_pieza AS id_pieza,
  p.nombre AS pieza,
  p.color,
  c.nombre AS categoria,
  s.cantidad,
  p.precio,
  s.cantidad * p.precio AS importe
FROM shoppy.suministros AS s
JOIN shoppy.proveedores AS pr ON pr.id_proveedor = s.cod_proveedor
JOIN shoppy.piezas      AS p  ON p.id_pieza = s.cod_pieza
JOIN shoppy.categorias  AS c  ON c.id_categoria = p.cod_categoria;

-- 2) Un proveedor en un mes
CREATE OR REPLACE VIEW shoppy.vw_resumen_mensual_proveedor AS
SELECT
  mes,
  id_proveedor,
  ANY_VALUE(proveedor) AS proveedor,
  COUNT(*)             AS lotes,
  SUM(cantidad)        AS unidades,
  SUM(importe)         AS importe
FROM shoppy.vw_suministros_detalle
GROUP BY mes, id_proveedor;

-- 3) Piezas que solo nos sirve un proveedor
CREATE OR REPLACE VIEW shoppy.vw_riesgo_proveedor_unico AS
SELECT
  id_pieza,
  ANY_VALUE(pieza)     AS pieza,
  ANY_VALUE(categoria) AS categoria,
  ANY_VALUE(proveedor) AS unico_proveedor,
  SUM(cantidad)        AS unidades_totales,
  MAX(fecha)           AS ultimo_suministro
FROM shoppy.vw_suministros_detalle
GROUP BY id_pieza
HAVING COUNT(DISTINCT id_proveedor) = 1;