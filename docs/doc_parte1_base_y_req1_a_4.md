# Documentación Técnica — Proyecto #1: ArenaUCV (Parte Inicial: Base + Requerimientos 1 al 4)

> **Nota para el equipo:** Este borrador cubre las secciones obligatorias del PDF correspondientes a la arquitectura general, configuración de conexión, instrucciones de ejecución y el detalle del Diccionario de Datos para los **Requerimientos 1, 2, 3 y 4**. Al final incluye las secciones marcadas para anexar los Requerimientos 5–10 y los supuestos matemáticos antes de exportar a PDF.

---

## 1. Descripción General de la Solución

La aplicación **ArenaUCV — Explorador del Diccionario de Datos** es un programa de escritorio desarrollado en **Python** con interfaz gráfica (**CustomTkinter** + `ttk.Treeview`) que se conecta en tiempo real a una instancia de **Microsoft SQL Server** mediante **ODBC (`pyodbc`)**.

Su objetivo es inspeccionar dinámicamente los metadatos de la base de datos `ArenaUCV` (esquema `juego`) sin requerir que el usuario escriba consultas SQL ni depender de resultados estáticos. Cada vez que el usuario selecciona un requerimiento en el menú lateral o presiona el botón **«Actualizar consulta»** / **«Refrescar vista»**, la aplicación consulta directamente las vistas de catálogo del sistema (`sys.*`) de SQL Server y renderiza el estado actual de la base de datos.

### Arquitectura Modular

El código fuente se estructuró por capas para garantizar claridad, mantenimiento y portabilidad:

| Módulo | Responsabilidad |
| :--- | :--- |
| `config.py` | Centraliza exclusivamente los parámetros de conexión (`SERVER`, `DATABASE`, `USERNAME`, `PASSWORD`, `DRIVER`, `SCHEMA`). |
| `db/connection.py` | Construye la cadena ODBC desde `config.py`, abre/cierra conexiones y cursores de forma segura (`execute_query`, `execute_scalar`, `test_connection`) y encapsula fallos en `DatabaseConnectionError`. |
| `db/queries_diccionario.py` | Contiene las consultas SQL parametrizadas dirigidas a las vistas de catálogo `sys.*` de SQL Server. |
| `ui/widgets.py` | Componentes gráficos reutilizables: `DataTable` (tabla con scroll vertical/horizontal, filas alternadas y ordenamiento por columna), `ViewHeader`, `StatCard` y `ErrorBanner`. |
| `ui/app.py` | Ventana principal, menú de navegación de los 10 requerimientos, barra de estado de conexión en vivo, selector de tema (Oscuro/Claro) y registro modular de vistas (`VIEW_FACTORIES`). |
| `ui/views/` | Implementación de la interfaz específica de cada bloque de requerimientos (`req1_a_4.py`, etc.). |
| `main.py` | Punto de entrada que inicia la aplicación. |

---

## 2. Configuración de Conexión e Instrucciones de Ejecución

### 2.1. Dónde configurar los parámetros de conexión

Todos los parámetros de conexión a SQL Server están concentrados en la sección superior del archivo **`arena_ucv/config.py`**:

```python
SERVER = "localhost"
DATABASE = "ArenaUCV"
USERNAME = "sa"
PASSWORD = "ArenaUCV2026!"
DRIVER = "ODBC Driver 18 for SQL Server"  # En Windows suele ser "ODBC Driver 17 for SQL Server"

SCHEMA = "juego"
TRUST_SERVER_CERTIFICATE = "yes"
CONNECTION_TIMEOUT = 5
```

| Variable | Descripción | Ejemplo / Notas |
| :--- | :--- | :--- |
| `SERVER` | Servidor o instancia de SQL Server. | `"localhost"`, `"localhost\\SQLEXPRESS"` o `"127.0.0.1,1433"` |
| `DATABASE` | Nombre de la base de datos objetivo. | `"ArenaUCV"` |
| `USERNAME` | Usuario de SQL Server. | `"sa"` (si se deja vacío `""`, se activa Autenticación de Windows `Trusted_Connection=yes`) |
| `PASSWORD` | Contraseña del usuario configurado. | Contraseña de la instancia local |
| `DRIVER` | Nombre exacto del driver ODBC instalado. | `"ODBC Driver 17 for SQL Server"` o `"ODBC Driver 18 for SQL Server"` |

### 2.2. Pasos de instalación y ejecución

1. **Crear y poblar la base de datos oficial `ArenaUCV`** ejecutando en SQL Server (en orden exacto):
   1. `create_repositorio_sqlserver.sql`
   2. `create_tables_sqlserver.sql`
   3. `insert_tables_sqlserver.sql`
2. **Verificar que esté instalado el driver ODBC de SQL Server** (Driver 17 o 18) y Python 3.10 o superior.
3. **Instalar dependencias de Python** dentro de un entorno virtual:
   ```bash
   python -m venv .venv
   # Windows: .venv\Scripts\activate
   # Linux:   source .venv/bin/activate
   pip install -r arena_ucv/requirements.txt
   ```
4. **Ajustar `arena_ucv/config.py`** con las credenciales de la instancia local de SQL Server.
5. **Ejecutar la aplicación:**
   ```bash
   python arena_ucv/main.py
   ```

---

## 3. Uso del Diccionario de Datos (Requerimientos 1 al 4)

Para todas las consultas se utilizan las **vistas de catálogo nativas de SQL Server (`sys.*`)** en lugar de `INFORMATION_SCHEMA`, ya que las vistas `sys.*` exponen información propia del motor (tipos físicos `CLUSTERED`/`NONCLUSTERED`, posición ordinal en índices compuestos, origen `PK`/`UNIQUE`, estado habilitado/deshabilitado y restricciones `DEFAULT` con su nombre real). Todas las consultas parametrizan el nombre del esquema (`WHERE s.name = ?` con `config.SCHEMA = 'juego'`).

### Resumen de vistas de catálogo utilizadas (Reqs 1–4)

| Req. | Función en `db/queries_diccionario.py` | Vistas de catálogo / Funciones del sistema | Resultado en BD oficial `ArenaUCV` |
| :---: | :--- | :--- | :--- |
| **1** | `req1_listar_tablas`, `req1_listar_indices` | `sys.tables`, `sys.schemas`, `sys.indexes` | 13 tablas y 22 índices |
| **2** | `req2_total_tablas`, `req2_total_indices`, `req2_indices_por_tabla` | `sys.tables`, `sys.schemas`, `sys.indexes`, `COUNT()` | 13 tablas totales; 22 índices distribuidos por tabla |
| **3** | `req3_listar_restricciones` | `sys.key_constraints`, `sys.foreign_keys`, `sys.check_constraints`, `sys.default_constraints`, `sys.tables`, `sys.schemas`, `sys.index_columns`, `sys.columns`, `STRING_AGG()` | 60 restricciones (13 PK, 16 FK, 2 UNIQUE, 25 CHECK, 4 DEFAULT) |
| **4** | `req4_detalle_indices` | `sys.indexes`, `sys.index_columns`, `sys.columns`, `sys.tables`, `sys.schemas`, `STRING_AGG()` | 22 índices (incluyendo 5 compuestos y 3 únicos no-PK) |

---

### Requerimiento 1: Listado de tablas e índices existentes en el esquema `juego`
- **Vistas consultadas:** `sys.tables`, `sys.schemas` y `sys.indexes`.
- **Explicación técnica:**
  - Se consultan por separado las tablas (`sys.tables` unida con `sys.schemas` por `schema_id`) y los índices (`sys.indexes` unida con `sys.tables` por `object_id` y filtrando `i.type > 0`).
  - El filtro `i.type > 0` excluye las entradas de tipo `0` (`HEAP`), que representan tablas sin índice clustered y no corresponden a índices reales.
  - Al presentar tablas e índices en dos paneles independientes dentro de la interfaz, cualquier tabla creada sin índices sigue apareciendo correctamente en el listado de tablas.

### Requerimiento 2: Cantidad total de tablas y cantidad de índices por tabla
- **Vistas consultadas:** `sys.tables`, `sys.schemas` y `sys.indexes`.
- **Explicación técnica:**
  - El total de tablas y el total de índices se obtienen mediante consultas agregadas `COUNT(*)` sobre `sys.tables` y `sys.indexes` (`i.type > 0`).
  - Para la cantidad de índices por tabla se utiliza un `LEFT JOIN sys.indexes i ON i.object_id = t.object_id AND i.type > 0` con `COUNT(i.index_id)` agrupado por `t.name`. Colocar la condición `i.type > 0` en la cláusula `ON` (y no en `WHERE`) garantiza que una tabla sin índices (heap) aparezca con conteo `0` en lugar de quedar excluida.

### Requerimiento 3: Restricciones existentes en el esquema `juego`
- **Vistas consultadas:** `sys.key_constraints`, `sys.foreign_keys`, `sys.check_constraints`, `sys.default_constraints`, `sys.tables`, `sys.schemas`, `sys.index_columns` y `sys.columns`.
- **Explicación técnica:**
  - SQL Server almacena cada familia de restricciones en una vista especializada. La consulta unifica las cuatro fuentes mediante `UNION ALL`:
    - `sys.key_constraints`: aporta las **claves primarias** (`type = 'PK'`) y restricciones **`UNIQUE`** (`type = 'UQ'`), cruzando `unique_index_id` con `sys.index_columns` y `sys.columns` para mostrar las columnas involucradas.
    - `sys.foreign_keys`: aporta las **claves foráneas**, utilizando `parent_object_id` (tabla origen) y `referenced_object_id` (tabla referenciada).
    - `sys.check_constraints`: aporta las restricciones **`CHECK`** junto con su expresión lógica (`definition`).
    - `sys.default_constraints`: aporta las restricciones **`DEFAULT`**, unidas a `sys.columns` mediante `parent_column_id` para mostrar la columna y el valor por defecto (`definition`).
  - En la interfaz se muestran tarjetas de conteo por tipo y filtros interactivos por tipo de restricción y por tabla.

### Requerimiento 4: Detalle completo de cada índice del esquema `juego`
- **Vistas consultadas:** `sys.indexes`, `sys.index_columns`, `sys.columns`, `sys.tables` y `sys.schemas`.
- **Explicación técnica:**
  - Se une `sys.indexes` con `sys.index_columns` (`ic.is_included_column = 0` para considerar únicamente las columnas clave que definen el orden del árbol B+) y `sys.columns`.
  - Para índices compuestos, la función `STRING_AGG(CAST(ic.key_ordinal AS VARCHAR(10)) + '. ' + c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal)` garantiza que las columnas se muestren exactamente en su orden clave (por ejemplo, `ix_partida_temporada_fecha` → `1. id_temporada, 2. fecha_inicio`).
  - Se reportan además: cantidad de columnas clave, unicidad (`i.is_unique`), tipo físico (`i.type_desc`: `CLUSTERED` o `NONCLUSTERED`), origen del índice (`i.is_primary_key` → Clave primaria, `i.is_unique_constraint` → Restricción UNIQUE, o Índice explícito como `ux_jugador_nick`) y estado (`i.is_disabled`).

---

## 4. [Pendiente de anexar por el equipo] Requerimientos 5 al 10

- **Requerimiento 5 (Triggers):** vistas `sys.triggers`, `sys.trigger_events`, `sys.tables`, `sys.schemas`.
- **Requerimiento 6 (Tamaño de tablas):** vistas `sys.partitions`, `sys.allocation_units`, `sys.indexes`, `sys.tables`.
- **Requerimientos 7 y 8 (Tamaño de columnas y registros):** vistas `sys.columns`, `sys.types`, `sys.tables`.
- **Requerimiento 9 (Factor de bloqueo):** cálculo sobre páginas de 8192 bytes para tablas e índices.
- **Requerimiento 10 (Costo de consulta de igualdad):** detección de índice por `key_ordinal = 1`, `sys.dm_db_index_physical_stats`, accesos a disco y tiempo a 17 MB/s.

## 5. [Pendiente de anexar por el equipo] Supuestos Utilizados en los Cálculos

- Página de datos de SQL Server: `8192` bytes.
- Tamaño estimado de registro: suma de tamaños máximos de columnas (`max_length`).
- Factor de bloqueo, páginas estimadas, accesos a disco y velocidad de transferencia (`17 MB/s`).
