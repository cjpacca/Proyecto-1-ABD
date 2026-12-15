-- ============================================================
-- ArenaUCV — SQL Server 2017 o superior
-- Script: create_tables_sqlserver.sql
-- Descripción: Crea las tablas, restricciones, índices y triggers del
--              sistema de juego en línea de ArenaUCV (esquema juego).
--              Es el segundo de los tres scripts del proyecto.
-- ============================================================

USE ArenaUCV;
GO

-- ============================================================
-- ELIMINAR TABLAS SI EXISTEN
-- Orden importante por claves foráneas
-- ============================================================

DROP TABLE IF EXISTS juego.rango_temporada;
DROP TABLE IF EXISTS juego.sancion;
DROP TABLE IF EXISTS juego.compra;
DROP TABLE IF EXISTS juego.participacion;
DROP TABLE IF EXISTS juego.partida;
DROP TABLE IF EXISTS juego.miembro_clan;
DROP TABLE IF EXISTS juego.clan;
DROP TABLE IF EXISTS juego.item;
DROP TABLE IF EXISTS juego.habilidad;
DROP TABLE IF EXISTS juego.personaje;
DROP TABLE IF EXISTS juego.jugador;
DROP TABLE IF EXISTS juego.temporada;
DROP TABLE IF EXISTS juego.region;
GO


-- ============================================================
-- TABLA: region
-- Regiones de servidores donde se juegan las partidas.
-- ============================================================

CREATE TABLE juego.region (
    cod_region          CHAR(3)         NOT NULL,
    nombre_region       VARCHAR(40)     NOT NULL,
    zona_horaria        VARCHAR(10)     NOT NULL,

    CONSTRAINT pk_region PRIMARY KEY (cod_region)
);
GO


-- ============================================================
-- TABLA: jugador
-- ============================================================

CREATE TABLE juego.jugador (
    id_jugador          INT             NOT NULL,
    nick                NVARCHAR(20)    NOT NULL,
    correo              VARCHAR(80)     NOT NULL,
    pais                CHAR(2)         NOT NULL,
    cod_region          CHAR(3)         NOT NULL,
    fecha_registro      DATE            NOT NULL,
    nivel               TINYINT         NOT NULL
        CONSTRAINT df_jugador_nivel DEFAULT 1,
    saldo_gemas         INT             NOT NULL
        CONSTRAINT df_jugador_saldo DEFAULT 0,
    activo              BIT             NOT NULL
        CONSTRAINT df_jugador_activo DEFAULT 1,

    CONSTRAINT pk_jugador PRIMARY KEY (id_jugador),

    CONSTRAINT uq_jugador_correo UNIQUE (correo),

    CONSTRAINT fk_jugador_region
        FOREIGN KEY (cod_region)
        REFERENCES juego.region(cod_region),

    CONSTRAINT chk_jugador_nivel
        CHECK (nivel BETWEEN 1 AND 200),

    CONSTRAINT chk_jugador_saldo
        CHECK (saldo_gemas >= 0)
);
GO

CREATE UNIQUE INDEX ux_jugador_nick
ON juego.jugador(nick);
GO


-- ============================================================
-- TABLA: clan
-- ============================================================

CREATE TABLE juego.clan (
    id_clan             SMALLINT        NOT NULL,
    nombre_clan         VARCHAR(40)     NOT NULL,
    etiqueta            CHAR(4)         NOT NULL,
    fecha_fundacion     DATE            NOT NULL,
    id_lider            INT             NOT NULL,

    CONSTRAINT pk_clan PRIMARY KEY (id_clan),

    CONSTRAINT uq_clan_etiqueta UNIQUE (etiqueta),

    CONSTRAINT fk_clan_lider
        FOREIGN KEY (id_lider)
        REFERENCES juego.jugador(id_jugador)
);
GO

CREATE INDEX ix_clan_nombre
ON juego.clan(nombre_clan);
GO


-- ============================================================
-- TABLA: miembro_clan
-- ============================================================

CREATE TABLE juego.miembro_clan (
    id_clan             SMALLINT        NOT NULL,
    id_jugador          INT             NOT NULL,
    fecha_ingreso       DATE            NOT NULL,
    rol                 VARCHAR(10)     NOT NULL,

    CONSTRAINT pk_miembro_clan
        PRIMARY KEY (id_clan, id_jugador),

    CONSTRAINT fk_miembro_clan_clan
        FOREIGN KEY (id_clan)
        REFERENCES juego.clan(id_clan),

    CONSTRAINT fk_miembro_clan_jugador
        FOREIGN KEY (id_jugador)
        REFERENCES juego.jugador(id_jugador),

    CONSTRAINT chk_miembro_clan_rol
        CHECK (rol IN ('lider','oficial','miembro'))
);
GO


-- ============================================================
-- TABLA: personaje
-- Personajes que se pueden elegir en una partida.
-- ============================================================

CREATE TABLE juego.personaje (
    id_personaje        SMALLINT        NOT NULL,
    nombre_personaje    VARCHAR(30)     NOT NULL,
    clase               VARCHAR(10)     NOT NULL,
    dificultad          TINYINT         NOT NULL,
    fecha_lanzamiento   DATE            NOT NULL,
    precio_gemas        SMALLINT        NOT NULL,

    CONSTRAINT pk_personaje PRIMARY KEY (id_personaje),

    CONSTRAINT chk_personaje_clase
        CHECK (clase IN ('tanque','luchador','asesino','mago','tirador','soporte')),

    CONSTRAINT chk_personaje_dificultad
        CHECK (dificultad BETWEEN 1 AND 3),

    CONSTRAINT chk_personaje_precio
        CHECK (precio_gemas > 0)
);
GO

CREATE INDEX ix_personaje_nombre
ON juego.personaje(nombre_personaje);
GO


-- ============================================================
-- TABLA: habilidad
-- ============================================================

CREATE TABLE juego.habilidad (
    id_habilidad        SMALLINT        NOT NULL,
    id_personaje        SMALLINT        NOT NULL,
    nombre_habilidad    VARCHAR(40)     NOT NULL,
    tipo                VARCHAR(10)     NOT NULL,
    enfriamiento        DECIMAL(4,1)    NOT NULL,
    descripcion         VARCHAR(200),

    CONSTRAINT pk_habilidad PRIMARY KEY (id_habilidad),

    CONSTRAINT fk_habilidad_personaje
        FOREIGN KEY (id_personaje)
        REFERENCES juego.personaje(id_personaje),

    CONSTRAINT chk_habilidad_tipo
        CHECK (tipo IN ('pasiva','basica','definitiva')),

    CONSTRAINT chk_habilidad_enfriamiento
        CHECK (enfriamiento >= 0)
);
GO


-- ============================================================
-- TABLA: item
-- Artículos de la tienda: aspectos, gestos, íconos y pases.
-- ============================================================

CREATE TABLE juego.item (
    id_item             SMALLINT        NOT NULL,
    nombre_item         VARCHAR(50)     NOT NULL,
    tipo                VARCHAR(10)     NOT NULL,
    rareza              VARCHAR(10)     NOT NULL,
    precio_gemas        SMALLINT        NOT NULL,
    id_personaje        SMALLINT,

    CONSTRAINT pk_item PRIMARY KEY (id_item),

    CONSTRAINT fk_item_personaje
        FOREIGN KEY (id_personaje)
        REFERENCES juego.personaje(id_personaje),

    CONSTRAINT chk_item_tipo
        CHECK (tipo IN ('aspecto','gesto','icono','pase')),

    CONSTRAINT chk_item_rareza
        CHECK (rareza IN ('comun','rara','epica','legendaria')),

    CONSTRAINT chk_item_precio
        CHECK (precio_gemas > 0)
);
GO

CREATE INDEX ix_item_nombre
ON juego.item(nombre_item);
GO


-- ============================================================
-- TABLA: temporada
-- ============================================================

CREATE TABLE juego.temporada (
    id_temporada        TINYINT         NOT NULL,
    nombre_temporada    VARCHAR(30)     NOT NULL,
    fecha_inicio        DATE            NOT NULL,
    fecha_fin           DATE            NOT NULL,

    CONSTRAINT pk_temporada PRIMARY KEY (id_temporada),

    CONSTRAINT chk_temporada_fechas
        CHECK (fecha_fin > fecha_inicio)
);
GO


-- ============================================================
-- TABLA: partida
-- ============================================================

CREATE TABLE juego.partida (
    id_partida          INT             NOT NULL,
    id_temporada        TINYINT         NOT NULL,
    cod_region          CHAR(3)         NOT NULL,
    modo                VARCHAR(15)     NOT NULL,
    fecha_inicio        DATETIME2(0)    NOT NULL,
    duracion_seg        SMALLINT        NOT NULL,
    equipo_ganador      VARCHAR(4)      NOT NULL,

    CONSTRAINT pk_partida PRIMARY KEY (id_partida),

    CONSTRAINT fk_partida_temporada
        FOREIGN KEY (id_temporada)
        REFERENCES juego.temporada(id_temporada),

    CONSTRAINT fk_partida_region
        FOREIGN KEY (cod_region)
        REFERENCES juego.region(cod_region),

    CONSTRAINT chk_partida_modo
        CHECK (modo IN ('clasificatoria','normal','torneo')),

    CONSTRAINT chk_partida_duracion
        CHECK (duracion_seg BETWEEN 900 AND 3600),

    CONSTRAINT chk_partida_ganador
        CHECK (equipo_ganador IN ('azul','rojo'))
);
GO

CREATE INDEX ix_partida_temporada_fecha
ON juego.partida(id_temporada, fecha_inicio);
GO


-- ============================================================
-- TABLA: participacion
-- Una fila por jugador en cada partida (10 por partida, 5 por equipo).
-- ============================================================

CREATE TABLE juego.participacion (
    id_partida          INT             NOT NULL,
    id_jugador          INT             NOT NULL,
    id_personaje        SMALLINT        NOT NULL,
    equipo              VARCHAR(4)      NOT NULL,
    eliminaciones       TINYINT         NOT NULL,
    muertes             TINYINT         NOT NULL,
    asistencias         TINYINT         NOT NULL,
    oro_obtenido        INT             NOT NULL,
    puntos_rango        SMALLINT        NOT NULL,
    es_mvp              BIT             NOT NULL
        CONSTRAINT df_participacion_mvp DEFAULT 0,

    CONSTRAINT pk_participacion
        PRIMARY KEY (id_partida, id_jugador),

    CONSTRAINT fk_participacion_partida
        FOREIGN KEY (id_partida)
        REFERENCES juego.partida(id_partida),

    CONSTRAINT fk_participacion_jugador
        FOREIGN KEY (id_jugador)
        REFERENCES juego.jugador(id_jugador),

    CONSTRAINT fk_participacion_personaje
        FOREIGN KEY (id_personaje)
        REFERENCES juego.personaje(id_personaje),

    CONSTRAINT chk_participacion_equipo
        CHECK (equipo IN ('azul','rojo')),

    CONSTRAINT chk_participacion_oro
        CHECK (oro_obtenido >= 0),

    CONSTRAINT chk_participacion_puntos
        CHECK (puntos_rango BETWEEN -30 AND 30)
);
GO

CREATE INDEX ix_participacion_personaje
ON juego.participacion(id_personaje);
GO


-- ============================================================
-- TABLA: compra
-- Compras de la tienda pagadas con gemas.
-- ============================================================

CREATE TABLE juego.compra (
    id_compra           INT             NOT NULL,
    id_jugador          INT             NOT NULL,
    id_item             SMALLINT        NOT NULL,
    fecha_compra        DATETIME2(0)    NOT NULL,
    precio_pagado       SMALLINT        NOT NULL,

    CONSTRAINT pk_compra PRIMARY KEY (id_compra),

    CONSTRAINT fk_compra_jugador
        FOREIGN KEY (id_jugador)
        REFERENCES juego.jugador(id_jugador),

    CONSTRAINT fk_compra_item
        FOREIGN KEY (id_item)
        REFERENCES juego.item(id_item),

    CONSTRAINT chk_compra_precio
        CHECK (precio_pagado >= 0)
);
GO

CREATE INDEX ix_compra_jugador_fecha
ON juego.compra(id_jugador, fecha_compra);
GO


-- ============================================================
-- TABLA: sancion
-- ============================================================

CREATE TABLE juego.sancion (
    id_sancion          INT             NOT NULL,
    id_jugador          INT             NOT NULL,
    motivo              VARCHAR(20)     NOT NULL,
    tipo                VARCHAR(12)     NOT NULL,
    fecha_sancion       DATE            NOT NULL,
    dias                SMALLINT,

    CONSTRAINT pk_sancion PRIMARY KEY (id_sancion),

    CONSTRAINT fk_sancion_jugador
        FOREIGN KEY (id_jugador)
        REFERENCES juego.jugador(id_jugador),

    CONSTRAINT chk_sancion_motivo
        CHECK (motivo IN ('lenguaje ofensivo','abandono','antideportivo','trampas')),

    CONSTRAINT chk_sancion_tipo
        CHECK (tipo IN ('advertencia','suspension','permanente')),

    -- Solo las suspensiones llevan cantidad de días
    CONSTRAINT chk_sancion_dias
        CHECK ((tipo = 'suspension' AND dias BETWEEN 1 AND 90)
            OR (tipo <> 'suspension' AND dias IS NULL))
);
GO


-- ============================================================
-- TABLA: rango_temporada
-- Liga y puntos de cada jugador al cierre de cada temporada.
-- ============================================================

CREATE TABLE juego.rango_temporada (
    id_jugador          INT             NOT NULL,
    id_temporada        TINYINT         NOT NULL,
    liga                VARCHAR(10)     NOT NULL,
    puntos              SMALLINT        NOT NULL,
    partidas_jugadas    SMALLINT        NOT NULL,
    victorias           SMALLINT        NOT NULL,

    CONSTRAINT pk_rango_temporada
        PRIMARY KEY (id_jugador, id_temporada),

    CONSTRAINT fk_rango_temporada_jugador
        FOREIGN KEY (id_jugador)
        REFERENCES juego.jugador(id_jugador),

    CONSTRAINT fk_rango_temporada_temporada
        FOREIGN KEY (id_temporada)
        REFERENCES juego.temporada(id_temporada),

    CONSTRAINT chk_rango_temporada_liga
        CHECK (liga IN ('bronce','plata','oro','platino','diamante','maestro')),

    CONSTRAINT chk_rango_temporada_puntos
        CHECK (puntos >= 0),

    CONSTRAINT chk_rango_temporada_victorias
        CHECK (victorias <= partidas_jugadas)
);
GO


-- ============================================================
-- TRIGGERS
-- ============================================================

-- Descuenta del saldo del jugador las gemas de cada compra.
-- Si el saldo no alcanza, rechaza la compra.
CREATE TRIGGER juego.trg_compra_descuenta_saldo
ON juego.compra
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM juego.jugador j
        JOIN (SELECT id_jugador, SUM(precio_pagado) AS total
              FROM inserted
              GROUP BY id_jugador) i
          ON i.id_jugador = j.id_jugador
        WHERE j.saldo_gemas < i.total
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, N'Saldo de gemas insuficiente para la compra.', 1;
    END;

    UPDATE j
    SET j.saldo_gemas = j.saldo_gemas - i.total
    FROM juego.jugador j
    JOIN (SELECT id_jugador, SUM(precio_pagado) AS total
          FROM inserted
          GROUP BY id_jugador) i
      ON i.id_jugador = j.id_jugador;
END;
GO

-- Impide que un equipo tenga más de 5 jugadores en una partida.
CREATE TRIGGER juego.trg_participacion_maximo
ON juego.participacion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM juego.participacion p
        WHERE p.id_partida IN (SELECT id_partida FROM inserted)
        GROUP BY p.id_partida, p.equipo
        HAVING COUNT(*) > 5
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, N'Un equipo no puede tener más de 5 jugadores en una partida.', 1;
    END;
END;
GO

-- Desactiva la cuenta del jugador que recibe una sanción permanente.
CREATE TRIGGER juego.trg_sancion_permanente
ON juego.sancion
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE j
    SET j.activo = 0
    FROM juego.jugador j
    JOIN inserted i
      ON i.id_jugador = j.id_jugador
    WHERE i.tipo = 'permanente';
END;
GO

-- El equipo de soporte deshabilitó este trigger mientras revisa las
-- apelaciones de las sanciones permanentes.
DISABLE TRIGGER juego.trg_sancion_permanente ON juego.sancion;
GO
