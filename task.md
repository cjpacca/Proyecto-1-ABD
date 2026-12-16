# Plan Maestro de Tareas — Proyecto #1: ArenaUCV (ABD)

> **Objetivo:** Desarrollar una aplicación de escritorio en Python con interfaz gráfica que consulte dinámicamente el **Diccionario de Datos de Microsoft SQL Server** sobre la base de datos `ArenaUCV` (esquema `juego`) y genere reportes técnicos estructurados en tiempo real.
>
> **Fecha de entrega:** 22/01/2027 (vía Google Classroom, incluye defensa).

---

## Estado Actual del Proyecto (Avance y Pendientes)

### Ya implementado y verificado
- **Entorno y Base de Datos (`ArenaUCV` / esquema `juego`):** scripts oficiales ejecutados en orden (`13` tablas, `22` índices, `60` restricciones, `3` triggers, `593` filas).
- **Arquitectura base y conexión ODBC (`arena_ucv/`):**
  - `config.py` con variables centralizadas (`SERVER`, `DATABASE`, `USERNAME`, `PASSWORD`, `DRIVER`, `SCHEMA`).
  - `db/connection.py` con `get_connection()`, `execute_query()`, `execute_scalar()`, `test_connection()` y soporte automático para Autenticación de Windows si `USERNAME` está vacío.
  - `requirements.txt` y guía técnica de integración en `arena_ucv/README.md`.
- **Esqueleto de la GUI (`CustomTkinter` + `ttk.Treeview`):**
  - `ui/app.py` con navegación para los 10 requerimientos, barra de estado de conexión en vivo, tema Oscuro/Claro y registro modular `VIEW_FACTORIES`.
  - `ui/widgets.py` con componentes reutilizables (`ViewHeader`, `StatCard`, `DataTable`, `ErrorBanner`, `PlaceholderView`).
- **Requerimientos 1, 2, 3 y 4 completos y probados en vivo** (`db/queries_diccionario.py` + `ui/views/req1_a_4.py`), incluyendo prueba de dinamismo (creación/eliminación temporal de tabla con PK/CHECK/DEFAULT/índice compuesto y tabla heap con 0 índices).
- **Borrador de documentación inicial:** `docs/doc_parte1_base_y_req1_a_4.md` (arquitectura, conexión, ejecución y explicación del Diccionario de Datos para los Reqs 1–4).

### Qué falta por hacerse
1. **Requerimientos 5 al 8** (`ui/views/req5_a_8.py` + consultas en `db/`): triggers, tamaño ocupado por cada tabla, tamaño estimado por registro y tamaño por columna en bytes.
2. **Requerimientos 9 y 10** (`ui/views/req9_a_10.py` + consultas/cálculos en `db/`): factor de bloqueo de tablas e índices (páginas de 8192 bytes) y estimador interactivo de consulta de igualdad (detección de índice utilizable, accesos a disco y tiempo a 17 MB/s).
3. **Pruebas integrales finales:** validación cruzada de los Reqs 5–10, escenarios de prueba del Req 10, prueba de dinamismo global y portabilidad en Windows/otra instancia.
4. **Documentación final (PDF) y entrega:** completar las secciones de Reqs 5–10 y supuestos matemáticos sobre la base de `docs/doc_parte1_base_y_req1_a_4.md`, exportar a PDF y empaquetar el `.zip` oficial.

---

## Fase 1: Preparación del Entorno y Base de Datos Oficial

- [x] **1.1. Configurar instancia de Microsoft SQL Server (2017 o superior)**
  - Instalar SQL Server (Express o Developer) de forma local o mediante contenedor Docker (`mcr.microsoft.com/mssql/server:2022-latest`).
  - Confirmar acceso con usuario/contraseña (por ejemplo `sa`) y puerto `1433` activo.
- [x] **1.2. Instalar dependencias del sistema y de Python**
  - Instalar el driver ODBC de Microsoft (`ODBC Driver 17 for SQL Server` o `ODBC Driver 18 for SQL Server`).
  - Crear entorno virtual de Python e instalar `pyodbc` y la librería de interfaz gráfica elegida (Tkinter, CustomTkinter o PyQt).
- [x] **1.3. Crear y poblar la base de datos oficial `ArenaUCV`**
  - Ejecutar los scripts oficiales **en el orden exacto y sin modificar su estructura ni datos**:
    1. `create_repositorio_sqlserver.sql` (crea la BD `ArenaUCV` y el esquema `juego`).
    2. `create_tables_sqlserver.sql` (crea las 13 tablas, restricciones, índices y triggers).
    3. `insert_tables_sqlserver.sql` (carga las 593 filas de prueba).
- [x] **1.4. Verificar integridad inicial de la base de datos**
  - Confirmar que existan las **13 tablas** del esquema `juego`: `region`, `jugador`, `clan`, `miembro_clan`, `personaje`, `habilidad`, `item`, `temporada`, `partida`, `participacion`, `compra`, `sancion` y `rango_temporada`.
  - Confirmar que existan **3 triggers** (`trg_compra_descuenta_saldo` y `trg_participacion_maximo` habilitados; `trg_sancion_permanente` deshabilitado).
  - Confirmar la presencia de los 5 tipos de restricciones (`PK`, `FK`, `UNIQUE`, `CHECK`, `DEFAULT`) y de índices simples, únicos y compuestos.

---

## Fase 2: Arquitectura Base y Configuración de Conexión

- [x] **2.1. Definir la estructura modular del repositorio**
  - Organizar el código separando configuración, acceso a datos, consultas al diccionario y vistas de interfaz gráfica (ejemplo: `config.py`, `db/`, `ui/`, `main.py`, `requirements.txt`).
- [x] **2.2. Implementar la configuración centralizada de conexión (`config.py`)**
  - Definir en una sección claramente visible al inicio del archivo (o en un módulo de configuración dedicado) las variables mínimas exigidas para facilitar la corrección en otra máquina:
    - `SERVER`
    - `DATABASE` (`"ArenaUCV"`)
    - `USERNAME`
    - `PASSWORD`
    - `DRIVER` (ej. `"ODBC Driver 17 for SQL Server"`)
  - Opcionalmente incluir `SCHEMA = "juego"` y `TrustServerCertificate` si se usa ODBC Driver 18.
  - Garantizar que los parámetros de conexión **no estén dispersos** en el resto del código.
- [x] **2.3. Desarrollar el módulo de conexión a SQL Server (`db/connection.py`)**
  - Crear función de conexión usando `pyodbc` y las variables de `config.py`.
  - Implementar utilidades reutilizables para ejecutar consultas `SELECT` y devolver encabezados de columna + filas (o diccionarios), cerrando correctamente cursores y conexiones.
  - Agregar manejo claro de excepciones (error de credenciales, servidor apagado, driver no instalado) para mostrar mensajes amigables en la interfaz.
- [x] **2.4. Mantener actualizado `requirements.txt`**
  - Listar todas las librerías de Python necesarias con sus versiones probadas.

---

## Fase 3: Interfaz Gráfica Base (GUI en Python)

- [x] **3.1. Diseñar y construir la ventana principal**
  - Implementar menú lateral, pestañas o selector claro que permita acceder a cada uno de los **10 requerimientos** sin escribir código SQL.
  - Garantizar que toda la interacción y presentación de resultados ocurra **dentro de la propia aplicación** (sin menús de consola ni abrir archivos externos como respuesta).
- [x] **3.2. Crear componentes visuales reutilizables**
  - Componente de tabla con encabezados legibles, ajuste de ancho de columnas y barras de desplazamiento vertical y horizontal.
  - Barra de estado o indicador de conexión a `ArenaUCV` (esquema `juego`).
  - Botón de **"Actualizar / Consultar"** en cada vista para re-ejecutar la consulta contra el Diccionario de Datos en tiempo real.
  - Tarjetas o paneles de resumen (por ejemplo, total de tablas, total de registros o resumen de costos del Req 10).
- [x] **3.3. Garantizar comportamiento 100% dinámico**
  - Prohibido hardcodear listas de tablas, columnas, índices o resultados esperados.
  - Cada consulta debe leer directamente del Diccionario de Datos en el momento en que el usuario abre o actualiza la vista.

---

## Fase 4: Implementación de los Requerimientos Funcionales (1 al 10)

### Requerimiento 1: Listado de tablas e índices del esquema `juego`
- [x] **4.1. Consulta al Diccionario de Datos**
  - Consultar `sys.tables`, `sys.schemas` y `sys.indexes` filtrando `s.name = 'juego'`.
  - Filtrar `i.type > 0` (para excluir heaps sin nombre cuando se listen índices) o mostrar claramente si una tabla no tiene índice.
- [x] **4.2. Vista en la interfaz**
  - Mostrar listado claro de las tablas existentes en `juego` y los índices asociados a cada una.

### Requerimiento 2: Cantidad total de tablas e índices por tabla
- [x] **4.3. Consulta al Diccionario de Datos**
  - Conteo total de tablas en el esquema `juego` (`COUNT(*)` sobre `sys.tables` + `sys.schemas`).
  - Conteo de índices definidos por cada tabla (`LEFT JOIN sys.indexes` con `i.type > 0` y `GROUP BY t.name`, incluyendo tablas con 0 índices si existieran).
- [x] **4.4. Vista en la interfaz**
  - Mostrar de forma destacada el total de tablas y una tabla con cada nombre de tabla y su cantidad de índices.

### Requerimiento 3: Restricciones existentes en el esquema `juego`
- [x] **4.5. Consulta al Diccionario de Datos**
  - Consolidar los 5 tipos de restricciones exigidos, señalando **nombre de la restricción**, **tabla asociada** y **tipo**:
    - Clave primaria (`PRIMARY KEY`) y `UNIQUE`: desde `sys.key_constraints` (`type IN ('PK', 'UQ')`).
    - Clave foránea (`FOREIGN KEY`): desde `sys.foreign_keys`.
    - `CHECK`: desde `sys.check_constraints`.
    - `DEFAULT`: desde `sys.default_constraints`.
  - Filtrar todas por el esquema `juego` (uniendo con `sys.tables` y `sys.schemas`).
- [x] **4.6. Vista en la interfaz**
  - Mostrar la tabla consolidada de restricciones (opcionalmente con filtro por tabla o por tipo de restricción para mejorar la legibilidad).

### Requerimiento 4: Detalle completo de cada índice del esquema
- [x] **4.7. Consulta al Diccionario de Datos**
  - Consultar `sys.indexes`, `sys.index_columns`, `sys.columns`, `sys.tables` y `sys.schemas`.
  - Obtener por cada índice:
    - Tabla y nombre del índice.
    - Columnas que lo conforman **en su orden exacto** (`ic.key_ordinal`, filtrando `ic.is_included_column = 0` para las columnas clave, y distinguiendo si hubiera columnas incluidas).
    - Si es único o no (`i.is_unique`).
    - Tipo físico (`i.type_desc`: `CLUSTERED` o `NONCLUSTERED`).
    - Origen: si fue creado por clave primaria (`i.is_primary_key`) o por restricción `UNIQUE` (`i.is_unique_constraint`), o si es un índice explícito.
- [x] **4.8. Vista en la interfaz**
  - Presentar cada índice con sus columnas ordenadas (por ejemplo `id_temporada, fecha_inicio` o una fila por columna indicando posición ordinal) y todos sus atributos relevantes.

### Requerimiento 5: Triggers del esquema `juego`
- [ ] **4.9. Consulta al Diccionario de Datos**
  - Consultar `sys.triggers`, `sys.trigger_events`, `sys.tables` y `sys.schemas` (filtrando triggers de tabla en el esquema `juego`).
  - Extraer:
    - Nombre del trigger (`tr.name`).
    - Tabla que lo activa (`t.name`).
    - Momento/tipo: `INSTEAD OF` vs `AFTER` (`tr.is_instead_of_trigger`).
    - Eventos que lo activan (`INSERT`, `UPDATE`, `DELETE` desde `sys.trigger_events.type_desc`, concatenados si tiene más de uno, como `trg_participacion_maximo`).
    - Estado: habilitado o deshabilitado (`tr.is_disabled`).
- [ ] **4.10. Vista en la interfaz**
  - Mostrar tabla con todos los triggers y resaltar claramente su estado (verificando que `trg_sancion_permanente` aparezca como deshabilitado).

### Requerimiento 6: Tamaño ocupado por cada tabla
- [ ] **4.11. Consulta al Diccionario de Datos**
  - Consultar `sys.tables`, `sys.schemas`, `sys.indexes`, `sys.partitions` y `sys.allocation_units`.
  - Calcular el espacio ocupado por tabla (en KB y/o MB) a partir de las páginas asignadas (`total_pages`, `used_pages`, `data_pages` × 8 KB), evitando duplicar el conteo de filas al agrupar índices.
- [ ] **4.12. Vista en la interfaz**
  - Mostrar por tabla: cantidad de filas, espacio total reservado, espacio usado y espacio de datos/índices en KB (y MB si aporta claridad).

### Requerimiento 7 y 8: Tamaño de cada columna (bytes) y tamaño estimado de cada registro (bytes)
- [ ] **4.13. Consulta al Diccionario de Datos para columnas (Req 8)**
  - Consultar `sys.columns`, `sys.types`, `sys.tables` y `sys.schemas` para el esquema `juego`.
  - Obtener por cada columna: tabla, nombre de columna, tipo de dato (con longitud/precisión/escala) y **tamaño máximo en bytes**.
  - Verificar cuidadosamente el valor de `c.max_length` en SQL Server para todos los tipos presentes en `ArenaUCV`:
    - `CHAR(n)` / `VARCHAR(n)` → `n` bytes.
    - `NVARCHAR(n)` → `2 * n` bytes (`sys.columns.max_length` ya lo devuelve en bytes; ej. `NVARCHAR(20)` = 40 bytes).
    - `TINYINT` (1), `BIT` (1), `SMALLINT` (2), `INT` (4), `DATE` (3), `DATETIME2(0)` (6), `DECIMAL(4,1)` (5).
    - Manejar posibles tipos `MAX` (`max_length = -1`) documentando el supuesto si se llegara a crear una tabla de prueba.
- [ ] **4.14. Cálculo del tamaño estimado de cada registro (Req 7)**
  - Sumar el tamaño máximo en bytes de todas las columnas de cada tabla (`SUM(max_length)`), cumpliendo el supuesto oficial del enunciado.
- [ ] **4.15. Vistas en la interfaz**
  - Vista para Req 8: listado de columnas con su tipo y tamaño en bytes (con selector/filtro por tabla para facilitar lectura).
  - Vista para Req 7: tabla resumen con cada tabla y el tamaño estimado de su registro en bytes.

### Requerimiento 9: Factor de bloqueo de tablas e índices
- [ ] **4.16. Consulta y cálculo para tablas**
  - Asumir páginas de **8192 bytes** y registros fijos no extensibles.
  - Calcular: `factor_bloqueo_tabla = 8192 // tamaño_estimado_registro` (parte entera).
  - Calcular opcionalmente las páginas estimadas (`ceil(cantidad_registros / factor_bloqueo_tabla)`), reutilizable para Req 10.
- [ ] **4.17. Consulta y cálculo para índices**
  - Para cada índice del esquema `juego`, obtener el tamaño estimado de su registro sumando el tamaño en bytes de **las columnas que conforman el índice** (`sys.index_columns` + `sys.columns`).
  - Documentar si se incluye o no algún puntero/overhead adicional en los supuestos (el enunciado indica que el registro del índice está formado por las columnas del índice).
  - Calcular: `factor_bloqueo_indice = 8192 // tamaño_registro_indice` (parte entera).
- [ ] **4.18. Vista en la interfaz**
  - Mostrar claramente dos secciones (o una tabla con selector Tablas / Índices) con tamaño de registro en bytes y factor de bloqueo calculado.

### Requerimiento 10: Estimador de costo de consulta de igualdad (accesos a disco y tiempo)
- [ ] **4.19. Carga dinámica de selectores en la interfaz**
  - Desplegable de **Tabla**: poblado dinámicamente desde `sys.tables` (esquema `juego`).
  - Desplegable de **Campo/Columna**: actualizado dinámicamente al cambiar la tabla, consultando `sys.columns`.
  - Campo de texto para que el usuario escriba el **valor buscado** (mostrar la consulta simulada `SELECT * FROM juego.<tabla> WHERE <campo> = <valor>`).
- [ ] **4.20. Detección de índice utilizable**
  - Consultar el Diccionario de Datos para verificar si existe al menos un índice sobre esa tabla cuya **primera columna clave** (`key_ordinal = 1`, `is_included_column = 0`) coincida con el campo seleccionado.
  - Mostrar claramente si existe índice usable, cuál es su nombre, si es `CLUSTERED` o `NONCLUSTERED` y si es único.
- [ ] **4.21. Estimación de páginas, accesos a disco y tiempo**
  - Obtener cantidad de registros de la tabla (`sys.partitions` o `COUNT(*)`).
  - Calcular **páginas estimadas de la tabla**: `ceil(cantidad_registros / factor_bloqueo_tabla)` (mínimo 1 si la tabla tiene registros; manejar tablas vacías).
  - Calcular **accesos a disco**:
    - **Sin índice utilizable:** todas las páginas estimadas de la tabla (escaneo completo).
    - **Con índice utilizable:** niveles del índice (obtenidos de `sys.dm_db_index_physical_stats` mediante `index_depth` o estimados logarítmicamente usando el factor de bloqueo del índice) + acceso a página de datos (aclarar en supuestos la diferencia entre índice clustered y nonclustered, así como claves únicas vs no únicas).
  - Calcular **tiempo estimado**:
    - `tiempo = (accesos * 8192) / velocidad_transferencia`, con velocidad promedio de **17 MB/s** (definir y documentar si `1 MB = 1024 * 1024` bytes o `10^6` bytes; presentar en segundos y milisegundos).
- [ ] **4.22. Vista de resultados del estimador**
  - Presentar de forma clara y desglosada: existencia de índice, índice seleccionado, cantidad de registros, factor de bloqueo, páginas estimadas, niveles del índice (si aplica), accesos a disco estimados y tiempo estimado.

---

## Fase 5: Pruebas Integrales y Validación Dinámica

- [ ] **5.1. Validación de exactitud de resultados**
  - Contrastar manualmente los resultados de los 10 requerimientos contra los scripts `create_tables_sqlserver.sql` y `insert_tables_sqlserver.sql`.
  - Probar el Req 10 con al menos 4 escenarios:
    - Campo con PK simple (ej. `jugador.id_jugador`).
    - Campo que es primera columna de un índice compuesto (ej. `partida.id_temporada`).
    - Campo que es segunda columna de un índice compuesto (ej. `partida.fecha_inicio` → NO sirve el índice).
    - Campo sin índice (ej. `jugador.pais`).
- [ ] **5.2. Prueba de dinamismo del Diccionario de Datos**
  - Crear temporalmente una tabla nueva, un índice nuevo y/o deshabilitar un trigger en SQL Server.
  - Verificar que la aplicación refleja los cambios al volver a consultar **sin modificar ni reiniciar el código**. *(Reqs 1–4 ya validados en vivo; pendiente validar Reqs 5–10 al integrarlos).*
- [ ] **5.3. Prueba de portabilidad de conexión**
  - Verificar que cambiando únicamente las variables en `config.py` la aplicación corre limpiamente en otra computadora/instancia de SQL Server.
- [ ] **5.4. Restauración de la base de datos oficial**
  - Re-ejecutar los 3 scripts oficiales en orden para garantizar que el ambiente quede exactamente igual al provisto por la cátedra antes de la entrega y defensa.

---

## Fase 6: Documentación (PDF), Empaquetado y Defensa

- [ ] **6.1. Redactar la Documentación Técnica (PDF)**
  - **Descripción general de la solución:** arquitectura del programa, librerías utilizadas y flujo de funcionamiento.
  - **Uso del Diccionario de Datos:** explicación detallada requerimiento por requerimiento (1 al 10) indicando exactamente qué vistas de catálogo (`sys.*`) y funciones del sistema se consultan y para qué.
  - **Supuestos utilizados en los cálculos:** tamaño de página (8192 bytes), tamaño máximo de columnas/registros, factor de bloqueo en tablas e índices, estimación de páginas, niveles del índice, accesos a disco y conversión de 17 MB/s.
  - **Instrucciones de ejecución y configuración de conexión:** requisitos previos, instalación de dependencias (`pip install -r requirements.txt`), dónde y cómo editar las variables de conexión (`SERVER`, `DATABASE`, `USERNAME`, `PASSWORD`, `DRIVER`) y cómo iniciar la app.
- [ ] **6.2. Limpieza y empaquetado final**
  - Eliminar archivos temporales (`__pycache__`, `.venv`, notas internas).
  - Crear el archivo `.zip` con el nombre oficial: `<NombreApellido1>_<NombreApellido2>_<NombreApellido3>.zip`.
  - Verificar que el `.zip` contenga: código fuente completo y funcional, `requirements.txt` y documentación en PDF.
- [ ] **6.3. Preparación para la defensa**
  - Repasar cada consulta al Diccionario de Datos, las fórmulas de los Reqs 6–10 y el funcionamiento de la interfaz en vivo.
