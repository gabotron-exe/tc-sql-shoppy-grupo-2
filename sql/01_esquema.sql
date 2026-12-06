DROP TABLE IF EXISTS Suministros;
DROP TABLE IF EXISTS Piezas;
DROP TABLE IF EXISTS Categorias;
DROP TABLE IF EXISTS Proveedores;

CREATE TABLE Proveedores (
    id_proveedor INTEGER PRIMARY KEY,
    nombre TEXT NOT NULL,
    direccion TEXT NOT NULL,
    ciudad TEXT NOT NULL,
    provincia TEXT NOT NULL
);

CREATE TABLE Categorias (
    id_categoria INTEGER PRIMARY KEY,
    nombre TEXT NOT NULL
);

CREATE TABLE Piezas (
    id_pieza INTEGER PRIMARY KEY,
    nombre TEXT NOT NULL,
    cod_categoria INTEGER NOT NULL,
    color TEXT NOT NULL,
    precio NUMERIC NOT NULL CHECK (precio >= 0),
    CONSTRAINT fk_piezas_categoria
        FOREIGN KEY (cod_categoria) REFERENCES Categorias(id_categoria)
);

CREATE TABLE Suministros (
    id_suministro INTEGER PRIMARY KEY,
    cod_proveedor INTEGER NOT NULL,
    cod_pieza INTEGER NOT NULL,
    fecha TEXT NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    CONSTRAINT fk_suministros_proveedor
        FOREIGN KEY (cod_proveedor) REFERENCES Proveedores(id_proveedor),
    CONSTRAINT fk_suministros_pieza
        FOREIGN KEY (cod_pieza) REFERENCES Piezas(id_pieza)
);