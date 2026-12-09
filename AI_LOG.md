# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo:** (nombres)

**Herramientas usadas:** (ChatGPT, Claude, Gemini, Copilot, el asistente de BigQuery... o ninguna)

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

## Resumen por parte

Niveles: **0** sin IA · **1** consulta puntual, el trabajo es nuestro · **2** la IA escribe partes y las adaptamos · **3** casi todo lo escribe la IA

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | Gabriel | 1 | 1 | sí |
| II · Diseño del modelo | Marina | | | |
| II · Esquema SQL | | | | |
| II · Datos sintéticos y tests | | | | |
| III · BigQuery | | | | |

## Registro de prompts

Copiad este bloque por cada prompt que haya influido en vuestro trabajo.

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
- **Cambios:** Terminé usando la consulta que me dió la IA ya que no encontraba diferencias con la consulta que yo había escrito pero la mía daba un error que no logré corregir. Cabe destacar que la query que terminé escribiendo no es la misma que utilicé en el prompt.
- **Comprobación:** Se ejecutó la consulta y dió el resultado esperado.
- **Decisión propia:** Aplicarlo tal cual, ya que no encontré diferencias entre mi query y la sugerencia de la IA pero mi query no funcionaba y no pude determinar por qué (': near "c_2": syntax error).
