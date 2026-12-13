# tc-sql-shoppy-grupo-2
# Team Challenge Shoppy Grupo 2

Repositorio del **Grupo 2** para el **Team Challenge 2** del bootcamp en Data Science de The Bridge 2026-2027

## Estructura del proyecto

```
tc-sql-shoppy/
├── 01_Murder_Mystery.ipynb         # Juego de detective donde se busca un asesino y su cómplice mediante consultas de SQL en distitnas tablas
├── 02_Modelo_Shoppy.ipynb          # Diseño de base de datos de una tienda ficticia donde se crea la estructura de la Base de Datos y se rellena con datos sintéticos. 
├── 03_Shoppy_BigQuery.ipynb        # Carga de la base de datos ficticia creada en el notebook anterior al gestor de datos en la nube BigQuery.
├── generar_datos.py                # Código generador de datos sintéticos replicables.
├── data/
│   ├── sql-murder-mystery.db       # Base de datos relacional donde conviven los datos necesarios para resolver el "Murder Mystery".
│   └── shoppy.db                   # Base de datos 
├── sql/
│   ├── 01_esquema.sql              # Consultas en SQL donde se crea la estructura de la base de datos de la parte 2 "Modelo Shoppy".
│   ├── 02_tests_calidad.sql        # Consultas en SQL utilizadas para validar la calidad de los datos y tablas generadas en la parte 2 "Modelo Shoppy".
│   └── bigquery/
│       ├── 01_tablas.sql           # Consultas en SQL donde se crean y suben las bases de datos a Big Query
│       ├── 02_vistas.sql           # Consultas en SQL
│       ├── 03_consultas.sql        # Consultas en SQL que buscan responder a las 5 preguntas principales enunciadas en la parte 3 "Shoppy Bigquery
│       └── 04_tests_calidad.sql    # Consultas en SQL utilizadas para validar la calidad de los datos y que estos hayan subido correctamente a Big Query
├── docs/modelo_shoppy.png          # Estructura de la base de datos Shoppy donde se visualizan las distintas tablas que la componen, sus columnas, tipos de datos y claves primarias y foraneas que las relacionan.
├── img/                            # Imágenes integradas en los notebooks.
├── AI_LOG.md                       # Registro individual del uso de la IA en las distintas partes del proyecto
├── README.md                       # Instrucciones e información relevante sobre el uso del repositorio.
├── pyproject.toml                  # Requisitos técnicos mínimos para el funcionamiento del repositorio.
└── uv.lock                         # Versiones y dependencias exactas.
```


## Proyecto BigQuery:

**Nombre del Proyecto:** shoppy-tc-grupo-2
**ID del Proyecto:** shoppy-tc-grupo-2

## Modelo entidad-relación de Shoppy

![Diagrama entidad-relación de Shoppy](docs/modelo_shoppy.png)


## Ejecución

Desde cada uno de los 3 Notebooks se ejecutan las celdas desde la primera hasta la última y se mostrarán los resultados correspondientes en el "output" de cada celda.

## Créditos

Proyecto realizado por el **Grupo 2** del Bootcamp de Data Science de The Bridge 2026-2027.

**Marina M., Gabriel R, Ludmila C y Antonio D.**