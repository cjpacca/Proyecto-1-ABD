"""Módulo de conexión ODBC a Microsoft SQL Server y ejecución de consultas.

Todas las consultas del proyecto deben pasar por este módulo para garantizar
que los parámetros de conexión se lean únicamente desde `config.py`.
"""

from __future__ import annotations

from typing import Any, Sequence

import pyodbc

import config


class DatabaseConnectionError(RuntimeError):
    """Error amigable al conectar o consultar la base de datos SQL Server."""


def build_connection_string() -> str:
    """Construye la cadena de conexión ODBC usando las variables de `config.py`."""
    parts = [
        f"DRIVER={{{config.DRIVER}}}",
        f"SERVER={config.SERVER}",
        f"DATABASE={config.DATABASE}",
        f"TrustServerCertificate={config.TRUST_SERVER_CERTIFICATE}",
    ]

    if config.USERNAME and config.USERNAME.strip():
        parts.append(f"UID={config.USERNAME}")
        parts.append(f"PWD={config.PASSWORD}")
    else:
        # Soporte automático para Autenticación de Windows si USERNAME está vacío
        parts.append("Trusted_Connection=yes")

    return ";".join(parts) + ";"


def get_connection() -> pyodbc.Connection:
    """Abre y devuelve una nueva conexión `pyodbc` hacia SQL Server."""
    conn_str = build_connection_string()
    try:
        return pyodbc.connect(conn_str, timeout=config.CONNECTION_TIMEOUT)
    except pyodbc.Error as exc:
        raise DatabaseConnectionError(
            "No se pudo conectar a SQL Server.\n"
            f"Servidor: {config.SERVER} | Base de datos: {config.DATABASE} | "
            f"Driver: {config.DRIVER}\n\n"
            f"Detalle técnico: {exc}"
        ) from exc


def execute_query(
    sql: str,
    params: Sequence[Any] | None = None,
) -> tuple[list[str], list[tuple[Any, ...]]]:
    """Ejecuta una consulta SELECT y devuelve `(columnas, filas)`.

    Siempre cierra el cursor y la conexión al finalizar para evitar fugas.
    """
    try:
        with get_connection() as conn:
            cursor = conn.cursor()
            try:
                if params is not None:
                    cursor.execute(sql, params)
                else:
                    cursor.execute(sql)

                columns = [col[0] for col in cursor.description] if cursor.description else []
                rows = [tuple(row) for row in cursor.fetchall()] if columns else []
                return columns, rows
            finally:
                cursor.close()
    except DatabaseConnectionError:
        raise
    except pyodbc.Error as exc:
        raise DatabaseConnectionError(
            f"Error al ejecutar la consulta en SQL Server:\n{exc}"
        ) from exc


def execute_scalar(sql: str, params: Sequence[Any] | None = None) -> Any:
    """Ejecuta una consulta que retorna un único valor escalar."""
    _, rows = execute_query(sql, params)
    if not rows or not rows[0]:
        return None
    return rows[0][0]


def test_connection() -> tuple[bool, str]:
    """Verifica la conectividad con SQL Server y el esquema configurado.

    Devuelve `(True, mensaje_exito)` o `(False, mensaje_error)`.
    """
    try:
        version_info = execute_scalar("SELECT @@SERVERNAME + ' | ' + DB_NAME()")
        schema_exists = execute_scalar(
            "SELECT COUNT(*) FROM sys.schemas WHERE name = ?",
            (config.SCHEMA,),
        )
        if not schema_exists:
            return (
                False,
                f"Conectado a {config.DATABASE}, pero no existe el esquema '{config.SCHEMA}'.",
            )
        return True, f"Conectado: {version_info} (esquema: {config.SCHEMA})"
    except DatabaseConnectionError as exc:
        return False, str(exc)
