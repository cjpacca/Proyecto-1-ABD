"""Configuración de conexión a Microsoft SQL Server — Proyecto #1 ArenaUCV.

Modifique únicamente las variables de esta sección para adaptar la aplicación
a otra instancia local de SQL Server (Windows o Linux).
"""

# ============================================================================
# PARÁMETROS DE CONEXIÓN A SQL SERVER (EDITAR SEGÚN EL EQUIPO)
# ============================================================================
SERVER = "localhost"
DATABASE = "ArenaUCV"
USERNAME = "sa"
PASSWORD = "ArenaUCV2026!"
DRIVER = "ODBC Driver 18 for SQL Server"  # En Windows suele ser "ODBC Driver 17 for SQL Server"

# ============================================================================
# PARÁMETROS ADICIONALES DE TRABAJO
# ============================================================================
SCHEMA = "juego"
TRUST_SERVER_CERTIFICATE = "yes"  # Necesario para ODBC Driver 18 con certificados locales
CONNECTION_TIMEOUT = 5            # Segundos de espera al intentar conectar
