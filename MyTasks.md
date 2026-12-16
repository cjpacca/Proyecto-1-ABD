# Mis Tareas — Parte Inicial del Proyecto #1: ArenaUCV

> **Alcance asignado:** Base técnica completa del proyecto (entorno SQL Server, arquitectura en Python, módulo de conexión configurable y esqueleto de la GUI reutilizable) + implementación completa de los **Requerimientos 1, 2, 3 y 4** (consultas al Diccionario de Datos + vistas en la interfaz) + documentación correspondiente para que el resto del equipo pueda acoplar los Requerimientos 5 al 10 sin fricción.

---

## Bloque 1: Levantar Microsoft SQL Server en Linux (Reemplazo de SQLite)

> **Nota técnica:** SQLite no es compatible con este proyecto porque las evaluaciones se hacen sobre vistas de catálogo específicas de SQL Server (`sys.*`), tipos propios (`NVARCHAR`, `DATETIME2`, `TINYINT`, `BIT`), el esquema `juego` y conexión ODBC. Dado que ya cuentas con **Docker** y **Python 3.12**, levantarás una instancia oficial de SQL Server 2022 en contenedor.

- [x] **1.1. Levantar contenedor de SQL Server 2022 en Docker**
  - Ejecutar el contenedor `mcr.microsoft.com/mssql/server:2022-latest` exponiendo el puerto `1433` y configurando una contraseña segura para `sa`.
  - Verificar que el servicio esté activo y respondiendo en `localhost,1433`.
- [x] **1.2. Instalar driver ODBC de SQL Server para Linux y dependencias Python**
  - Instalar `unixodbc` y el driver oficial de Microsoft (`msodbcsql17` o `msodbcsql18`) en Ubuntu.
  - Crear un entorno virtual `.venv` e instalar `pyodbc` y la librería de interfaz gráfica elegida (Tkinter o CustomTkinter).
  - Confirmar con `odbcinst -q -d` el nombre exacto del driver instalado para configurarlo en `config.py`.
- [x] **1.3. Ejecutar los 3 scripts oficiales de la base de datos `ArenaUCV`**
  - Correr en orden exacto (sin modificar los archivos originales):
    1. `create_repositorio_sqlserver.sql`
    2. `create_tables_sqlserver.sql`
    3. `insert_tables_sqlserver.sql`
  - Validar desde Python (o `sqlcmd` dentro del contenedor) que:
    - Exista la BD `ArenaUCV` y el esquema `juego`.
    - Estén creadas las **13 tablas** y cargadas las **593 filas**.
    - Estén presentes los **22 índices** y los **3 triggers**.

---

## Bloque 2: Arquitectura Base y Conexión Configurable

- [x] **2.1. Crear la estructura de carpetas del proyecto**
  - Organizar el repositorio de forma limpia para facilitar el trabajo paralelo en equipo:
    ```text
    arena_ucv/
    ├── config.py              # Variables de conexión exigidas por el enunciado
    ├── requirements.txt       # Dependencias del proyecto
    ├── main.py                # Punto de entrada de la aplicación
    ├── db/
    │   ├── __init__.py
    │   ├── connection.py      # Conexión ODBC y ejecución genérica de queries
    │   └── queries_diccionario.py  # Consultas SQL (empezando con Reqs 1–4)
    └── ui/
        ├── __init__.py
        ├── app.py             # Ventana principal y menú de los 10 requerimientos
        ├── widgets.py         # Tabla reutilizable con scroll y barra de estado
        └── views/             # Vistas separadas por requerimiento/bloque
            ├── __init__.py
            └── req1_a_4.py    # Vistas funcionales de los Reqs 1, 2, 3 y 4
    ```
- [x] **2.2. Implementar `config.py` siguiendo el estándar del enunciado**
  - Definir de forma clara al inicio del archivo:
    - `SERVER = "localhost"`
    - `DATABASE = "ArenaUCV"`
    - `USERNAME = "sa"`
    - `PASSWORD = "..."`
    - `DRIVER = "ODBC Driver 17 for SQL Server"` (o el instalado, documentando cómo cambiarlo).
    - `SCHEMA = "juego"`
- [x] **2.3. Implementar `db/connection.py`**
  - Función `get_connection()` que construya la cadena de conexión leyendo únicamente `config.py`.
  - Función auxiliar `execute_query(sql, params=None)` que ejecute la consulta en tiempo real, devuelva `(columnas, filas)` y cierre siempre cursor y conexión.
  - Función `test_connection()` para verificar conectividad al abrir la interfaz y mostrar un error entendible si SQL Server no está disponible o las credenciales son incorrectas.
- [x] **2.4. Crear `requirements.txt`**
  - Incluir `pyodbc` y la librería de GUI seleccionada (si aplica).

---

## Bloque 3: Esqueleto de la Interfaz Gráfica (GUI)

- [x] **3.1. Construir la ventana principal (`ui/app.py`)**
  - Diseñar una navegación clara (menú lateral o pestañas) con entradas para los **10 requerimientos** del proyecto.
  - Dejar los Reqs 1–4 completamente conectados y los Reqs 5–10 preparados con vistas placeholder claras ("Pendiente de integración") para que el resto del equipo solo deba implementar su módulo y registrarlo.
  - Agregar indicador visual de conexión (servidor/BD/esquema) y botón global o por vista de **"Actualizar consulta"**.
- [x] **3.2. Construir el componente de tabla reutilizable (`ui/widgets.py`)**
  - Implementar un widget de tabla (ej. basado en `ttk.Treeview`) con:
    - Encabezados dinámicos según las columnas retornadas por SQL Server.
    - Scrollbar vertical y horizontal.
    - Ajuste automático razonable de anchos y filas alternadas para buena legibilidad.
    - Soporte para actualizar/limpiar datos en vivo sin reiniciar la app.

---

## Bloque 4: Implementación de los Requerimientos 1, 2, 3 y 4

### Requerimiento 1: Tablas e índices del esquema `juego`
- [x] **4.1. Consulta SQL en `db/queries_diccionario.py`**
  - Listar las tablas del esquema `juego` (`sys.tables` + `sys.schemas`).
  - Listar los índices del esquema `juego` asociados a su tabla (`sys.indexes` con `i.type > 0` para excluir heaps, o `LEFT JOIN` para no omitir tablas sin índice).
- [x] **4.2. Vista GUI del Req 1**
  - Mostrar claramente las tablas del esquema `juego` y los índices existentes en cada una.
  - Verificar contra la BD oficial: **13 tablas** y **22 índices**.

### Requerimiento 2: Cantidad total de tablas e índices por tabla
- [x] **4.3. Consulta SQL en `db/queries_diccionario.py`**
  - Consulta de total de tablas en `juego` (`COUNT(*)`).
  - Consulta de cantidad de índices por tabla (`LEFT JOIN sys.indexes` con `i.type > 0`, `GROUP BY t.name`, ordenado por nombre de tabla).
- [x] **4.4. Vista GUI del Req 2**
  - Mostrar una tarjeta/etiqueta destacada con el **total de tablas** (13 en la BD oficial) y la tabla con el conteo de índices por tabla (ej. `jugador` debe mostrar 3 índices: `pk_jugador`, `uq_jugador_correo`, `ux_jugador_nick`).

### Requerimiento 3: Restricciones del esquema `juego`
- [x] **4.5. Consulta SQL en `db/queries_diccionario.py`**
  - Unificar mediante `UNION ALL` los 5 tipos de restricciones del esquema `juego`:
    - `PRIMARY KEY` y `UNIQUE` desde `sys.key_constraints`.
    - `FOREIGN KEY` desde `sys.foreign_keys`.
    - `CHECK` desde `sys.check_constraints`.
    - `DEFAULT` desde `sys.default_constraints`.
  - Retornar: nombre de la restricción, tabla asociada y tipo legible (`Clave primaria`, `Clave foránea`, `UNIQUE`, `CHECK`, `DEFAULT`).
- [x] **4.6. Vista GUI del Req 3**
  - Mostrar todas las restricciones en tabla legible y añadir un filtro opcional por tipo o por tabla para facilitar la revisión en la defensa.

### Requerimiento 4: Detalle de cada índice del esquema `juego`
- [x] **4.7. Consulta SQL en `db/queries_diccionario.py`**
  - Consultar `sys.indexes`, `sys.index_columns`, `sys.columns`, `sys.tables` y `sys.schemas`.
  - Obtener por cada índice:
    - Tabla y nombre del índice.
    - Columnas que lo conforman **en su orden exacto** (`ic.key_ordinal`, filtrando `ic.is_included_column = 0`).
    - Si es único (`i.is_unique` → Sí / No).
    - Tipo de índice (`i.type_desc`: `CLUSTERED` / `NONCLUSTERED`).
    - Origen: creado por Clave Primaria (`i.is_primary_key`), por restricción `UNIQUE` (`i.is_unique_constraint`), o índice explícito.
- [x] **4.8. Vista GUI del Req 4**
  - Presentar la información agrupada por índice (mostrando las columnas ordenadas como `id_temporada, fecha_inicio` o en detalle ordenado) y verificar los casos clave de `ArenaUCV`:
    - Índices compuestos en orden correcto: `pk_miembro_clan (id_clan, id_jugador)`, `pk_participacion (id_partida, id_jugador)`, `pk_rango_temporada (id_jugador, id_temporada)`, `ix_partida_temporada_fecha (id_temporada, fecha_inicio)` y `ix_compra_jugador_fecha (id_jugador, fecha_compra)`.
    - Distinción entre índice único explícito (`ux_jugador_nick`: único = Sí, origen = Índice explícito) y restricciones `UNIQUE` (`uq_jugador_correo`, `uq_clan_etiqueta`: único = Sí, origen = Restricción UNIQUE).

---

## Bloque 5: Pruebas de mi Parte y Entrega al Equipo

- [x] **5.1. Probar dinamismo en vivo**
  - Crear temporalmente una tabla o un índice de prueba en `ArenaUCV`, presionar "Actualizar" en las vistas 1, 2, 3 y 4 y confirmar que aparecen de inmediato sin tocar el código.
  - Eliminar el objeto de prueba (o re-ejecutar los scripts oficiales) al finalizar.
- [x] **5.2. Redactar guía rápida para el equipo (`README.md`)**
  - Explicar cómo instalar dependencias, cómo configurar `config.py` en Windows o Linux y en qué archivos deben añadir sus consultas y vistas para los Reqs 5–10.
- [x] **5.3. Preparar mi sección de la Documentación Final (PDF)**
  - Redactar en limpio:
    - Arquitectura general de la aplicación.
    - Instrucciones de configuración de conexión y ejecución.
    - Explicación de las vistas de catálogo de SQL Server utilizadas en los **Requerimientos 1, 2, 3 y 4**.
