CREATE TABLE Ciudades (
    id_ciudad   VARCHAR(10)     NOT NULL,
    nombre      VARCHAR(100)    NOT NULL,
    latitud     NUMERIC(9,6)    NOT NULL,
    longitud    NUMERIC(9,6)    NOT NULL,
    CONSTRAINT pk_ciudades PRIMARY KEY (id_ciudad)
);

CREATE TABLE Hoteles (
    id_hotel    VARCHAR(10)     NOT NULL,
    nombre      VARCHAR(150)    NOT NULL    UNIQUE,
    direccion   VARCHAR(255)    NOT NULL,
    telefono    VARCHAR(20)     NOT NULL,
    descripcion VARCHAR(500),
    id_ciudad   VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_hoteles PRIMARY KEY (id_hotel),
    CONSTRAINT fk_hoteles_ciudad FOREIGN KEY (id_ciudad)
        REFERENCES Ciudades(id_ciudad)
);

CREATE TABLE Tipos_Habitacion (
    tipo             VARCHAR(50)     NOT NULL,
    costo_ta         NUMERIC(12,2)   NOT NULL    CHECK (costo_ta > 0),
    costo_tb         NUMERIC(12,2)   NOT NULL    CHECK (costo_tb > 0),
    metros_cuadrados NUMERIC(6,2)    NOT NULL    CHECK (metros_cuadrados > 0),
    tipo_camas       VARCHAR(50)     NOT NULL    CHECK (tipo_camas IN ('King', 'Queen', 'Twin', 'Single', 'Doble')),
    numero_camas     INTEGER         NOT NULL    CHECK (numero_camas > 0),
    tipo_vista       VARCHAR(50),
    CONSTRAINT pk_tipos_habitacion PRIMARY KEY (tipo)
);

CREATE TABLE Habitaciones (
    id_habitacion   VARCHAR(10)     NOT NULL,
    id_hotel        VARCHAR(10)     NOT NULL,
    numero          INTEGER         NOT NULL,
    tipo            VARCHAR(50)     NOT NULL,
    CONSTRAINT pk_habitaciones PRIMARY KEY (id_habitacion),
    CONSTRAINT uq_hotel_numero UNIQUE (id_hotel, numero),
    CONSTRAINT fk_habit_hotel FOREIGN KEY (id_hotel)
        REFERENCES Hoteles(id_hotel),
    CONSTRAINT fk_habit_tipo FOREIGN KEY (tipo)
        REFERENCES Tipos_Habitacion(tipo)
);

CREATE TABLE Comodidades (
    id_habitacion       VARCHAR2(10)    NOT NULL,
    aire_acondicionado  NUMBER(1) DEFAULT 0 NOT NULL CHECK (aire_acondicionado IN (0,1)),
    calefaccion         NUMBER(1) DEFAULT 0 NOT NULL CHECK (calefaccion IN (0,1)),
    television          NUMBER(1) DEFAULT 0 NOT NULL CHECK (television IN (0,1)),
    wifi                NUMBER(1) DEFAULT 0 NOT NULL CHECK (wifi IN (0,1)),
    minibar             NUMBER(1) DEFAULT 0 NOT NULL CHECK (minibar IN (0,1)),
    banio               NUMBER(1) DEFAULT 0 NOT NULL CHECK (banio IN (0,1)),
    CONSTRAINT pk_comodidades PRIMARY KEY (id_habitacion),
    CONSTRAINT fk_comodidades_habitacion FOREIGN KEY (id_habitacion)
        REFERENCES Habitaciones(id_habitacion)
);

CREATE TABLE Servicios (
    id_servicio VARCHAR(10)     NOT NULL,
    nombre      VARCHAR(150)    NOT NULL    UNIQUE,
    descripcion VARCHAR(500),
    CONSTRAINT pk_servicios PRIMARY KEY (id_servicio)
);

CREATE TABLE Servicios_Fijos (
    id_servicio VARCHAR(10)     NOT NULL,
    costo_fijo  NUMERIC(12,2)   NOT NULL    CHECK (costo_fijo >= 0),
    CONSTRAINT pk_servicios_fijos PRIMARY KEY (id_servicio),
    CONSTRAINT fk_sfijos_servicio FOREIGN KEY (id_servicio)
        REFERENCES Servicios(id_servicio)
);

CREATE TABLE Servicios_por_Consumo (
    id_servicio         VARCHAR(10)     NOT NULL,
    costo_por_consumo   NUMERIC(12,2)   NOT NULL    CHECK (costo_por_consumo >= 0),
    CONSTRAINT pk_servicios_consumo PRIMARY KEY (id_servicio),
    CONSTRAINT fk_sconsumo_servicio FOREIGN KEY (id_servicio)
        REFERENCES Servicios(id_servicio)
);

CREATE TABLE Identificacion_usuarios (
    tipo_documento      VARCHAR(20)     NOT NULL    CHECK (tipo_documento IN ('CC', 'CE', 'Pasaporte', 'TI', 'NIT')),
    numero_documento    VARCHAR(30)     NOT NULL,
    nombre              VARCHAR(100)    NOT NULL,
    apellido            VARCHAR(100)    NOT NULL,
    CONSTRAINT pk_id_usuarios PRIMARY KEY (tipo_documento, numero_documento)
);

CREATE TABLE Informacion_usuarios (
    id_usuario          VARCHAR(10)     NOT NULL,
    correo              VARCHAR(200)    NOT NULL    UNIQUE
                                        CHECK (correo LIKE '%@%.%'),
    telefono            VARCHAR(20),
    tipo_documento      VARCHAR(20)     NOT NULL    CHECK (tipo_documento IN ('CC', 'CE', 'Pasaporte', 'TI', 'NIT')),
    numero_documento    VARCHAR(30)     NOT NULL,
    clave               VARCHAR(255)    NOT NULL,
    CONSTRAINT pk_info_usuarios PRIMARY KEY (id_usuario),
    CONSTRAINT fk_infousr_identificacion FOREIGN KEY (tipo_documento, numero_documento)
        REFERENCES Identificacion_usuarios(tipo_documento, numero_documento),
    CONSTRAINT uq_usuario_documento UNIQUE (tipo_documento, numero_documento)
);

CREATE TABLE Clientes (
    id_usuario  VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_clientes PRIMARY KEY (id_usuario),
    CONSTRAINT fk_clientes_usuario FOREIGN KEY (id_usuario)
        REFERENCES Informacion_usuarios(id_usuario)
);

CREATE TABLE Administradores (
    id_usuario  VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_administradores PRIMARY KEY (id_usuario),
    CONSTRAINT fk_admin_usuario FOREIGN KEY (id_usuario)
        REFERENCES Informacion_usuarios(id_usuario)
);

CREATE TABLE Reservas (
    id_reserva              VARCHAR(10)     NOT NULL,
    fecha_llegada           DATE            NOT NULL,
    fecha_salida            DATE            NOT NULL,
    num_personas_adultas    INTEGER         NOT NULL    CHECK (num_personas_adultas >= 0),
    num_personas_menor_3    INTEGER         NOT NULL    CHECK (num_personas_menor_3 >= 0),
    num_personas            INTEGER         NOT NULL    CHECK (num_personas > 0),
    estado                  VARCHAR(20)     NOT NULL    CHECK (estado IN ('Confirmada', 'Cancelada', 'Finalizada', 'Pendiente')),
    id_usuario              VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_reservas PRIMARY KEY (id_reserva),
    CONSTRAINT fk_reservas_cliente FOREIGN KEY (id_usuario)
        REFERENCES Clientes(id_usuario),
    CONSTRAINT ck_fechas_reserva CHECK (fecha_salida > fecha_llegada)
);

CREATE TABLE Habitacion_por_Reserva (
    id_habitacion   VARCHAR(10)     NOT NULL,
    id_reserva      VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_habitacion_reserva PRIMARY KEY (id_habitacion, id_reserva),
    CONSTRAINT fk_hxr_habitacion FOREIGN KEY (id_habitacion)
        REFERENCES Habitaciones(id_habitacion),
    CONSTRAINT fk_hxr_reserva FOREIGN KEY (id_reserva)
        REFERENCES Reservas(id_reserva)
);

CREATE TABLE Servicios_por_Reserva (
    id_servicio VARCHAR(10)     NOT NULL,
    id_reserva  VARCHAR(10)     NOT NULL,
    CONSTRAINT fk_sxr_servicio FOREIGN KEY (id_servicio)
        REFERENCES Servicios(id_servicio),
    CONSTRAINT fk_sxr_reserva FOREIGN KEY (id_reserva)
        REFERENCES Reservas(id_reserva)
);

