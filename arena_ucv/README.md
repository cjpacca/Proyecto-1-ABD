# ArenaUCV — Explorador del Diccionario de Datos (SQL Server)

Aplicación de escritorio en **Python + CustomTkinter** que consulta en tiempo real el **Diccionario de Datos de Microsoft SQL Server** (`sys.*`) sobre la base de datos `ArenaUCV` (esquema `juego`).

---

## 1. Estructura del proyecto

```text
arena_ucv/
├── config.py                    # Parámetros de conexión a SQL Server (EDITAR AQUÍ)
├── main.py                      # Punto de entrada de la aplicación
├── requirements.txt             # Librerías de Python necesarias
├── README.md                    # Esta guía para el equipo
├── db/
│   ├── connection.py            # Conexión ODBC (pyodbc) y helpers execute_query / execute_scalar
│   └── queries_diccionario.py   # Consultas SQL al Diccionario de Datos (Reqs 1–4 listos)
└── ui/
    ├── app.py                   # Ventana principal, menú lateral y registro VIEW_FACTORIES
    ├── widgets.py               # Widgets reutilizables: DataTable, ViewHeader, StatCard, ErrorBanner
    └── views/
        └── req1_a_4.py          # Vistas implementadas de los Requerimientos 1, 2, 3 y 4
```

---

## 2. Requisitos previos e instalación

1. **Base de datos oficial `ArenaUCV` cargada en SQL Server (2017 o superior):**
   Ejecutar en orden los 3 scripts oficiales provistos por la cátedra (sin modificarlos):
   1. `create_repositorio_sqlserver.sql`
   2. `create_tables_sqlserver.sql`
   3. `insert_tables_sqlserver.sql`
2. **Driver ODBC de Microsoft para SQL Server:**
   - **Windows:** `ODBC Driver 17 for SQL Server` (o `18`), normalmente instalado junto con SQL Server / SSMS.
   - **Linux (Ubuntu/Mint):** instalar `unixodbc` y `msodbcsql18` (o `msodbcsql17`).
3. **Instalar dependencias de Python (Python 3.10+):**
   ```bash
   python -m venv .venv
   # En Windows (PowerShell):
   .venv\Scripts\Activate.ps1
   # En Linux / macOS:
   source .venv/bin/activate

   pip install -r requirements.txt
   ```

---

## 3. Cómo configurar la conexión (`config.py`)

Todos los parámetros de conexión están centralizados al inicio de **`config.py`**. No hace falta tocar ningún otro archivo para ejecutar el proyecto en otra máquina:

```python
SERVER = "localhost"                        # En Windows puede ser "localhost\\SQLEXPRESS"
DATABASE = "ArenaUCV"
USERNAME = "sa"                             # Dejar vacío "" para usar Autenticación de Windows
PASSWORD = "tu_contraseña"
DRIVER = "ODBC Driver 17 for SQL Server"    # O "ODBC Driver 18 for SQL Server"
```

> **Tip para Windows con Autenticación de Windows (sin usuario/clave `sa`):**
> Deja `USERNAME = ""` y `PASSWORD = ""` en `config.py`. El módulo `db/connection.py` activa automáticamente `Trusted_Connection=yes`.

---

## 4. Cómo ejecutar la aplicación

Desde dentro de `arena_ucv/` (o desde la carpeta padre):

```bash
python main.py
```

Al abrir, la barra superior verifica la conexión automáticamente y muestra un indicador verde (`● Conectado: ... | ArenaUCV (esquema: juego)`).

---

## 5. Guía rápida para el equipo: cómo acoplar los Requerimientos 5 al 10

El esqueleto de la interfaz ya tiene los 10 botones en el menú lateral y componentes listos para reutilizar. Para agregar los requerimientos restantes **no necesitas modificar `config.py`, `db/connection.py` ni `ui/widgets.py`**.

### Paso A: Escribir las consultas SQL en `db/`
Puedes agregar tus funciones en `db/queries_diccionario.py` (o crear un archivo nuevo en `db/`, por ejemplo `db/queries_req5_a_8.py` / `db/queries_req9_a_10.py`), siempre usando `execute_query`, `execute_scalar` y `config.SCHEMA`:

```python
import config
from db.connection import execute_query

def req5_listar_triggers():
    sql = """
    SELECT tr.name AS [Trigger], ...
    FROM sys.triggers tr
    INNER JOIN sys.tables t ON tr.parent_id = t.object_id
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name = ?
    ORDER BY t.name, tr.name;
    """
    return execute_query(sql, (config.SCHEMA,))
```

### Paso B: Crear las vistas en `ui/views/`
Crea `ui/views/req5_a_8.py` y/o `ui/views/req9_a_10.py` siguiendo el mismo patrón de `ui/views/req1_a_4.py`:
- Hereda de `ctk.CTkFrame` (o reutiliza `ViewHeader`, `StatCard`, `DataTable` y `ErrorBanner` de `ui/widgets.py`).
- **Define un método `refresh(self) -> None`** en cada clase: la ventana principal lo llama automáticamente cada vez que el usuario selecciona ese requerimiento o pulsa **"Refrescar vista"**.
- Exporta un diccionario con tus fábricas:
  ```python
  REQ5_A_8_FACTORIES = {
      5: Req5TriggersView,
      6: Req6TamanoTablasView,
      7: Req7TamanoRegistrosView,
      8: Req8TamanoColumnasView,
  }
  ```

### Paso C: Registrar las vistas en `ui/app.py`
Importa tu diccionario en `ui/app.py` y agrégalo a `VIEW_FACTORIES`:

```python
from ui.views.req1_a_4 import REQ1_A_4_FACTORIES
from ui.views.req5_a_8 import REQ5_A_8_FACTORIES
from ui.views.req9_a_10 import REQ9_A_10_FACTORIES

VIEW_FACTORIES: dict[int, ViewFactory] = {
    **REQ1_A_4_FACTORIES,
    **REQ5_A_8_FACTORIES,
    **REQ9_A_10_FACTORIES,
}
```

Con esos 3 pasos, tus vistas quedarán integradas automáticamente con el tema Oscuro/Claro, el botón de refrescar y el manejo de errores.
