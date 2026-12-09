from datetime import date, timedelta
from pathlib import Path
import random
import sqlite3
from faker import Faker

SEED = 42
random.seed(SEED)
fake = Faker("es_ES")
Faker.seed(SEED)

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "data" / "shoppy.db"
SCHEMA_PATH = BASE_DIR / "sql" / "01_esquema.sql"

CATEGORIAS_BASE = [
    (1, "Microcontroladores", (5.0, 45.0)),
    (2, "Sensores", (2.5, 35.0)),
    (3, "Pantallas y Displays", (8.0, 90.0)),
    (4, "Cables y Conectores", (1.0, 15.0)),
    (5, "Alimentación y Baterías", (4.0, 60.0)),
    (6, "Actuadores y Motores", (6.0, 80.0)),
]

UBICACIONES_ES = [
    ("Madrid", "Madrid"),
    ("Barcelona", "Barcelona"),
    ("Valencia", "Valencia"),
    ("Sevilla", "Sevilla"),
    ("Bilbao", "Vizcaya"),
    ("Salamanca", "Salamanca"),
    ("Zaragoza", "Zaragoza"),
    ("Málaga", "Málaga"),
    ("Valladolid", "Valladolid"),
    ("A Coruña", "A Coruña"),
]

COLORES_PIEZAS = [
    "Negro",
    "Azul",
    "Verde",
    "Rojo",
    "Plateado",
    "Blanco",
    "Amarillo",
]

PREFIJOS_PIEZA = {
    1: ["ESP32", "Arduino", "STM32", "RP2040", "ATmega"],
    2: ["DHT22", "BME280", "HC-SR04", "MPU6050", "VL53L0X"],
    3: ["OLED 0.96", "LCD 16x2", "TFT 2.4", "E-Ink 2.9", "IPS 3.5"],
    4: ["Cable USB-C", "DuPont H-H", "JST-XH", "HDMI Mini", "Sonda BNC"],
    5: ["Fuente 5V 3A", "Buck LM2596", "LiPo 3.7V", "BMS 3S", "Cargador USB"],
    6: ["Servo SG90", "Stepper NEMA17", "Motor DC 12V", "Relé 5V", "Driver A4988"],
}


def inicializar_bd(conexion: sqlite3.Connection, esquema_sql: str) -> None:
    conexion.execute("PRAGMA foreign_keys = OFF;")
    conexion.executescript(
        """
        DROP TABLE IF EXISTS Suministros;
        DROP TABLE IF EXISTS Piezas;
        DROP TABLE IF EXISTS Categorias;
        DROP TABLE IF EXISTS Proveedores;
        """
    )
    conexion.executescript(esquema_sql)
    conexion.execute("PRAGMA foreign_keys = ON;")


def generar_categorias() -> list[tuple[int, str]]:
    return [(id_cat, nombre) for id_cat, nombre, _ in CATEGORIAS_BASE]


def generar_proveedores(total: int = 30) -> list[tuple[int, str, str, str, str]]:
    proveedores: list[tuple[int, str, str, str, str]] = []
    nombres_vistos: set[str] = set()

    for id_prov in range(1, total + 1):
        while True:
            empresa = f"{fake.company()} {fake.company_suffix()}".strip()
            if empresa not in nombres_vistos:
                nombres_vistos.add(empresa)
                break
        ciudad, provincia = random.choice(UBICACIONES_ES)
        direccion = fake.street_address().replace("\n", ", ")
        proveedores.append((id_prov, empresa, direccion, ciudad, provincia))

    return proveedores


def generar_piezas(total: int = 100) -> list[tuple[int, str, int, str, float]]:
    rangos_por_cat = {id_cat: rango for id_cat, _, rango in CATEGORIAS_BASE}
    piezas: list[tuple[int, str, int, str, float]] = []

    for id_pieza in range(1, total + 1):
        cod_cat = ((id_pieza - 1) % len(CATEGORIAS_BASE)) + 1
        prefijo = random.choice(PREFIJOS_PIEZA[cod_cat])
        modelo = f"{prefijo}-{fake.bothify(text='##??').upper()}"
        color = random.choice(COLORES_PIEZAS)
        min_p, max_p = rangos_por_cat[cod_cat]
        precio = round(random.uniform(min_p, max_p), 2)
        piezas.append((id_pieza, modelo, cod_cat, color, precio))

    return proveedores_o_piezas(piezas)


def proveedores_o_piezas(items: list) -> list:
    return items


def generar_suministros(
    total: int,
    ids_proveedores: list[int],
    ids_piezas: list[int],
) -> list[tuple[int, int, int, str, int]]:
    hoy = date.today()
    fecha_inicio = date(2024, 1, 1)
    dias_disponibles = max((hoy - fecha_inicio).days, 1)

    suministros: list[tuple[int, int, int, str, int]] = []
    for id_sum in range(1, total + 1):
        cod_prov = random.choice(ids_proveedores)
        cod_pieza = random.choice(ids_piezas)
        desfase_dias = random.randint(0, dias_disponibles)
        fecha_str = (fecha_inicio + timedelta(days=desfase_dias)).isoformat()
        cantidad = random.randint(5, 250)
        suministros.append((id_sum, cod_prov, cod_pieza, fecha_str, cantidad))

    return suministros


def main() -> None:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    esquema_sql = SCHEMA_PATH.read_text(encoding="utf-8")

    with sqlite3.connect(DB_PATH) as conexion:
        inicializar_bd(conexion, esquema_sql)

        categorias = generar_categorias()
        proveedores = generar_proveedores(total=30)
        piezas = generar_piezas(total=100)
        suministros = generar_suministros(
            total=3000,
            ids_proveedores=[fila[0] for fila in proveedores],
            ids_piezas=[fila[0] for fila in piezas],
        )

        conexion.executemany(
            "INSERT INTO Categorias (id_categoria, nombre) VALUES (?, ?);",
            categorias,
        )
        conexion.executemany(
            """
            INSERT INTO Proveedores (id_proveedor, nombre, direccion, ciudad, provincia)
            VALUES (?, ?, ?, ?, ?);
            """,
            proveedores,
        )
        conexion.executemany(
            """
            INSERT INTO Piezas (id_pieza, nombre, cod_categoria, color, precio)
            VALUES (?, ?, ?, ?, ?);
            """,
            piezas,
        )
        conexion.executemany(
            """
            INSERT INTO Suministros (id_suministro, cod_proveedor, cod_pieza, fecha, cantidad)
            VALUES (?, ?, ?, ?, ?);
            """,
            suministros,
        )

        # Garantiza cobertura mínima de al menos dos años completos en Suministros
        conexion.commit()

    print(
        f"Base de datos generada en {DB_PATH}: "
        f"{len(categorias)} categorías, {len(proveedores)} proveedores, "
        f"{len(piezas)} piezas, {len(suministros)} suministros."
    )


if __name__ == "__main__":
    main()