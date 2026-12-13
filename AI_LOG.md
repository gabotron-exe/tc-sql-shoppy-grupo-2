# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo:** Gabriel R., Marina M., Ludmila C. y Antonio D.

**Herramientas usadas:** ChatGPT y Claude

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

## Resumen por parte

Niveles: **0** sin IA · **1** consulta puntual, el trabajo es nuestro · **2** la IA escribe partes y las adaptamos · **3** casi todo lo escribe la IA

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | Gabriel | 1 | 1 - 3 | sí |
| II · Diseño del modelo | Marina | 1 | 1 | sí |
| II · Esquema SQL | Marina | 1 | 1 | sí |
| II · Datos sintéticos y tests | Ludmila | 2 | 12 - 15 | sí |
| III · BigQuery | Antonio | 2 | 12 | En parte |

## Registro de prompts

### Parte 1 · Prompt 1

- **Objetivo:** Comprobar la aplicación de un JOIN LEFT en el paso .
- **Prompt:** Esta consulta me está dando un DF vacío:
consulta("""
SELECT person_id, name
FROM get_fit_now_member
LEFT JOIN get_fit_now_check_in
    ON get_fit_now_check_in.membership_id = get_fit_now_member.person_id
    WHERE get_fit_now_check_in.check_in_date = '20180109' 
    AND get_fit_now_check_in.check_in_time > (SELECT get_fit_now_check_in.check_in_time FROM get_fit_now_check_in
        LEFT JOIN get_fit_now_member 
            ON get_fit_now_check_in.membership_id = get_fit_now_member.person_id)
    AND get_fit_now_check_in.check_out_time < (SELECT get_fit_now_check_in.check_out_time FROM get_fit_now_check_in
            LEFT JOIN get_fit_now_member 
                ON get_fit_now_check_in.membership_id = get_fit_now_member.person_id)
""")
Es una combinación de estas tres consultas que sí me arrojan un resultado final:consulta("SELECT id FROM get_fit_now_member WHERE person_id = 16371")
consulta("SELECT check_in_time, check_out_time FROM get_fit_now_check_in WHERE membership_id = '90081' AND check_in_date = '20180109'")
consulta("SELECT membership_id FROM get_fit_now_check_in WHERE check_in_date = '20180109' and check_out_time > '1600' and check_in_time < '1700'")
consulta("SELECT person_id, name FROM get_fit_now_member WHERE id = '48Z7A' OR id = '48Z55' OR id = '90081'").

- **Respuesta relevante:** Me dió varios queries presuponiendo algundos valores
- **Cambios:** Terminé usando la consulta que me dió la IA ya que no encontraba diferencias con la consulta que yo había escrito pero la mía daba un error que no logré corregir. Cabe destacar que la query que terminé escribiendo no es la misma que utilicé en el prompt ya que la fuí adaptando a medida que detectaba cosas a corregir.
- **Comprobación:** Se ejecutó la consulta y dió el resultado esperado.
- **Decisión propia:** Aplicarlo tal cual me lo dió la IA, ya que no encontré diferencias entre mi query final y la sugerencia de la IA pero mi query no funcionaba y no pude determinar por qué "(': near "c_2": syntax error)".

### Parte 2 · Prompt 1

- **Objetivo:** Contrastar alternativas de clave primaria en la tabla intermedia Suministros.
- **Prompt:** “Para la tabla intermedia Suministros entre Proveedores y Piezas, había pensado usar una clave primaria compuesta (cod_proveedor, cod_pieza, fecha y cantidad)o crear un código textual de lote tipo LOT-ACME-TOR-01. ¿Qué inconvenientes tienen estas opciones frente a usar un ID numérico propio?”

- **Respuesta relevante:** la clave compuesta (cod_proveedor, cod_pieza, fecha, cantidad) no garantiza unicidad absoluta si un mismo proveedor envía la misma pieza dos veces en el mismo día con la misma cantidad. Respecto al código textual tipo LOT-ACME-TOR-01, introduce redundancia (repitiendo datos del proveedor y la pieza ya presentes en las claves foráneas) y  es mucho más limpio y escalable usar un identificador entero autoincremental (id_suministro), pensando también en futuras ampliaciones donde ese ID pueda servir como clave foránea (por ejemplo, en una futura tabla Devoluciones).

- **Cambios:**Descarté tanto la clave compuesta como el código de lote textual en Suministros y definí id_suministro (INTEGER PRIMARY KEY) como clave primaria subrogada en el diagrama ER y en sql/01_esquema.sql.

- **Comprobación:** Verifiqué que con id_suministro como clave primaria (y sin restricción UNIQUE sobre (cod_proveedor, cod_pieza, fecha)) el esquema cumple 1FN, 2FN y 3FN, evita duplicar información del proveedor o la pieza y permite registrar múltiples entregas legítimas el mismo día.

- **Decisión propia:** Mantener id_suministro como identificador único de cada entrega en Suministros, dejando cod_proveedor y cod_pieza únicamente como claves foráneas hacia Proveedores y Piezas.

### Parte 2 · Prompt 1

- **Objetivo:** Detectar por qué fallaba la consulta de evolución mensual en el notebook y sacar el nombre exacto de la columna de fecha en la base de datos sin ir a ciegas.
- **Prompt:** Tengo un OperationalError: no such column: fecha_suministro en la consulta mensual de Suministros en SQLite. ¿Cómo compruebo las columnas reales de la tabla y corrijo el strftime?

- **Respuesta relevante:** Me indicó ejecutar PRAGMA table_info(Suministros); para inspeccionar el esquema real de la tabla y sustituir fecha_suministro por el nombre real dentro de strftime('%Y-%m', ...).
- **Cambios:** Cambié el nombre de la columna en la consulta q_mensual de fecha_suministro a fecha (que es como estaba definida en el esquema).
- **Comprobación:** Ejecuté PRAGMA table_info(Suministros) en una celda temporal, verifiqué que la columna se llamaba fecha (TEXT)
- **Decisión propia:** probé la consulta corregida comprobando que devolvía la tabla mensual sin errores y luego eliminé la celda temporal para dejar el notebook limpio antes de subirlo.

### Parte 3 · Prompt 1

- **Objetivo:** Interpretar los resultados de los tests de calidad tras la primera carga.
- **Prompt:**  “me ha devuelto esto: 3136 filas · SELECT ‘categorias’... / 0 filas ... / 4 filas · WITH conteos AS (”

- **Respuesta relevante:** Diagnosticó una carga doble. 3136 = 6 + 30 + 100 + 3000, el total de filas de SQLite, así que cada fila estaba repetida. El cuadre mostraba diferencias positivas en las 4 tablas, y los tests de huérfanos, vacíos y valores imposibles daban 0 porque duplicar filas no crea esos problemas. Propuso confirmarlo con COUNT(*) y recargar.
- **Cambios:** Vacié las tablas volviendo a ejecutar 01_tablas.sql y cargué una sola vez. Ahora ejecuto 01_tablas.sql antes de cada carga, porque la carga añade filas.
- **Comprobación:** SELECT COUNT(*) FROM shoppy.suministros dio 6000 (confirmó la carga doble). Tras recargar, la vista base devolvió 3000 filas, igual que SQLite.
- **Decisión propia:** Mantener el test de claves duplicadas y el cuadre de filas como controles fijos, porque fueron los que detectaron el error. BigQuery no avisa por sí solo.