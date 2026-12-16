"""Consultas al Diccionario de Datos de Microsoft SQL Server (esquema `juego`).

Todas las consultas se ejecutan en tiempo real sobre las vistas de catálogo
`sys.*` de SQL Server, filtrando dinámicamente por `config.SCHEMA`.
"""

from __future__ import annotations

from typing import Any

import config
from db.connection import execute_query, execute_scalar

QueryResult = tuple[list[str], list[tuple[Any, ...]]]


# ============================================================================
# REQUERIMIENTO 1: Tablas e índices existentes en el esquema `juego`
# ============================================================================

def req1_listar_tablas() -> QueryResult:
    """Lista los nombres de las tablas definidas en el esquema configurado."""
    sql = """
    SELECT
        s.name AS [Esquema],
        t.name AS [Tabla],
        CONVERT(VARCHAR(19), t.create_date, 120) AS [Fecha de creación]
    FROM sys.tables t
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?
    ORDER BY t.name;
    """
    return execute_query(sql, (config.SCHEMA,))


def req1_listar_indices() -> QueryResult:
    """Lista los índices existentes en el esquema configurado junto con su tabla."""
    sql = """
    SELECT
        t.name AS [Tabla],
        i.name AS [Índice],
        i.type_desc AS [Tipo]
    FROM sys.indexes i
    INNER JOIN sys.tables t
        ON i.object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?
      AND i.type > 0
    ORDER BY t.name, i.index_id;
    """
    return execute_query(sql, (config.SCHEMA,))


# ============================================================================
# REQUERIMIENTO 2: Cantidad total de tablas y cantidad de índices por tabla
# ============================================================================

def req2_total_tablas() -> int:
    """Devuelve la cantidad total de tablas existentes en el esquema."""
    sql = """
    SELECT COUNT(*)
    FROM sys.tables t
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?;
    """
    total = execute_scalar(sql, (config.SCHEMA,))
    return int(total or 0)


def req2_total_indices() -> int:
    """Devuelve la cantidad total de índices (excluyendo heaps) en el esquema."""
    sql = """
    SELECT COUNT(*)
    FROM sys.indexes i
    INNER JOIN sys.tables t
        ON i.object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?
      AND i.type > 0;
    """
    total = execute_scalar(sql, (config.SCHEMA,))
    return int(total or 0)


def req2_indices_por_tabla() -> QueryResult:
    """Devuelve la cantidad de índices definidos por cada tabla del esquema."""
    sql = """
    SELECT
        t.name AS [Tabla],
        COUNT(i.index_id) AS [Cantidad de índices]
    FROM sys.tables t
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    LEFT JOIN sys.indexes i
        ON i.object_id = t.object_id
       AND i.type > 0
    WHERE s.name = ?
    GROUP BY t.name
    ORDER BY t.name;
    """
    return execute_query(sql, (config.SCHEMA,))


# ============================================================================
# REQUERIMIENTO 3: Restricciones existentes (PK, FK, UNIQUE, CHECK, DEFAULT)
# ============================================================================

def req3_listar_restricciones() -> QueryResult:
    """Lista todas las restricciones PK, FK, UNIQUE, CHECK y DEFAULT del esquema."""
    sql = """
    SELECT
        kc.name AS [Restricción],
        t.name AS [Tabla],
        CASE kc.type
            WHEN 'PK' THEN 'Clave primaria'
            WHEN 'UQ' THEN 'UNIQUE'
            ELSE kc.type_desc
        END AS [Tipo de restricción],
        ISNULL((
            SELECT STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal)
            FROM sys.index_columns ic
            INNER JOIN sys.columns c
                ON c.object_id = ic.object_id
               AND c.column_id = ic.column_id
            WHERE ic.object_id = kc.parent_object_id
              AND ic.index_id = kc.unique_index_id
              AND ic.is_included_column = 0
        ), '') AS [Detalle]
    FROM sys.key_constraints kc
    INNER JOIN sys.tables t
        ON kc.parent_object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?

    UNION ALL

    SELECT
        fk.name AS [Restricción],
        t.name AS [Tabla],
        'Clave foránea' AS [Tipo de restricción],
        'Referencia -> ' + rs.name + '.' + rt.name AS [Detalle]
    FROM sys.foreign_keys fk
    INNER JOIN sys.tables t
        ON fk.parent_object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    INNER JOIN sys.tables rt
        ON fk.referenced_object_id = rt.object_id
    INNER JOIN sys.schemas rs
        ON rt.schema_id = rs.schema_id
    WHERE s.name = ?

    UNION ALL

    SELECT
        cc.name AS [Restricción],
        t.name AS [Tabla],
        'CHECK' AS [Tipo de restricción],
        cc.definition AS [Detalle]
    FROM sys.check_constraints cc
    INNER JOIN sys.tables t
        ON cc.parent_object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ?

    UNION ALL

    SELECT
        dc.name AS [Restricción],
        t.name AS [Tabla],
        'DEFAULT' AS [Tipo de restricción],
        c.name + ' = ' + dc.definition AS [Detalle]
    FROM sys.default_constraints dc
    INNER JOIN sys.tables t
        ON dc.parent_object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    INNER JOIN sys.columns c
        ON dc.parent_object_id = c.object_id
       AND dc.parent_column_id = c.column_id
    WHERE s.name = ?

    ORDER BY [Tabla], [Tipo de restricción], [Restricción];
    """
    schema = config.SCHEMA
    return execute_query(sql, (schema, schema, schema, schema))


# ============================================================================
# REQUERIMIENTO 4: Detalle completo de cada índice del esquema
# ============================================================================

def req4_detalle_indices() -> QueryResult:
    """Devuelve columnas en orden, unicidad, tipo y origen de cada índice."""
    sql = """
    SELECT
        t.name AS [Tabla],
        i.name AS [Índice],
        STRING_AGG(
            CAST(ic.key_ordinal AS VARCHAR(10)) + '. ' + c.name,
            ', '
        ) WITHIN GROUP (ORDER BY ic.key_ordinal) AS [Columnas (en orden)],
        COUNT(ic.column_id) AS [N° columnas],
        CASE WHEN i.is_unique = 1 THEN 'Sí' ELSE 'No' END AS [Único],
        i.type_desc AS [Tipo],
        CASE
            WHEN i.is_primary_key = 1 THEN 'Clave primaria (PK)'
            WHEN i.is_unique_constraint = 1 THEN 'Restricción UNIQUE'
            ELSE 'Índice explícito'
        END AS [Origen],
        CASE WHEN i.is_disabled = 1 THEN 'Deshabilitado' ELSE 'Habilitado' END AS [Estado]
    FROM sys.indexes i
    INNER JOIN sys.tables t
        ON i.object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    INNER JOIN sys.index_columns ic
        ON i.object_id = ic.object_id
       AND i.index_id = ic.index_id
       AND ic.is_included_column = 0
    INNER JOIN sys.columns c
        ON ic.object_id = c.object_id
       AND ic.column_id = c.column_id
    WHERE s.name = ?
      AND i.type > 0
    GROUP BY
        t.name,
        i.name,
        i.is_unique,
        i.type_desc,
        i.is_primary_key,
        i.is_unique_constraint,
        i.is_disabled
    ORDER BY t.name, i.is_primary_key DESC, i.name;
    """
    return execute_query(sql, (config.SCHEMA,))
