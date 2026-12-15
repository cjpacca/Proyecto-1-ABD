-- ============================================================
-- ArenaUCV — SQL Server 2017 o superior
-- Script: insert_tables_sqlserver.sql
-- Descripción: Carga los datos del sistema de juego en línea de ArenaUCV
--              (593 filas en 13 tablas). Es el tercero de los tres scripts.
--
-- Requisitos previos:
--     1. Ejecutar create_repositorio_sqlserver.sql.
--     2. Ejecutar create_tables_sqlserver.sql.
--
-- Notas:
--     - Las fechas usan el formato ISO 8601: AAAA-MM-DD y AAAA-MM-DD hh:mm:ss.
--     - El trigger trg_compra_descuenta_saldo descuenta del saldo de cada
--       jugador las gemas de sus compras: el saldo que se inserta en
--       jugador es el que tenía antes de comprar.
--     - El script puede ejecutarse de nuevo: primero borra los datos.
-- ============================================================

USE ArenaUCV;
GO

SET DATEFORMAT YMD;
GO

-- ============================================================
-- LIMPIEZA DE DATOS PARA PERMITIR REEJECUTAR EL SCRIPT
-- ============================================================

DELETE FROM juego.rango_temporada;
DELETE FROM juego.sancion;
DELETE FROM juego.compra;
DELETE FROM juego.participacion;
DELETE FROM juego.partida;
DELETE FROM juego.miembro_clan;
DELETE FROM juego.clan;
DELETE FROM juego.item;
DELETE FROM juego.habilidad;
DELETE FROM juego.personaje;
DELETE FROM juego.jugador;
DELETE FROM juego.temporada;
DELETE FROM juego.region;
GO

-- ============================================================
-- region (5 filas)
-- ============================================================

INSERT INTO juego.region (cod_region, nombre_region, zona_horaria)
VALUES
    (N'CAR', N'Caribe', N'UTC-04:00'),
    (N'AND', N'Andina', N'UTC-05:00'),
    (N'SUR', N'Cono Sur', N'UTC-03:00'),
    (N'NOR', N'Norteamérica', N'UTC-06:00'),
    (N'EUR', N'Europa', N'UTC+01:00');
GO

-- ============================================================
-- temporada (4 filas)
-- ============================================================

INSERT INTO juego.temporada (id_temporada, nombre_temporada, fecha_inicio, fecha_fin)
VALUES
    (1, N'2025 - Temporada I', '2025-01-13', '2025-06-29'),
    (2, N'2025 - Temporada II', '2025-07-14', '2025-12-21'),
    (3, N'2026 - Temporada I', '2026-01-12', '2026-06-28'),
    (4, N'2026 - Temporada II', '2026-07-13', '2026-12-20');
GO

-- ============================================================
-- jugador (40 filas)
-- ============================================================

INSERT INTO juego.jugador (id_jugador, nick, correo, pais, cod_region, fecha_registro, nivel, saldo_gemas, activo)
VALUES
    (1, N'ElLlanero', N'elllanero69@gmail.com', N'VE', N'CAR', '2022-06-20', 170, 975, 1),
    (2, N'Zeta_07', N'zeta_07@gmail.com', N'VE', N'CAR', '2024-05-25', 97, 1650, 1),
    (3, N'ÑoMeRindo', N'nomerindo@gmail.com', N'VE', N'CAR', '2024-01-31', 117, 535, 1),
    (4, N'LaMáquina', N'lamaquina@gmail.com', N'VE', N'CAR', '2024-04-07', 129, 2170, 1),
    (5, N'Guayabo', N'guayabo@gmail.com', N'VE', N'CAR', '2023-03-17', 164, 1520, 1),
    (6, N'Pana_Gamer', N'pana_gamer@gmail.com', N'VE', N'CAR', '2024-12-07', 70, 0, 1),
    (7, N'CachapaPro', N'cachapapro@yahoo.com', N'VE', N'CAR', '2025-10-13', 57, 1040, 1),
    (8, N'Ñandú★', N'nandu73@gmail.com', N'VE', N'CAR', '2023-07-01', 153, 1860, 1),
    (9, N'Morena27', N'morena27@yahoo.com', N'VE', N'CAR', '2023-05-28', 157, 2400, 1),
    (10, N'ReyDelLag', N'reydellag62@gmail.com', N'DO', N'CAR', '2024-12-09', 67, 780, 1),
    (11, N'Tumbao', N'tumbao@gmail.com', N'DO', N'CAR', '2025-09-14', 47, 2400, 1),
    (12, N'KiskeyaX', N'kiskeyax@hotmail.com', N'DO', N'CAR', '2023-07-11', 154, 3545, 1),
    (13, N'Canalero', N'canalero@gmail.com', N'PA', N'CAR', '2024-05-19', 124, 5135, 1),
    (14, N'BoricuaFlow', N'boricuaflow98@outlook.com', N'PR', N'CAR', '2024-07-30', 117, 3565, 1),
    (15, N'Malecón', N'malecon@outlook.com', N'CU', N'CAR', '2025-01-17', 81, 1700, 0),
    (16, N'Tormenta⚡', N'tormenta26@hotmail.com', N'VE', N'CAR', '2023-08-10', 133, 1650, 1),
    (17, N'Parcero99', N'parcero99@gmail.com', N'CO', N'AND', '2022-11-03', 187, 290, 1),
    (18, N'Caleño_Z', N'caleno_z@gmail.com', N'CO', N'AND', '2023-06-26', 125, 780, 1),
    (19, N'Arepita', N'arepita88@gmail.com', N'CO', N'AND', '2023-08-10', 124, 3280, 1),
    (20, N'Cumbia', N'cumbia21@gmail.com', N'CO', N'AND', '2024-12-10', 70, 1525, 1),
    (21, N'Inca_Ryu', N'inca_ryu@yahoo.com', N'PE', N'AND', '2023-06-13', 150, 1990, 1),
    (22, N'Chasqui', N'chasqui@gmail.com', N'PE', N'AND', '2024-01-12', 139, 120, 1),
    (23, N'MachuPixel', N'machupixel96@gmail.com', N'PE', N'AND', '2022-12-30', 151, 1825, 1),
    (24, N'Quiteño', N'quiteno@yahoo.com', N'EC', N'AND', '2022-10-27', 154, 1900, 1),
    (25, N'Galápago', N'galapago@gmail.com', N'EC', N'AND', '2024-11-13', 62, 4130, 1),
    (26, N'Illimani', N'illimani91@yahoo.com', N'BO', N'AND', '2025-08-23', 69, 3895, 1),
    (27, N'Llamita', N'llamita@gmail.com', N'PE', N'AND', '2024-04-02', 108, 1430, 1),
    (28, N'Cóndor_GG', N'condor_gg@gmail.com', N'CO', N'AND', '2024-05-06', 112, 3405, 1),
    (29, N'Che_Pibe', N'che_pibe@outlook.com', N'AR', N'SUR', '2022-10-11', 152, 1650, 1),
    (30, N'Gaucho', N'gaucho86@hotmail.com', N'AR', N'SUR', '2023-01-21', 134, 3365, 1),
    (31, N'Tanguero', N'tanguero@gmail.com', N'AR', N'SUR', '2025-01-19', 55, 1390, 1),
    (32, N'LaPampa', N'lapampa73@gmail.com', N'AR', N'SUR', '2025-01-06', 85, 3375, 1),
    (33, N'Fernet', N'fernet@gmail.com', N'AR', N'SUR', '2024-08-25', 115, 2920, 0),
    (34, N'Huaso_Pro', N'huaso_pro59@gmail.com', N'CL', N'SUR', '2024-01-21', 111, 2055, 1),
    (35, N'Cachai', N'cachai@gmail.com', N'CL', N'SUR', '2025-10-28', 42, 3110, 1),
    (36, N'Andes_Sur', N'andes_sur33@hotmail.com', N'CL', N'SUR', '2023-03-02', 156, 2400, 1),
    (37, N'Mapuche', N'mapuche40@outlook.com', N'CL', N'SUR', '2025-05-15', 45, 1910, 1),
    (38, N'Charrúa', N'charrua@gmail.com', N'UY', N'SUR', '2023-09-12', 126, 2400, 1),
    (39, N'Mate_Amargo', N'mate_amargo@gmail.com', N'UY', N'SUR', '2024-09-16', 93, 520, 1),
    (40, N'Guaraní', N'guarani44@outlook.com', N'PY', N'SUR', '2025-03-02', 71, 2625, 1);
GO

-- ============================================================
-- clan (6 filas)
-- ============================================================

INSERT INTO juego.clan (id_clan, nombre_clan, etiqueta, fecha_fundacion, id_lider)
VALUES
    (1, N'Los Llaneros', N'LLAN', '2023-04-02', 1),
    (2, N'Tiburones de Margarita', N'TIBU', '2024-01-20', 5),
    (3, N'Guardianes del Ávila', N'GAVI', '2024-08-11', 3),
    (4, N'Tormenta Andina', N'TAND', '2023-09-05', 17),
    (5, N'Cóndores', N'COND', '2025-03-14', 18),
    (6, N'Furia Austral', N'FAUS', '2023-11-27', 29);
GO

-- ============================================================
-- miembro_clan (30 filas)
-- ============================================================

INSERT INTO juego.miembro_clan (id_clan, id_jugador, fecha_ingreso, rol)
VALUES
    (1, 1, '2023-04-02', N'lider'),
    (1, 16, '2026-03-28', N'oficial'),
    (1, 7, '2026-09-24', N'miembro'),
    (1, 9, '2024-05-11', N'miembro'),
    (1, 14, '2024-08-04', N'miembro'),
    (2, 5, '2024-01-20', N'lider'),
    (2, 12, '2024-08-13', N'oficial'),
    (2, 4, '2024-11-19', N'miembro'),
    (2, 13, '2025-12-13', N'miembro'),
    (2, 2, '2025-02-10', N'miembro'),
    (3, 3, '2024-08-11', N'lider'),
    (3, 8, '2025-02-24', N'oficial'),
    (3, 10, '2025-04-02', N'miembro'),
    (3, 6, '2026-07-04', N'miembro'),
    (3, 11, '2026-01-20', N'miembro'),
    (4, 17, '2023-09-05', N'lider'),
    (4, 25, '2026-02-23', N'oficial'),
    (4, 20, '2026-08-10', N'miembro'),
    (4, 26, '2026-10-11', N'miembro'),
    (4, 27, '2026-04-07', N'miembro'),
    (5, 18, '2025-03-14', N'lider'),
    (5, 28, '2026-10-05', N'oficial'),
    (5, 22, '2025-06-17', N'miembro'),
    (5, 19, '2025-10-05', N'miembro'),
    (6, 29, '2023-11-27', N'lider'),
    (6, 35, '2026-06-24', N'oficial'),
    (6, 37, '2025-12-29', N'miembro'),
    (6, 36, '2024-08-09', N'miembro'),
    (6, 30, '2024-05-01', N'miembro'),
    (6, 34, '2025-07-08', N'miembro');
GO

-- ============================================================
-- personaje (16 filas)
-- ============================================================

INSERT INTO juego.personaje (id_personaje, nombre_personaje, clase, dificultad, fecha_lanzamiento, precio_gemas)
VALUES
    (1, N'Tepuy', N'tanque', 1, '2022-05-10', 450),
    (2, N'Morrocoy', N'tanque', 2, '2022-05-10', 450),
    (3, N'Araguaney', N'soporte', 1, '2022-05-10', 450),
    (4, N'Cocuyo', N'soporte', 2, '2022-09-20', 900),
    (5, N'Turpial', N'tirador', 1, '2022-05-10', 450),
    (6, N'Cunaguaro', N'asesino', 3, '2023-02-14', 1200),
    (7, N'Guácharo', N'asesino', 2, '2022-09-20', 900),
    (8, N'Catatumbo', N'mago', 3, '2023-06-01', 1200),
    (9, N'Chubasco', N'mago', 1, '2022-05-10', 450),
    (10, N'Sabanero', N'luchador', 2, '2023-02-14', 900),
    (11, N'Arrendajo', N'tirador', 2, '2024-03-05', 1200),
    (12, N'Báquiro', N'luchador', 1, '2023-06-01', 900),
    (13, N'Moriche', N'soporte', 3, '2024-09-18', 1500),
    (14, N'Caribe', N'asesino', 2, '2024-03-05', 1200),
    (15, N'Samán', N'tanque', 3, '2025-02-10', 1500),
    (16, N'Neblina', N'mago', 2, '2025-09-01', 1500);
GO

-- ============================================================
-- habilidad (48 filas)
-- ============================================================

INSERT INTO juego.habilidad (id_habilidad, id_personaje, nombre_habilidad, tipo, enfriamiento, descripcion)
VALUES
    (1, 1, N'Roca milenaria', N'pasiva', 0.0, N'Reduce el daño recibido mientras permanece quieto.'),
    (2, 1, N'Derrumbe', N'basica', 6.5, N'Golpea el suelo y aturde a los enemigos cercanos.'),
    (3, 1, N'Meseta inquebrantable', N'definitiva', 86.5, N'Se vuelve inmune al control durante unos segundos.'),
    (4, 2, N'Caparazón', N'pasiva', 0.0, N'Gana un escudo al recibir daño de varios enemigos.'),
    (5, 2, N'Embestida lenta', N'basica', 6.5, N'Avanza y empuja a los enemigos en línea recta.'),
    (6, 2, N'Refugio', N'definitiva', 119.5, N'Protege a los aliados cercanos con su caparazón.'),
    (7, 3, N'Florecer', N'pasiva', 0.0, N'Cura levemente a los aliados que tiene cerca.'),
    (8, 3, N'Lluvia de pétalos', N'basica', 14.0, N'Ralentiza a los enemigos dentro de un área.'),
    (9, 3, N'Primavera dorada', N'definitiva', 103.0, N'Cura a todo el equipo y le da velocidad.'),
    (10, 4, N'Luz nocturna', N'pasiva', 0.0, N'Revela a los enemigos invisibles cercanos.'),
    (11, 4, N'Destello', N'basica', 11.5, N'Ciega a un enemigo durante un instante.'),
    (12, 4, N'Enjambre de luz', N'definitiva', 110.0, N'Crea una zona que protege a los aliados.'),
    (13, 5, N'Canto agudo', N'pasiva', 0.0, N'Sus ataques básicos ganan alcance.'),
    (14, 5, N'Vuelo rasante', N'basica', 13.0, N'Se desplaza una distancia corta.'),
    (15, 5, N'Ráfaga tricolor', N'definitiva', 94.5, N'Lanza una ráfaga de proyectiles en abanico.'),
    (16, 6, N'Acecho', N'pasiva', 0.0, N'Se vuelve invisible al entrar en la maleza.'),
    (17, 6, N'Zarpazo', N'basica', 13.0, N'Salta sobre un enemigo y le causa daño.'),
    (18, 6, N'Cacería nocturna', N'definitiva', 89.0, N'Marca a un enemigo y gana velocidad hacia él.'),
    (19, 7, N'Eco de la cueva', N'pasiva', 0.0, N'Detecta a los enemigos cercanos por el sonido.'),
    (20, 7, N'Picada', N'basica', 8.5, N'Se lanza en picada sobre un objetivo.'),
    (21, 7, N'Oscuridad total', N'definitiva', 116.5, N'Oscurece la visión de todo el equipo enemigo.'),
    (22, 8, N'Carga eléctrica', N'pasiva', 0.0, N'Cada tercer hechizo causa daño adicional.'),
    (23, 8, N'Relámpago', N'basica', 8.5, N'Lanza un rayo que rebota entre enemigos.'),
    (24, 8, N'Tormenta perpetua', N'definitiva', 79.0, N'Invoca una tormenta que golpea durante varios segundos.'),
    (25, 9, N'Llovizna', N'pasiva', 0.0, N'Ralentiza levemente a los enemigos que golpea.'),
    (26, 9, N'Aguacero', N'basica', 11.0, N'Causa daño en un área circular.'),
    (27, 9, N'Vaguada', N'definitiva', 117.0, N'Arrastra a los enemigos hacia el centro de la zona.'),
    (28, 10, N'Jinete', N'pasiva', 0.0, N'Gana velocidad de movimiento fuera de combate.'),
    (29, 10, N'Coleo', N'basica', 6.5, N'Derriba al enemigo que tiene enfrente.'),
    (30, 10, N'Estampida', N'definitiva', 106.0, N'Carga junto a una manada y arrolla a los enemigos.'),
    (31, 11, N'Imitación', N'pasiva', 0.0, N'Copia la última habilidad básica que recibió.'),
    (32, 11, N'Graznido', N'basica', 12.0, N'Asusta a los enemigos y los hace retroceder.'),
    (33, 11, N'Lluvia de plumas', N'definitiva', 76.0, N'Dispara a todos los enemigos visibles.'),
    (34, 12, N'Piel gruesa', N'pasiva', 0.0, N'Recupera vida tras cada eliminación.'),
    (35, 12, N'Colmillazo', N'basica', 11.0, N'Muerde a un enemigo y reduce su armadura.'),
    (36, 12, N'Manada', N'definitiva', 77.5, N'Llama a su manada para atacar a un objetivo.'),
    (37, 13, N'Raíces profundas', N'pasiva', 0.0, N'Gana resistencia mientras cura a un aliado.'),
    (38, 13, N'Fruto de vida', N'basica', 13.5, N'Lanza un fruto que cura al aliado que lo toma.'),
    (39, 13, N'Palmar', N'definitiva', 84.5, N'Crea un bosque que oculta a los aliados.'),
    (40, 14, N'Frenesí', N'pasiva', 0.0, N'Ataca más rápido a los enemigos con poca vida.'),
    (41, 14, N'Mordisco', N'basica', 13.5, N'Causa daño y hace sangrar al objetivo.'),
    (42, 14, N'Cardumen', N'definitiva', 81.5, N'Ataca junto a su cardumen a todos los enemigos cercanos.'),
    (43, 15, N'Copa frondosa', N'pasiva', 0.0, N'Da sombra que reduce el daño a los aliados.'),
    (44, 15, N'Raíz atrapante', N'basica', 13.0, N'Inmoviliza a un enemigo con sus raíces.'),
    (45, 15, N'Árbol centenario', N'definitiva', 90.5, N'Se arraiga y provoca a todos los enemigos cercanos.'),
    (46, 16, N'Bruma', N'pasiva', 0.0, N'Sus hechizos reducen la visión del enemigo.'),
    (47, 16, N'Niebla espesa', N'basica', 12.0, N'Crea una nube que oculta a los aliados.'),
    (48, 16, N'Cumbre helada', N'definitiva', 85.5, N'Congela a los enemigos dentro de un área.');
GO

-- ============================================================
-- item (32 filas)
-- ============================================================

INSERT INTO juego.item (id_item, nombre_item, tipo, rareza, precio_gemas, id_personaje)
VALUES
    (1, N'Tepuy de Obsidiana', N'aspecto', N'epica', 975, 1),
    (2, N'Tepuy Ancestral', N'aspecto', N'legendaria', 1820, 1),
    (3, N'Morrocoy Pirata', N'aspecto', N'rara', 520, 2),
    (4, N'Araguaney Otoñal', N'aspecto', N'rara', 520, 3),
    (5, N'Cocuyo Neón', N'aspecto', N'epica', 975, 4),
    (6, N'Turpial Tricolor', N'aspecto', N'rara', 520, 5),
    (7, N'Turpial de Oro', N'aspecto', N'legendaria', 1820, 5),
    (8, N'Cunaguaro Sombrío', N'aspecto', N'epica', 975, 6),
    (9, N'Guácharo Espectral', N'aspecto', N'epica', 975, 7),
    (10, N'Catatumbo Eterno', N'aspecto', N'legendaria', 1820, 8),
    (11, N'Chubasco de Verano', N'aspecto', N'comun', 290, 9),
    (12, N'Sabanero Rodeo', N'aspecto', N'rara', 520, 10),
    (13, N'Arrendajo Real', N'aspecto', N'epica', 975, 11),
    (14, N'Caribe Abisal', N'aspecto', N'epica', 975, 14),
    (15, N'Samán Milenario', N'aspecto', N'legendaria', 1820, 15),
    (16, N'Neblina de Cristal', N'aspecto', N'epica', 975, 16),
    (17, N'Joropo victorioso', N'gesto', N'rara', 520, NULL),
    (18, N'Saludo llanero', N'gesto', N'comun', 290, NULL),
    (19, N'Buen juego', N'gesto', N'comun', 290, NULL),
    (20, N'Baile del tambor', N'gesto', N'rara', 520, NULL),
    (21, N'Chocar los cinco', N'gesto', N'comun', 290, NULL),
    (22, N'Reverencia', N'gesto', N'comun', 290, NULL),
    (23, N'Ícono Ávila al amanecer', N'icono', N'comun', 290, NULL),
    (24, N'Ícono Salto Ángel', N'icono', N'rara', 520, NULL),
    (25, N'Ícono Médanos de Coro', N'icono', N'comun', 290, NULL),
    (26, N'Ícono Roraima', N'icono', N'rara', 520, NULL),
    (27, N'Ícono Los Roques', N'icono', N'comun', 290, NULL),
    (28, N'Ícono Pico Bolívar', N'icono', N'rara', 520, NULL),
    (29, N'Pase 2025 - Temporada I', N'pase', N'epica', 950, NULL),
    (30, N'Pase 2025 - Temporada II', N'pase', N'epica', 950, NULL),
    (31, N'Pase 2026 - Temporada I', N'pase', N'epica', 950, NULL),
    (32, N'Pase 2026 - Temporada II', N'pase', N'epica', 950, NULL);
GO

-- ============================================================
-- partida (24 filas)
-- ============================================================

INSERT INTO juego.partida (id_partida, id_temporada, cod_region, modo, fecha_inicio, duracion_seg, equipo_ganador)
VALUES
    (1001, 3, N'CAR', N'clasificatoria', '2026-01-30 14:30:00', 1631, N'rojo'),
    (1002, 3, N'CAR', N'clasificatoria', '2026-02-23 21:05:00', 2022, N'azul'),
    (1003, 3, N'CAR', N'normal', '2026-05-20 18:50:00', 2325, N'rojo'),
    (1004, 3, N'CAR', N'clasificatoria', '2026-05-26 22:40:00', 1370, N'azul'),
    (1005, 3, N'CAR', N'clasificatoria', '2026-06-13 16:00:00', 1992, N'azul'),
    (1006, 3, N'AND', N'normal', '2026-03-14 19:15:00', 1685, N'rojo'),
    (1007, 3, N'AND', N'clasificatoria', '2026-04-04 14:00:00', 2342, N'azul'),
    (1008, 3, N'AND', N'clasificatoria', '2026-05-05 20:50:00', 1510, N'azul'),
    (1009, 3, N'SUR', N'clasificatoria', '2026-02-28 14:05:00', 2270, N'rojo'),
    (1010, 3, N'SUR', N'clasificatoria', '2026-04-09 20:05:00', 2361, N'rojo'),
    (1011, 3, N'SUR', N'normal', '2026-04-29 22:30:00', 1368, N'rojo'),
    (1012, 4, N'CAR', N'clasificatoria', '2026-07-31 21:15:00', 1741, N'rojo'),
    (1013, 4, N'CAR', N'clasificatoria', '2026-08-02 21:00:00', 1936, N'rojo'),
    (1014, 4, N'CAR', N'clasificatoria', '2026-08-07 21:50:00', 1858, N'azul'),
    (1015, 4, N'CAR', N'normal', '2026-08-21 16:40:00', 2016, N'azul'),
    (1016, 4, N'CAR', N'torneo', '2026-10-03 19:05:00', 1677, N'azul'),
    (1017, 4, N'AND', N'clasificatoria', '2026-07-25 18:05:00', 1706, N'rojo'),
    (1018, 4, N'AND', N'clasificatoria', '2026-08-19 21:05:00', 1438, N'azul'),
    (1019, 4, N'AND', N'clasificatoria', '2026-11-04 21:00:00', 1811, N'azul'),
    (1020, 4, N'AND', N'normal', '2026-11-04 21:50:00', 2193, N'rojo'),
    (1021, 4, N'SUR', N'clasificatoria', '2026-07-28 20:50:00', 1301, N'rojo'),
    (1022, 4, N'SUR', N'normal', '2026-08-22 19:05:00', 1294, N'azul'),
    (1023, 4, N'SUR', N'clasificatoria', '2026-08-31 18:40:00', 2217, N'azul'),
    (1024, 4, N'SUR', N'clasificatoria', '2026-10-16 22:30:00', 2356, N'rojo');
GO

-- ============================================================
-- participacion (240 filas)
-- ============================================================

INSERT INTO juego.participacion (id_partida, id_jugador, id_personaje, equipo, eliminaciones, muertes, asistencias, oro_obtenido, puntos_rango, es_mvp)
VALUES
    (1001, 9, 1, N'azul', 1, 4, 14, 11435, -19, 0),
    (1001, 14, 7, N'azul', 7, 4, 7, 11784, -19, 0),
    (1001, 3, 15, N'azul', 2, 7, 16, 11230, -17, 0),
    (1001, 5, 11, N'azul', 12, 8, 5, 13310, -20, 0),
    (1001, 12, 5, N'azul', 7, 5, 6, 12017, -18, 0),
    (1001, 11, 9, N'rojo', 11, 3, 5, 13284, 19, 1),
    (1001, 15, 13, N'rojo', 3, 6, 16, 9794, 22, 0),
    (1001, 6, 8, N'rojo', 6, 4, 9, 12404, 21, 0),
    (1001, 13, 16, N'rojo', 6, 10, 7, 12106, 21, 0),
    (1001, 1, 2, N'rojo', 2, 6, 12, 11167, 17, 0),
    (1002, 6, 8, N'azul', 6, 9, 9, 14561, 20, 0),
    (1002, 16, 1, N'azul', 3, 4, 16, 14309, 25, 1),
    (1002, 2, 9, N'azul', 11, 7, 8, 15298, 17, 0),
    (1002, 13, 16, N'azul', 7, 8, 9, 14694, 20, 0),
    (1002, 8, 11, N'azul', 7, 5, 9, 14413, 23, 0),
    (1002, 10, 7, N'rojo', 8, 7, 10, 14942, -20, 0),
    (1002, 4, 14, N'rojo', 11, 4, 6, 15221, -12, 0),
    (1002, 11, 2, N'rojo', 3, 8, 16, 14455, -12, 0),
    (1002, 7, 6, N'rojo', 9, 8, 9, 14771, -15, 0),
    (1002, 9, 4, N'rojo', 2, 7, 17, 11248, -20, 0),
    (1003, 10, 9, N'azul', 5, 9, 11, 16205, 0, 0),
    (1003, 15, 13, N'azul', 2, 8, 13, 11950, 0, 0),
    (1003, 6, 5, N'azul', 10, 9, 6, 16929, 0, 0),
    (1003, 4, 14, N'azul', 7, 9, 10, 16696, 0, 0),
    (1003, 7, 7, N'azul', 7, 7, 10, 16097, 0, 0),
    (1003, 9, 2, N'rojo', 2, 6, 18, 16117, 0, 0),
    (1003, 11, 12, N'rojo', 10, 8, 12, 17313, 0, 0),
    (1003, 12, 16, N'rojo', 14, 7, 10, 18284, 0, 0),
    (1003, 13, 10, N'rojo', 10, 5, 10, 16913, 0, 0),
    (1003, 5, 3, N'rojo', 6, 5, 19, 13679, 0, 1),
    (1004, 1, 3, N'azul', 1, 1, 17, 8187, 24, 1),
    (1004, 10, 16, N'azul', 6, 3, 10, 10893, 15, 0),
    (1004, 14, 7, N'azul', 10, 4, 7, 11745, 19, 0),
    (1004, 12, 5, N'azul', 7, 5, 7, 10933, 16, 0),
    (1004, 7, 6, N'azul', 6, 4, 10, 10584, 18, 0),
    (1004, 2, 11, N'rojo', 8, 4, 2, 10375, -13, 0),
    (1004, 4, 14, N'rojo', 4, 11, 5, 9422, -17, 0),
    (1004, 5, 15, N'rojo', 1, 3, 11, 9026, -20, 0),
    (1004, 13, 10, N'rojo', 3, 6, 6, 8983, -12, 0),
    (1004, 16, 1, N'rojo', 1, 6, 7, 8827, -18, 0),
    (1005, 6, 8, N'azul', 12, 7, 13, 16538, 17, 0),
    (1005, 15, 13, N'azul', 6, 4, 20, 12632, 23, 0),
    (1005, 7, 7, N'azul', 16, 1, 7, 16942, 19, 1),
    (1005, 14, 4, N'azul', 3, 4, 22, 11731, 20, 0),
    (1005, 9, 1, N'azul', 5, 10, 18, 14740, 24, 0),
    (1005, 1, 9, N'rojo', 5, 7, 8, 13537, -14, 0),
    (1005, 11, 11, N'rojo', 6, 6, 7, 13941, -18, 0),
    (1005, 3, 15, N'rojo', 1, 11, 13, 13350, -14, 0),
    (1005, 8, 10, N'rojo', 5, 14, 7, 13794, -20, 0),
    (1005, 10, 16, N'rojo', 9, 4, 5, 14703, -17, 0),
    (1006, 17, 13, N'azul', 1, 4, 15, 9195, 0, 0),
    (1006, 25, 7, N'azul', 8, 6, 7, 12816, 0, 0),
    (1006, 23, 5, N'azul', 12, 5, 6, 13680, 0, 0),
    (1006, 21, 9, N'azul', 6, 8, 8, 12145, 0, 0),
    (1006, 26, 15, N'azul', 1, 6, 19, 12021, 0, 0),
    (1006, 20, 10, N'rojo', 6, 6, 7, 11788, 0, 0),
    (1006, 28, 4, N'rojo', 1, 6, 16, 9496, 0, 0),
    (1006, 27, 8, N'rojo', 12, 5, 5, 13650, 0, 0),
    (1006, 22, 1, N'rojo', 2, 5, 18, 12438, 0, 1),
    (1006, 24, 14, N'rojo', 8, 6, 6, 12397, 0, 0),
    (1007, 21, 9, N'azul', 7, 3, 15, 17064, 28, 1),
    (1007, 25, 13, N'azul', 2, 4, 19, 12459, 15, 0),
    (1007, 22, 14, N'azul', 10, 8, 13, 17619, 16, 0),
    (1007, 19, 7, N'azul', 13, 5, 10, 18397, 17, 0),
    (1007, 24, 5, N'azul', 10, 7, 13, 17505, 16, 0),
    (1007, 23, 2, N'rojo', 2, 7, 11, 15049, -15, 0),
    (1007, 18, 3, N'rojo', 4, 10, 12, 12723, -16, 0),
    (1007, 20, 10, N'rojo', 6, 9, 6, 16086, -16, 0),
    (1007, 26, 4, N'rojo', 5, 6, 11, 12708, -14, 0),
    (1007, 17, 8, N'rojo', 10, 10, 6, 16681, -17, 0),
    (1008, 21, 9, N'azul', 4, 8, 5, 10658, 19, 0),
    (1008, 22, 15, N'azul', 2, 5, 11, 10714, 25, 0),
    (1008, 17, 13, N'azul', 2, 1, 10, 8137, 20, 1),
    (1008, 23, 5, N'azul', 10, 2, 5, 12175, 17, 0),
    (1008, 18, 11, N'azul', 5, 8, 7, 10445, 24, 0),
    (1008, 24, 12, N'rojo', 3, 7, 8, 10124, -16, 0),
    (1008, 19, 7, N'rojo', 9, 6, 5, 11694, -12, 0),
    (1008, 28, 10, N'rojo', 5, 3, 6, 11019, -18, 0),
    (1008, 25, 3, N'rojo', 1, 5, 10, 7689, -20, 0),
    (1008, 27, 8, N'rojo', 6, 2, 7, 10810, -20, 0),
    (1009, 32, 2, N'azul', 4, 8, 23, 16519, -13, 0),
    (1009, 38, 11, N'azul', 14, 6, 9, 17790, -12, 0),
    (1009, 29, 15, N'azul', 5, 10, 25, 16756, -20, 0),
    (1009, 33, 12, N'azul', 8, 9, 13, 16478, -19, 0),
    (1009, 30, 9, N'azul', 9, 9, 11, 16916, -13, 0),
    (1009, 35, 10, N'rojo', 6, 10, 11, 16255, 23, 0),
    (1009, 34, 13, N'rojo', 5, 12, 26, 14070, 25, 0),
    (1009, 40, 7, N'rojo', 12, 8, 11, 17829, 18, 0),
    (1009, 36, 3, N'rojo', 3, 4, 19, 13002, 28, 1),
    (1009, 31, 6, N'rojo', 16, 6, 7, 18130, 22, 0),
    (1010, 36, 13, N'azul', 3, 11, 14, 12396, -19, 0),
    (1010, 38, 11, N'azul', 15, 12, 7, 18903, -18, 0),
    (1010, 30, 15, N'azul', 5, 6, 20, 16984, -20, 0),
    (1010, 40, 2, N'azul', 2, 6, 23, 16379, -16, 0),
    (1010, 32, 9, N'azul', 10, 8, 8, 17378, -15, 0),
    (1010, 34, 16, N'rojo', 10, 3, 10, 17482, 27, 1),
    (1010, 31, 6, N'rojo', 16, 9, 11, 19082, 24, 0),
    (1010, 39, 12, N'rojo', 8, 8, 10, 17132, 21, 0),
    (1010, 29, 4, N'rojo', 5, 7, 25, 14518, 24, 0),
    (1010, 33, 3, N'rojo', 4, 8, 21, 13371, 15, 0),
    (1011, 40, 2, N'azul', 3, 2, 9, 9622, 0, 0),
    (1011, 34, 13, N'azul', 2, 4, 7, 7382, 0, 0),
    (1011, 30, 1, N'azul', 2, 3, 8, 9618, 0, 0),
    (1011, 37, 8, N'azul', 7, 6, 2, 10018, 0, 0),
    (1011, 36, 3, N'azul', 2, 6, 9, 7421, 0, 0),
    (1011, 33, 12, N'rojo', 3, 4, 6, 9319, 0, 0),
    (1011, 31, 15, N'rojo', 2, 3, 13, 9868, 0, 0),
    (1011, 32, 9, N'rojo', 4, 1, 6, 9299, 0, 1),
    (1011, 39, 16, N'rojo', 4, 5, 7, 9433, 0, 0),
    (1011, 38, 14, N'rojo', 8, 3, 4, 10893, 0, 0),
    (1012, 13, 16, N'azul', 4, 5, 4, 11113, -14, 0),
    (1012, 4, 14, N'azul', 8, 5, 5, 12796, -16, 0),
    (1012, 11, 2, N'azul', 2, 7, 9, 11219, -20, 0),
    (1012, 10, 7, N'azul', 5, 7, 6, 11779, -19, 0),
    (1012, 9, 15, N'azul', 2, 9, 9, 11062, -15, 0),
    (1012, 16, 1, N'rojo', 4, 2, 16, 12589, 22, 1),
    (1012, 8, 12, N'rojo', 9, 5, 9, 13286, 16, 0),
    (1012, 1, 4, N'rojo', 3, 4, 15, 10182, 20, 0),
    (1012, 15, 13, N'rojo', 3, 4, 19, 10803, 18, 0),
    (1012, 7, 6, N'rojo', 14, 6, 5, 14894, 18, 0),
    (1013, 13, 8, N'azul', 7, 4, 8, 13608, -17, 0),
    (1013, 14, 16, N'azul', 11, 9, 6, 14899, -18, 0),
    (1013, 3, 15, N'azul', 2, 10, 16, 13087, -13, 0),
    (1013, 11, 2, N'azul', 4, 5, 15, 14007, -13, 0),
    (1013, 16, 1, N'azul', 2, 3, 11, 12826, -13, 0),
    (1013, 7, 7, N'rojo', 8, 7, 8, 14362, 17, 0),
    (1013, 9, 11, N'rojo', 6, 4, 9, 13774, 17, 0),
    (1013, 12, 5, N'rojo', 6, 2, 9, 14052, 18, 1),
    (1013, 4, 14, N'rojo', 5, 5, 9, 13508, 20, 0),
    (1013, 5, 6, N'rojo', 6, 8, 8, 13552, 22, 0),
    (1014, 14, 12, N'azul', 6, 2, 9, 13204, 20, 1),
    (1014, 15, 8, N'azul', 6, 4, 9, 13449, 23, 0),
    (1014, 8, 11, N'azul', 7, 4, 6, 13179, 24, 0),
    (1014, 16, 1, N'azul', 3, 7, 19, 13416, 23, 0),
    (1014, 10, 16, N'azul', 9, 4, 6, 13938, 25, 0),
    (1014, 9, 6, N'rojo', 5, 7, 4, 12570, -15, 0),
    (1014, 3, 15, N'rojo', 2, 9, 8, 11817, -15, 0),
    (1014, 4, 14, N'rojo', 8, 3, 5, 13723, -19, 0),
    (1014, 13, 10, N'rojo', 4, 6, 5, 12118, -20, 0),
    (1014, 6, 4, N'rojo', 2, 6, 13, 10437, -14, 0),
    (1015, 15, 13, N'azul', 3, 10, 19, 11636, 0, 0),
    (1015, 3, 4, N'azul', 3, 4, 13, 10886, 0, 1),
    (1015, 4, 14, N'azul', 13, 7, 7, 16432, 0, 0),
    (1015, 9, 1, N'azul', 3, 8, 15, 13627, 0, 0),
    (1015, 1, 9, N'azul', 10, 7, 7, 15558, 0, 0),
    (1015, 6, 8, N'rojo', 5, 5, 9, 13527, 0, 0),
    (1015, 13, 11, N'rojo', 7, 9, 11, 14514, 0, 0),
    (1015, 12, 7, N'rojo', 7, 7, 10, 14352, 0, 0),
    (1015, 5, 6, N'rojo', 11, 6, 8, 15666, 0, 0),
    (1015, 10, 16, N'rojo', 6, 5, 11, 14145, 0, 0),
    (1016, 14, 4, N'azul', 2, 1, 13, 9335, 0, 1),
    (1016, 12, 5, N'azul', 12, 3, 6, 13438, 0, 0),
    (1016, 2, 1, N'azul', 3, 5, 16, 12130, 0, 0),
    (1016, 3, 15, N'azul', 2, 6, 17, 11929, 0, 0),
    (1016, 10, 16, N'azul', 9, 7, 8, 13369, 0, 0),
    (1016, 6, 8, N'rojo', 5, 4, 7, 11770, 0, 0),
    (1016, 15, 13, N'rojo', 1, 7, 13, 9026, 0, 0),
    (1016, 4, 14, N'rojo', 5, 5, 7, 12171, 0, 0),
    (1016, 8, 11, N'rojo', 6, 5, 5, 11724, 0, 0),
    (1016, 1, 9, N'rojo', 5, 7, 5, 11711, 0, 0),
    (1017, 17, 13, N'azul', 3, 5, 16, 9809, -14, 0),
    (1017, 27, 10, N'azul', 5, 9, 7, 11902, -13, 0),
    (1017, 28, 9, N'azul', 10, 5, 6, 13221, -13, 0),
    (1017, 25, 7, N'azul', 7, 5, 9, 12788, -15, 0),
    (1017, 24, 5, N'azul', 6, 10, 8, 12310, -14, 0),
    (1017, 22, 15, N'rojo', 4, 0, 16, 12484, 28, 1),
    (1017, 18, 11, N'rojo', 14, 11, 7, 14655, 16, 0),
    (1017, 21, 14, N'rojo', 10, 4, 7, 13297, 24, 0),
    (1017, 26, 4, N'rojo', 3, 3, 15, 9848, 20, 0),
    (1017, 19, 1, N'rojo', 3, 13, 16, 12617, 23, 0),
    (1018, 20, 2, N'azul', 1, 3, 21, 10615, 18, 0),
    (1018, 18, 13, N'azul', 4, 5, 16, 8997, 16, 0),
    (1018, 28, 10, N'azul', 6, 4, 8, 11121, 22, 0),
    (1018, 25, 7, N'azul', 9, 3, 7, 11805, 15, 0),
    (1018, 22, 16, N'azul', 11, 1, 6, 12226, 23, 1),
    (1018, 24, 5, N'rojo', 4, 2, 3, 9860, -13, 0),
    (1018, 23, 15, N'rojo', 1, 11, 7, 9535, -14, 0),
    (1018, 27, 8, N'rojo', 6, 7, 3, 10523, -19, 0),
    (1018, 21, 11, N'rojo', 4, 5, 3, 9674, -20, 0),
    (1018, 19, 1, N'rojo', 1, 6, 10, 9259, -13, 0),
    (1019, 26, 15, N'azul', 3, 3, 18, 13358, 27, 1),
    (1019, 18, 13, N'azul', 3, 5, 17, 10942, 19, 0),
    (1019, 24, 5, N'azul', 13, 6, 6, 15161, 24, 0),
    (1019, 28, 10, N'azul', 8, 5, 8, 13473, 19, 0),
    (1019, 20, 6, N'azul', 9, 6, 11, 14067, 16, 0),
    (1019, 19, 7, N'rojo', 10, 14, 4, 13423, -15, 0),
    (1019, 17, 8, N'rojo', 6, 7, 7, 12539, -15, 0),
    (1019, 23, 2, N'rojo', 2, 3, 16, 12583, -12, 0),
    (1019, 27, 12, N'rojo', 5, 2, 5, 12542, -19, 0),
    (1019, 21, 3, N'rojo', 2, 10, 15, 9998, -14, 0),
    (1020, 23, 5, N'azul', 6, 6, 5, 14806, 0, 0),
    (1020, 18, 13, N'azul', 2, 7, 14, 11857, 0, 0),
    (1020, 19, 7, N'azul', 8, 5, 6, 15104, 0, 0),
    (1020, 27, 10, N'azul', 4, 8, 6, 14490, 0, 0),
    (1020, 26, 8, N'azul', 5, 8, 8, 14699, 0, 0),
    (1020, 22, 15, N'rojo', 2, 5, 15, 14886, 0, 0),
    (1020, 17, 11, N'rojo', 15, 4, 5, 17449, 0, 0),
    (1020, 28, 4, N'rojo', 4, 3, 15, 12625, 0, 1),
    (1020, 25, 3, N'rojo', 5, 10, 19, 12797, 0, 0),
    (1020, 24, 12, N'rojo', 8, 3, 10, 15926, 0, 0),
    (1021, 30, 15, N'azul', 1, 9, 11, 8552, -18, 0),
    (1021, 40, 2, N'azul', 1, 6, 9, 8470, -13, 0),
    (1021, 36, 13, N'azul', 2, 3, 9, 7137, -18, 0),
    (1021, 35, 10, N'azul', 4, 6, 5, 9140, -19, 0),
    (1021, 38, 11, N'azul', 9, 2, 2, 10302, -17, 0),
    (1021, 33, 12, N'rojo', 3, 6, 7, 9001, 24, 0),
    (1021, 31, 6, N'rojo', 8, 4, 7, 10816, 21, 0),
    (1021, 32, 9, N'rojo', 6, 1, 6, 10016, 21, 1),
    (1021, 37, 8, N'rojo', 4, 2, 7, 9575, 23, 0),
    (1021, 29, 7, N'rojo', 5, 4, 6, 9266, 24, 0),
    (1022, 33, 11, N'azul', 10, 5, 7, 11488, 0, 0),
    (1022, 38, 12, N'azul', 6, 6, 9, 10114, 0, 0),
    (1022, 35, 8, N'azul', 7, 1, 8, 10467, 0, 0),
    (1022, 32, 2, N'azul', 3, 0, 14, 9748, 0, 1),
    (1022, 29, 15, N'azul', 3, 11, 17, 9779, 0, 0),
    (1022, 31, 7, N'rojo', 6, 8, 6, 9421, 0, 0),
    (1022, 40, 1, N'rojo', 1, 7, 14, 8775, 0, 0),
    (1022, 37, 5, N'rojo', 10, 6, 4, 10594, 0, 0),
    (1022, 39, 3, N'rojo', 3, 2, 13, 8090, 0, 0),
    (1022, 36, 13, N'rojo', 3, 6, 13, 7586, 0, 0),
    (1023, 34, 13, N'azul', 2, 9, 17, 12242, 16, 0),
    (1023, 36, 3, N'azul', 4, 5, 18, 12438, 15, 0),
    (1023, 33, 7, N'azul', 12, 4, 6, 17148, 24, 1),
    (1023, 37, 5, N'azul', 10, 6, 7, 16037, 18, 0),
    (1023, 40, 2, N'azul', 4, 9, 14, 15580, 17, 0),
    (1023, 38, 11, N'rojo', 11, 5, 8, 17009, -19, 0),
    (1023, 31, 15, N'rojo', 2, 9, 15, 14594, -20, 0),
    (1023, 35, 10, N'rojo', 5, 7, 9, 14656, -19, 0),
    (1023, 32, 9, N'rojo', 8, 6, 9, 15634, -13, 0),
    (1023, 29, 8, N'rojo', 7, 5, 8, 15272, -14, 0),
    (1024, 31, 15, N'azul', 2, 6, 20, 16325, -19, 0),
    (1024, 37, 8, N'azul', 8, 8, 8, 16335, -13, 0),
    (1024, 29, 7, N'azul', 15, 8, 5, 18058, -15, 0),
    (1024, 36, 13, N'azul', 4, 8, 20, 13943, -18, 0),
    (1024, 34, 1, N'azul', 3, 11, 14, 15808, -17, 0),
    (1024, 40, 2, N'rojo', 3, 6, 24, 17026, 19, 0),
    (1024, 32, 9, N'rojo', 14, 9, 10, 18813, 25, 0),
    (1024, 38, 11, N'rojo', 12, 5, 10, 17803, 24, 0),
    (1024, 30, 10, N'rojo', 8, 9, 14, 17288, 18, 0),
    (1024, 39, 3, N'rojo', 4, 3, 24, 13861, 19, 1);
GO

-- ============================================================
-- compra (60 filas)
-- ============================================================

INSERT INTO juego.compra (id_compra, id_jugador, id_item, fecha_compra, precio_pagado)
VALUES
    (1, 33, 7, '2025-01-27 17:18:57', 1820),
    (2, 24, 29, '2025-01-30 20:15:44', 950),
    (3, 23, 1, '2025-02-14 21:53:15', 975),
    (4, 12, 29, '2025-03-07 23:13:14', 950),
    (5, 14, 19, '2025-03-28 23:21:27', 290),
    (6, 13, 7, '2025-04-09 23:10:27', 1820),
    (7, 14, 10, '2025-04-11 23:58:04', 1820),
    (8, 32, 1, '2025-05-12 13:02:36', 975),
    (9, 19, 9, '2025-05-24 16:14:12', 975),
    (10, 1, 5, '2025-05-27 15:41:05', 975),
    (11, 34, 14, '2025-06-06 12:55:26', 975),
    (12, 25, 1, '2025-07-02 08:13:29', 780),
    (13, 30, 7, '2025-07-21 18:56:40', 1455),
    (14, 5, 12, '2025-08-25 13:45:57', 520),
    (15, 8, 2, '2025-08-28 15:00:25', 1820),
    (16, 28, 8, '2025-08-30 15:04:28', 975),
    (17, 25, 30, '2025-09-17 12:22:56', 950),
    (18, 4, 20, '2025-09-29 08:28:00', 520),
    (19, 12, 5, '2025-10-01 10:04:32', 975),
    (20, 40, 14, '2025-10-05 18:30:36', 975),
    (21, 13, 8, '2025-10-30 11:03:43', 975),
    (22, 35, 5, '2025-10-30 18:26:37', 975),
    (23, 31, 22, '2025-11-16 12:32:09', 290),
    (24, 27, 30, '2025-11-18 08:30:37', 950),
    (25, 10, 26, '2025-11-21 23:00:47', 520),
    (26, 13, 30, '2025-12-09 08:34:34', 950),
    (27, 21, 23, '2026-01-08 22:56:11', 290),
    (28, 23, 12, '2026-01-13 23:32:06', 520),
    (29, 37, 18, '2026-01-28 08:41:39', 290),
    (30, 23, 21, '2026-02-08 19:35:12', 290),
    (31, 21, 31, '2026-03-04 17:00:42', 950),
    (32, 30, 22, '2026-03-07 18:18:51', 290),
    (33, 34, 4, '2026-03-07 22:51:46', 520),
    (34, 19, 27, '2026-03-15 20:44:21', 290),
    (35, 19, 8, '2026-03-19 15:45:08', 975),
    (36, 26, 3, '2026-04-02 12:08:35', 520),
    (37, 7, 12, '2026-04-16 12:53:32', 520),
    (38, 35, 6, '2026-04-18 12:06:42', 520),
    (39, 15, 31, '2026-04-19 22:51:10', 950),
    (40, 39, 6, '2026-04-25 16:58:45', 520),
    (41, 24, 31, '2026-05-13 08:07:51', 950),
    (42, 17, 11, '2026-05-16 13:42:30', 290),
    (43, 35, 14, '2026-05-22 18:04:18', 975),
    (44, 34, 3, '2026-06-09 14:55:51', 520),
    (45, 7, 26, '2026-06-20 13:37:10', 520),
    (46, 18, 28, '2026-07-04 23:42:58', 520),
    (47, 37, 17, '2026-07-05 08:45:25', 520),
    (48, 3, 12, '2026-07-06 23:04:47', 415),
    (49, 19, 22, '2026-07-17 14:56:03', 290),
    (50, 5, 20, '2026-07-20 08:24:06', 520),
    (51, 28, 9, '2026-08-12 09:26:41', 975),
    (52, 12, 20, '2026-08-16 21:45:48', 520),
    (53, 30, 6, '2026-09-02 23:32:26', 520),
    (54, 20, 16, '2026-09-07 10:57:28', 975),
    (55, 20, 22, '2026-09-16 22:57:13', 290),
    (56, 35, 3, '2026-09-29 14:59:24', 520),
    (57, 14, 13, '2026-10-10 23:06:19', 975),
    (58, 13, 25, '2026-10-22 13:25:20', 290),
    (59, 28, 14, '2026-11-03 13:21:37', 975),
    (60, 26, 8, '2026-11-18 22:22:38', 975);
GO

-- ============================================================
-- sancion (10 filas)
-- ============================================================

INSERT INTO juego.sancion (id_sancion, id_jugador, motivo, tipo, fecha_sancion, dias)
VALUES
    (1, 31, N'lenguaje ofensivo', N'suspension', '2025-03-03', 7),
    (2, 40, N'abandono', N'suspension', '2025-05-12', 3),
    (3, 32, N'antideportivo', N'advertencia', '2025-09-18', NULL),
    (4, 4, N'abandono', N'suspension', '2025-10-08', 1),
    (5, 23, N'lenguaje ofensivo', N'advertencia', '2025-11-06', NULL),
    (6, 12, N'antideportivo', N'suspension', '2025-11-24', 14),
    (7, 1, N'lenguaje ofensivo', N'advertencia', '2025-12-16', NULL),
    (8, 33, N'trampas', N'permanente', '2026-09-21', NULL),
    (9, 7, N'abandono', N'advertencia', '2026-09-29', NULL),
    (10, 15, N'trampas', N'permanente', '2026-10-30', NULL);
GO

-- ============================================================
-- rango_temporada (78 filas)
-- ============================================================

INSERT INTO juego.rango_temporada (id_jugador, id_temporada, liga, puntos, partidas_jugadas, victorias)
VALUES
    (1, 3, N'platino', 1857, 3, 2),
    (2, 3, N'oro', 1177, 2, 1),
    (3, 3, N'oro', 1322, 2, 0),
    (4, 3, N'oro', 1432, 2, 0),
    (5, 3, N'platino', 1736, 2, 0),
    (6, 3, N'plata', 988, 3, 3),
    (7, 3, N'plata', 835, 3, 2),
    (8, 3, N'platino', 1680, 2, 1),
    (9, 3, N'platino', 1698, 3, 1),
    (10, 3, N'plata', 881, 3, 1),
    (11, 3, N'plata', 712, 3, 1),
    (12, 3, N'platino', 1684, 2, 1),
    (13, 3, N'oro', 1445, 3, 2),
    (14, 3, N'oro', 1373, 3, 2),
    (15, 3, N'plata', 1074, 2, 2),
    (16, 3, N'platino', 1504, 2, 1),
    (17, 3, N'diamante', 1986, 2, 1),
    (18, 3, N'oro', 1433, 2, 1),
    (19, 3, N'oro', 1421, 2, 1),
    (20, 3, N'plata', 914, 1, 0),
    (21, 3, N'platino', 1697, 2, 2),
    (22, 3, N'platino', 1592, 2, 2),
    (23, 3, N'platino', 1661, 2, 1),
    (24, 3, N'platino', 1686, 2, 1),
    (25, 3, N'plata', 853, 2, 1),
    (26, 3, N'plata', 907, 1, 0),
    (27, 3, N'oro', 1252, 1, 0),
    (28, 3, N'oro', 1290, 1, 0),
    (29, 3, N'platino', 1672, 2, 1),
    (30, 3, N'oro', 1473, 2, 0),
    (31, 3, N'plata', 841, 2, 2),
    (32, 3, N'plata', 1037, 2, 0),
    (33, 3, N'oro', 1331, 2, 1),
    (34, 3, N'oro', 1351, 2, 2),
    (35, 3, N'plata', 701, 1, 1),
    (36, 3, N'platino', 1713, 2, 1),
    (38, 3, N'oro', 1404, 2, 0),
    (39, 3, N'oro', 1158, 1, 1),
    (40, 3, N'plata', 941, 2, 1),
    (1, 4, N'diamante', 1970, 1, 1),
    (3, 4, N'oro', 1445, 2, 0),
    (4, 4, N'platino', 1566, 3, 1),
    (5, 4, N'diamante', 1918, 1, 1),
    (6, 4, N'plata', 1036, 1, 0),
    (7, 4, N'plata', 968, 2, 2),
    (8, 4, N'platino', 1837, 2, 2),
    (9, 4, N'platino', 1820, 3, 1),
    (10, 4, N'plata', 1029, 2, 1),
    (11, 4, N'plata', 810, 2, 0),
    (12, 4, N'platino', 1824, 1, 1),
    (13, 4, N'oro', 1485, 3, 0),
    (14, 4, N'oro', 1475, 2, 1),
    (15, 4, N'oro', 1190, 2, 2),
    (16, 4, N'platino', 1649, 3, 2),
    (17, 4, N'diamante', 2074, 2, 0),
    (18, 4, N'platino', 1596, 3, 3),
    (19, 4, N'platino', 1531, 3, 1),
    (20, 4, N'plata', 1084, 2, 2),
    (21, 4, N'platino', 1760, 3, 1),
    (22, 4, N'platino', 1722, 2, 2),
    (23, 4, N'platino', 1753, 2, 0),
    (24, 4, N'platino', 1803, 3, 1),
    (25, 4, N'plata', 978, 2, 1),
    (26, 4, N'plata', 1088, 2, 2),
    (27, 4, N'oro', 1341, 3, 0),
    (28, 4, N'oro', 1456, 3, 2),
    (29, 4, N'platino', 1783, 3, 1),
    (30, 4, N'platino', 1626, 2, 1),
    (31, 4, N'plata', 897, 3, 1),
    (32, 4, N'oro', 1218, 3, 2),
    (33, 4, N'platino', 1503, 2, 2),
    (34, 4, N'oro', 1418, 2, 1),
    (35, 4, N'plata', 760, 2, 0),
    (36, 4, N'platino', 1803, 3, 1),
    (37, 4, N'plata', 853, 3, 2),
    (38, 4, N'platino', 1542, 3, 1),
    (39, 4, N'oro', 1276, 1, 1),
    (40, 4, N'plata', 1082, 3, 2);
GO
