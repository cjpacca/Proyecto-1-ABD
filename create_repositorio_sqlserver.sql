-- ============================================================
-- ArenaUCV — SQL Server 2017 o superior
-- Script: create_repositorio_sqlserver.sql
-- Descripción: Crea la base de datos ArenaUCV y el esquema juego.
--              Es el primero de los tres scripts del proyecto.
-- ============================================================

USE master;
GO

-- Eliminar la base de datos si ya existe (permite reejecutar el script)
IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'ArenaUCV'
)
BEGIN
    ALTER DATABASE ArenaUCV
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE ArenaUCV;
END
GO

-- Crear la base de datos
CREATE DATABASE ArenaUCV;
GO

USE ArenaUCV;
GO

-- Crear el esquema de trabajo
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'juego'
)
BEGIN
    EXEC('CREATE SCHEMA juego');
END
GO
