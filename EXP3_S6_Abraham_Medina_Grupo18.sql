-- Primero borrar las tablas que dependen de otras
DROP TABLE DOSIS CASCADE CONSTRAINTS;
DROP TABLE RECETA_MEDICAMENTO CASCADE CONSTRAINTS;
DROP TABLE PAGO CASCADE CONSTRAINTS;

-- Luego borrar lastablas intermedias
DROP TABLE RECETA CASCADE CONSTRAINTS;
DROP TABLE MEDICO CASCADE CONSTRAINTS;
DROP TABLE DIGITADOR CASCADE CONSTRAINTS;
DROP TABLE PACIENTE CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE CIUDAD CASCADE CONSTRAINTS;

-- Y aquí borrar las tablas padre
DROP TABLE REGION CASCADE CONSTRAINTS;
DROP TABLE MEDICAMENTO CASCADE CONSTRAINTS;
DROP TABLE TIPO_MEDICAMENTO CASCADE CONSTRAINTS;
DROP TABLE ESPECIALIDAD CASCADE CONSTRAINTS;
DROP TABLE METODO_PAGO CASCADE CONSTRAINTS;
DROP TABLE BANCO CASCADE CONSTRAINTS;

CREATE TABLE TIPO_MEDICAMENTO (
    cod_tipo_medicamento NUMBER(3) PRIMARY KEY,
    description          VARCHAR2(50) NOT NULL
);

CREATE TABLE MEDICAMENTO (
    cod_medicamento     NUMBER(7) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre              VARCHAR2(40) NOT NULL,
    dosis_recomendada   VARCHAR2(20) NOT NULL,
    stock_disponible    NUMBER(5) DEFAULT 0 NOT NULL,
    via_administra      NUMBER(3) NOT NULL,
    id_tipo_medicamento NUMBER(3) NOT NULL
);

ALTER TABLE MEDICAMENTO
    ADD CONSTRAINT fk_medicamento_tipo_med FOREIGN KEY (id_tipo_medicamento)
        REFERENCES TIPO_MEDICAMENTO (cod_tipo_medicamento);

CREATE TABLE REGION (
    id_region     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_region VARCHAR2(50) NOT NULL
);

CREATE TABLE CIUDAD (
    id_ciudad     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_ciudad VARCHAR2(50) NOT NULL,
    id_region     NUMBER NOT NULL,
    CONSTRAINT fk_ciudad_region FOREIGN KEY (id_region)
        REFERENCES REGION (id_region)
);

CREATE TABLE COMUNA (
    id_comuna     NUMBER GENERATED ALWAYS AS IDENTITY START WITH 1101 INCREMENT BY 1 PRIMARY KEY,
    nombre_comuna VARCHAR2(50) NOT NULL,
    id_ciudad     NUMBER NOT NULL,
    CONSTRAINT fk_comuna_ciudad FOREIGN KEY (id_ciudad)
        REFERENCES CIUDAD (id_ciudad)
);

CREATE TABLE PACIENTE (
    rut_paciente       VARCHAR2(12) PRIMARY KEY,
-- Esta es la forma que encontré por las redes para limitar el ingreso de datos:
    digito_verificador CHAR(1) CHECK (digito_verificador IN ('0','1','2','3','4','5','6','7','8','9','K')),
    pnombre            VARCHAR2(25) NOT NULL,
    snombre            VARCHAR2(25) NOT NULL,
    edad               NUMBER(3),
    telefono           VARCHAR2(50) NOT NULL,
    calle              VARCHAR2(25) NOT NULL,
    numeracion         NUMBER(5),
    id_comuna          NUMBER NOT NULL,
    CONSTRAINT fk_paciente_comuna FOREIGN KEY (id_comuna)
        REFERENCES COMUNA (id_comuna)
);

CREATE TABLE ESPECIALIDAD (
    id_especialidad NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          VARCHAR2(50) NOT NULL
);

CREATE TABLE MEDICO (
    rut_medico         VARCHAR2(12) PRIMARY KEY,
    digito_verificador CHAR(1) CHECK (digito_verificador IN ('0','1','2','3','4','5','6','7','8','9','K')),
    nombre             VARCHAR2(50) NOT NULL,
    apellido           VARCHAR2(50) NOT NULL,
    telefono           VARCHAR2(15) UNIQUE NOT NULL,
    id_especialidad    NUMBER NOT NULL,
    CONSTRAINT fk_medico_especialidad FOREIGN KEY (id_especialidad)
        REFERENCES ESPECIALIDAD (id_especialidad)
);

CREATE TABLE DIGITADOR (
    rut_digitador      VARCHAR2(12) PRIMARY KEY,
    digito_verificador CHAR(1) CHECK (digito_verificador IN ('0','1','2','3','4','5','6','7','8','9','K')),
    nombre             VARCHAR2(50) NOT NULL,
    apellido           VARCHAR2(50) NOT NULL
);

CREATE TABLE RECETA (
    id_receta        NUMBER(7) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rut_paciente     VARCHAR2(12) NOT NULL,
    rut_medico       VARCHAR2(12) NOT NULL,
    rut_digitador    VARCHAR2(12) NOT NULL,
    diagnostico      VARCHAR2(200) NOT NULL,
    fecha_emision    DATE NOT NULL,
    observaciones    VARCHAR2(200),
    fecha_expiracion DATE,
    tipo_receta      VARCHAR2(20) NOT NULL
-- Lo siguiente lo encontré en internet, para definir las opciones que pueden ser ingresadas ¿está bien? (RESTRICCIÓN).
        CONSTRAINT chk_tipo_receta
        CHECK (UPPER(tipo_receta) IN ('DIGITAL','MAGISTRAL','RETENIDA','GENERAL','VETERINARIA')),
    CONSTRAINT fk_receta_paciente FOREIGN KEY (rut_paciente)
        REFERENCES PACIENTE (rut_paciente),
    CONSTRAINT fk_receta_medico FOREIGN KEY (rut_medico)
        REFERENCES MEDICO (rut_medico),
    CONSTRAINT fk_receta_digitador FOREIGN KEY (rut_digitador)
        REFERENCES DIGITADOR (rut_digitador)
);

CREATE TABLE RECETA_MEDICAMENTO (
    id_receta       NUMBER(7) NOT NULL,
    cod_medicamento NUMBER(7) NOT NULL,
    cantidad        NUMBER(5) NOT NULL,
    CONSTRAINT pk_receta_medicamento PRIMARY KEY (id_receta, cod_medicamento),
    CONSTRAINT fk_id_receta FOREIGN KEY (id_receta)
        REFERENCES RECETA (id_receta),
    CONSTRAINT fk_cod_medicamento FOREIGN KEY (cod_medicamento)
        REFERENCES MEDICAMENTO (cod_medicamento)
);

CREATE TABLE DOSIS (
    id_medicamento    NUMBER(7) NOT NULL,
    id_receta         NUMBER(7) NOT NULL,
    descripcion_dosis VARCHAR2(200) NOT NULL,
    CONSTRAINT dosis_pk PRIMARY KEY (id_medicamento, id_receta),
    CONSTRAINT dosis_medicamento_fk FOREIGN KEY (id_medicamento)
        REFERENCES MEDICAMENTO (cod_medicamento),
    CONSTRAINT dosis_receta_fk FOREIGN KEY (id_receta)
        REFERENCES RECETA (id_receta)
);

CREATE TABLE METODO_PAGO (
    id_metodo_pago NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_metodo  VARCHAR2(20) NOT NULL
);

CREATE TABLE BANCO (
    cod_banco NUMBER(2) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL
);

CREATE TABLE PAGO (
    id_pago        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_receta      NUMBER NOT NULL,
    monto          NUMBER(10,2) NOT NULL,
    fecha_pago     DATE NOT NULL,
    id_metodo_pago NUMBER NOT NULL,
    cod_banco      NUMBER(2),
    CONSTRAINT fk_pago_receta FOREIGN KEY (id_receta)
        REFERENCES RECETA (id_receta),
    CONSTRAINT fk_pago_metodo FOREIGN KEY (id_metodo_pago)
        REFERENCES METODO_PAGO (id_metodo_pago),
    CONSTRAINT fk_pago_banco FOREIGN KEY (cod_banco)
        REFERENCES BANCO (cod_banco)
);


-- Se agrega columna con precio unitario y restringe que los valores ingresados estén dentro del rango.
ALTER TABLE MEDICAMENTO ADD precio_unitario NUMBER(10,2) CHECK (precio_unitario BETWEEN 1000 AND 2000000);

-- Se agrega los métodos de pago, para forzar que se ingresen solo los valores asignados.
ALTER TABLE METODO_PAGO
    ADD CONSTRAINT chk_metodo_pago
        CHECK (nombre_metodo IN ('EFECTIVO','TARJETA','TRANSFERENCIA'));

-- Aqu´í estoy quitando la columna edad y luego reemplazarla con la fecha de nacimiento.
ALTER TABLE PACIENTE DROP COLUMN edad;

ALTER TABLE PACIENTE ADD fecha_nacimiento DATE NOT NULL;
