-- 02_datos_sqlserver.sql · Los mismos datos ficticios que en PostgreSQL (13 624 filas)
-- Solo se ejecuta sobre la base recién creada; si ya hay datos, se detiene.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
GO
USE guia_turistica;
GO
IF EXISTS (SELECT 1 FROM guia.rol)
    OR EXISTS (SELECT 1 FROM guia.idioma)
    OR EXISTS (SELECT 1 FROM guia.canton)
    OR EXISTS (SELECT 1 FROM guia.parroquia)
    OR EXISTS (SELECT 1 FROM guia.categoria)
    OR EXISTS (SELECT 1 FROM guia.tipo_establecimiento)
    OR EXISTS (SELECT 1 FROM guia.usuario)
    OR EXISTS (SELECT 1 FROM guia.atractivo_turistico)
    OR EXISTS (SELECT 1 FROM guia.horario_atractivo)
    OR EXISTS (SELECT 1 FROM guia.multimedia)
    OR EXISTS (SELECT 1 FROM guia.establecimiento)
    OR EXISTS (SELECT 1 FROM guia.ruta_turistica)
    OR EXISTS (SELECT 1 FROM guia.ruta_atractivo)
    OR EXISTS (SELECT 1 FROM guia.guia_turistico)
    OR EXISTS (SELECT 1 FROM guia.guia_idioma)
    OR EXISTS (SELECT 1 FROM guia.reserva_tour)
    OR EXISTS (SELECT 1 FROM guia.resena)
    OR EXISTS (SELECT 1 FROM guia.favorito)
    OR EXISTS (SELECT 1 FROM guia.evento)
BEGIN
    RAISERROR(N'Ya hay datos en guia_turistica: no se cambia nada.', 16, 1);
    SET NOEXEC ON;
END
GO
BEGIN TRANSACTION;

SELECT TOP (1000) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS int) AS g
INTO #n FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b;

-- ===== Catálogos =====

INSERT INTO guia.rol (nombre_rol, descripcion_rol) VALUES
  ('TURISTA', 'Consulta atractivos, reserva tours y escribe reseñas'),
  ('GUIA', 'Conduce tours asignados'),
  ('ADMINISTRADOR', 'Administra el contenido de la aplicación');

INSERT INTO guia.idioma (codigo_idioma, nombre_idioma) VALUES
  ('es', 'Español'),
  ('en', 'Inglés');

INSERT INTO guia.canton (nombre_canton, poblacion_canton, superficie_km2_canton, descripcion_canton) VALUES
  ('Babahoyo', 178509, 1076.00, 'Capital provincial. Cabecera cantonal: Babahoyo'),
  ('Quevedo', 206008, 307.00, 'Cantón más poblado de la provincia. Cabecera cantonal: Quevedo'),
  ('Buena Fe', 74410, 583.00, 'Cabecera cantonal: San Jacinto de Buena Fe'),
  ('Valencia', 51509, 983.00, 'Cabecera cantonal: Valencia'),
  ('Ventanas', 73211, 535.00, 'Cabecera cantonal: Ventanas'),
  ('Vinces', 80909, 693.00, 'Cabecera cantonal: Vinces'),
  ('Mocache', 42026, 555.00, 'Cabecera cantonal: Mocache'),
  ('Montalvo', 28354, 362.00, 'Cabecera cantonal: Montalvo'),
  ('Urdaneta', 33151, 377.00, 'Cabecera cantonal: Catarama'),
  ('Puebloviejo', 40961, 334.00, 'Cabecera cantonal: Puebloviejo'),
  ('Baba', 45296, 516.00, 'Cabecera cantonal: Baba'),
  ('Palenque', 24838, 588.00, 'Cabecera cantonal: Palenque'),
  ('Quinsaloma', 19470, 285.00, 'Cabecera cantonal: Quinsaloma');

INSERT INTO guia.parroquia (id_canton, nombre_parroquia, tipo_parroquia) VALUES
  (1, 'Pimocha', 'RURAL'),
  (1, 'La Unión', 'RURAL'),
  (1, 'Febres Cordero', 'RURAL'),
  (1, 'Caracol', 'RURAL'),
  (1, 'Babahoyo', 'URBANA'),
  (2, 'La Esperanza', 'RURAL'),
  (2, 'San Carlos', 'RURAL'),
  (2, 'Quevedo', 'URBANA'),
  (3, 'Patricia Pilar', 'RURAL'),
  (3, 'San Jacinto de Buena Fe', 'URBANA'),
  (4, 'Valencia', 'URBANA'),
  (5, 'Zapotal', 'RURAL'),
  (5, 'Los Ángeles', 'RURAL'),
  (5, 'Chacarita', 'RURAL'),
  (5, 'Ventanas', 'URBANA'),
  (6, 'Antonio Sotomayor', 'RURAL'),
  (6, 'Vinces', 'URBANA'),
  (7, 'Mocache', 'URBANA'),
  (8, 'La Esmeralda', 'RURAL'),
  (8, 'Montalvo', 'URBANA'),
  (9, 'Ricaurte', 'RURAL'),
  (9, 'Catarama', 'URBANA'),
  (10, 'San Juan', 'RURAL'),
  (10, 'Puerto Pechiche', 'RURAL'),
  (10, 'Puebloviejo', 'URBANA'),
  (11, 'Isla de Bejucal', 'RURAL'),
  (11, 'Guare', 'RURAL'),
  (11, 'Baba', 'URBANA'),
  (12, 'Palenque', 'URBANA'),
  (13, 'Quinsaloma', 'URBANA');

INSERT INTO guia.categoria (nombre_categoria, descripcion_categoria, icono_categoria) VALUES
  ('Natural', 'Ríos, cascadas, bosques y humedales', 'icons/natural.svg'),
  ('Cultural', 'Museos, iglesias y patrimonio histórico', 'icons/cultural.svg'),
  ('Gastronómico', 'Lugares conocidos por su comida típica', 'icons/gastronomico.svg'),
  ('Aventura', 'Deportes y actividades al aire libre', 'icons/aventura.svg'),
  ('Agroturismo', 'Haciendas y fincas cacaoteras o bananeras', 'icons/agro.svg'),
  ('Recreativo', 'Parques, malecones y balnearios', 'icons/recreativo.svg');

INSERT INTO guia.tipo_establecimiento (nombre_tipo_estab, descripcion_tipo_estab) VALUES
  ('Hotel', 'Alojamiento con servicios completos'),
  ('Hostal', 'Alojamiento sencillo'),
  ('Restaurante', 'Servicio de alimentos y bebidas'),
  ('Cafetería', 'Bebidas, postres y comidas ligeras'),
  ('Agencia de viajes', 'Venta de paquetes y tours'),
  ('Transporte', 'Servicio de transporte turístico');

INSERT INTO guia.ruta_turistica (nombre_ruta, descripcion_ruta, duracion_horas_ruta, distancia_km_ruta, dificultad_ruta, precio_base_ruta) VALUES
  ('Ruta del Cacao', 'Haciendas cacaoteras y degustación', 6.0, 45.00, 'BAJA', 25.00),
  ('Ruta de los Ríos', 'Paseo por malecones y balnearios', 4.5, 30.00, 'BAJA', 15.00),
  ('Ruta de los Humedales', 'Observación de aves en humedales', 5.0, 20.50, 'MEDIA', 20.00),
  ('Ruta Gastronómica', 'Platos típicos de la provincia', 3.0, 12.00, 'BAJA', 18.00),
  ('Ruta de Aventura', 'Cascadas y senderos en Quinsaloma', 8.0, 60.00, 'ALTA', 40.00),
  ('Ruta Histórica', 'Museos e iglesias de Babahoyo y Vinces', 4.0, 35.00, 'BAJA', 12.00);

INSERT INTO guia.evento (id_canton, nombre_evento, descripcion_evento, tipo_evento, fecha_inicio_evento, fecha_fin_evento, lugar_evento, costo_evento) VALUES
  (1, 'Feria Agropecuaria de Babahoyo', 'Exposición ganadera y agrícola', 'FERIA', '2026-10-10', '2026-10-13', 'Recinto ferial', 2.00),
  (2, 'Festival del Río Quevedo', 'Regatas y música en el malecón', 'CULTURAL', '2026-10-07', '2026-10-08', 'Malecón', 0.00),
  (6, 'Festival del Cacao Fino', 'Degustación y concursos de cacao', 'GASTRONOMICO', '2026-12-12', '2026-12-13', 'Parque central', 0.00),
  (5, 'Feria del Maíz', 'Platos y productos del maíz', 'GASTRONOMICO', '2026-11-20', '2026-11-22', 'Coliseo', 1.00),
  (13, 'Festival de música Quinsaloma', 'Conciertos de artistas locales', 'MUSICAL', '2027-01-17', NULL, 'Parque central', 5.00),
  (11, 'Fiesta de los Humedales', 'Paseos en canoa y avistamiento', 'CULTURAL', '2027-02-06', '2027-02-07', 'Embarcadero', 3.00),
  (3, 'Procesión de Semana Santa', 'Celebración religiosa', 'RELIGIOSO', '2027-03-26', '2027-03-28', 'Iglesia matriz', 0.00),
  (2, 'Regata del Río Quevedo', 'Competencia de canoas y kayaks', 'DEPORTIVO', '2026-10-04', NULL, 'Malecón', 0.00),
  (10, 'Feria del Arroz', 'Productos y gastronomía del arroz', 'FERIA', '2026-09-18', '2026-09-20', 'Plaza central', 0.00);

-- ===== Volumen a partir de una lista de 1 a 1000 =====
-- 1000 usuarios: 1 administrador, 46 guías (2 a 47) y 953 turistas
INSERT INTO guia.usuario (id_rol, id_idioma, nombres_usuario, apellidos_usuario, correo_usuario,
                     contrasena_hash_usuario, telefono_usuario, pais_usuario, fecha_registro_usuario)
SELECT CASE WHEN g = 1 THEN 3 WHEN g <= 47 THEN 2 ELSE 1 END,
       CASE WHEN g % 7 = 0 THEN 2 ELSE 1 END,
       'Nombre ' + CAST(g AS varchar(10)), 'Apellido ' + CAST(g AS varchar(10)),
       'usuario' + CAST(g AS varchar(10)) + '@correo.example',
       'hash_ficticio_' + LOWER(CONVERT(varchar(32), HASHBYTES('MD5', CAST(g AS varchar(10))), 2)),
       '09' + RIGHT('00000000' + CAST(g AS varchar(10)), 8),
       CASE WHEN g % 7 = 0 THEN 'Estados Unidos' ELSE 'Ecuador' END,
       DATEADD(hour, 12 * g, CAST('2024-03-01 09:00:00 -05:00' AS datetimeoffset(0)))
FROM #n ORDER BY g;

-- 1000 atractivos repartidos en las 30 parroquias y 6 categorías
INSERT INTO guia.atractivo_turistico (id_parroquia, id_categoria, nombre_atractivo, descripcion_atractivo,
                                 direccion_atractivo, latitud_atractivo, longitud_atractivo,
                                 costo_entrada_atractivo, estado_atractivo)
SELECT 1 + g % 30, 1 + g % 6,
       CHOOSE(1 + g % 6, 'Mirador', 'Museo', 'Picantería', 'Cascada', 'Hacienda', 'Parque') + ' ' + CAST(g AS varchar(10)),
       'Atractivo ficticio número ' + CAST(g AS varchar(10)), 'Vía principal km ' + CAST(g AS varchar(10)),
       -1.0 - (g % 100) * 0.01, -79.3 - (g % 60) * 0.01,
       CASE WHEN g % 5 < 3 THEN 0 ELSE (g % 5) * 1.50 END,
       CASE WHEN g % 50 = 0 THEN 'CERRADO' ELSE 'ACTIVO' END
FROM #n ORDER BY g;

-- Horarios: cada atractivo abre 6 o 7 de los 8 tipos de día (6400 filas)
INSERT INTO guia.horario_atractivo (id_atractivo, dia_semana_horario, hora_apertura_horario, hora_cierre_horario)
SELECT a, CHOOSE(d, 'LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO', 'FERIADO'),
       CASE WHEN d = 8 THEN '09:00' ELSE '08:00' END,
       CASE WHEN d = 8 THEN '15:00' ELSE '17:00' END
FROM (SELECT g AS a FROM #n) AS a CROSS JOIN (SELECT g AS d FROM #n WHERE g <= 8) AS d
WHERE (a + d) % 5 <> 0 ORDER BY a, d;

INSERT INTO guia.multimedia (id_atractivo, tipo_multimedia, url_multimedia, descripcion_multimedia, fecha_subida_multimedia)
SELECT g, CASE WHEN g % 5 = 0 THEN 'VIDEO' ELSE 'IMAGEN' END,
       'https://media.guialosrios.example/atractivo' + CAST(g AS varchar(10)) + CASE WHEN g % 5 = 0 THEN '.mp4' ELSE '.jpg' END,
       'Archivo ficticio ' + CAST(g AS varchar(10)), DATEADD(day, (g % 60), CAST('2026-09-01 10:00:00 -05:00' AS datetimeoffset(0)))
FROM #n ORDER BY g;

INSERT INTO guia.establecimiento (id_parroquia, id_tipo_estab, nombre_establecimiento, ruc_establecimiento,
                             direccion_establecimiento, telefono_establecimiento, correo_establecimiento,
                             rango_precio_establecimiento)
SELECT 1 + g % 30, 1 + g % 6, 'Establecimiento Los Ríos ' + CAST(g AS varchar(10)),
       '99' + RIGHT('00000000' + CAST(g AS varchar(10)), 8) + '001', 'Calle ficticia ' + CAST(g AS varchar(10)),
       '09' + CAST(90000000 + g AS varchar(10)), 'contacto' + CAST(g AS varchar(10)) + '@negocio.example',
       CHOOSE(1 + g % 3, 'ECONOMICO', 'MEDIO', 'ALTO')
FROM #n ORDER BY g;

-- 46 guías (usuarios 2 a 47); todos hablan español y 36 también inglés
INSERT INTO guia.guia_turistico (id_usuario, licencia_guia, especialidad_guia, tarifa_hora_guia)
SELECT g + 1, 'LIC-LR-' + RIGHT('0000' + CAST(g AS varchar(10)), 4),
       CHOOSE(1 + g % 4, 'Gastronomía', 'Aventura', 'Naturaleza', 'Historia'), 12 + g % 10
FROM #n WHERE g <= 46 ORDER BY g;

INSERT INTO guia.guia_idioma (id_guia, id_idioma, nivel_guia_idioma)
SELECT g, 1, 'NATIVO' FROM #n WHERE g <= 46
UNION ALL
SELECT g, 2, CHOOSE(1 + g % 3, 'BASICO', 'INTERMEDIO', 'AVANZADO') FROM #n WHERE g <= 36;


-- Recorrido de cada ruta
INSERT INTO guia.ruta_atractivo (id_ruta, id_atractivo, orden_ruta_atractivo, minutos_ruta_atractivo) VALUES
  (1, 6, 1, 45),
  (1, 8, 2, 60),
  (1, 9, 3, 75),
  (1, 10, 4, 90),
  (2, 11, 1, 45),
  (2, 12, 2, 60),
  (2, 13, 3, 75),
  (3, 15, 1, 45),
  (3, 16, 2, 60),
  (3, 17, 3, 75),
  (3, 18, 4, 90),
  (4, 20, 1, 45),
  (4, 21, 2, 60),
  (4, 22, 3, 75),
  (5, 1, 2, 60),
  (5, 2, 3, 75),
  (5, 3, 4, 90),
  (5, 25, 1, 45),
  (6, 4, 1, 45),
  (6, 5, 2, 60),
  (6, 6, 3, 75);

-- 1000 reservas. La fecha cambia cada 46 filas, así ningún guía repite fecha y hora
INSERT INTO guia.reserva_tour (id_usuario, id_ruta, id_guia, fecha_tour_reserva, hora_inicio_reserva,
                          num_personas_reserva, precio_persona_reserva, estado_reserva, fecha_registro_reserva)
SELECT 48 + g % 953, r.id_ruta, 1 + g % 46,
       DATEADD(day, g / 46, CAST('2026-11-15' AS date)), CASE WHEN g % 2 = 0 THEN '08:00' ELSE '14:00' END,
       1 + g % 6, r.precio_base_ruta,
       CASE WHEN g % 10 = 0 THEN 'CANCELADA'
            WHEN g / 46 < 12 THEN 'COMPLETADA'
            WHEN g % 2 = 0 THEN 'CONFIRMADA' ELSE 'PENDIENTE' END,
       DATEADD(day, (g % 40), CAST('2026-10-01 10:00:00 -05:00' AS datetimeoffset(0)))
FROM #n
JOIN guia.ruta_turistica r ON r.id_ruta = 1 + g % 6 ORDER BY g;

-- 1000 reseñas: dos de cada tres son de atractivos y el resto de establecimientos
INSERT INTO guia.resena (id_usuario, id_atractivo, id_establecimiento, calificacion_resena, comentario_resena, fecha_resena)
SELECT 48 + g % 953,
       CASE WHEN g % 3 <> 0 THEN g END, CASE WHEN g % 3 = 0 THEN g END,
       1 + g % 5, 'Reseña ficticia ' + CAST(g AS varchar(10)), DATEADD(day, (g % 90), CAST('2026-08-01 12:00:00 -05:00' AS datetimeoffset(0)))
FROM #n ORDER BY g;

INSERT INTO guia.favorito (id_usuario, id_atractivo, fecha_favorito)
SELECT g, 1 + (g * 3) % 1000, DATEADD(day, (g % 30), CAST('2026-09-01 08:00:00 -05:00' AS datetimeoffset(0)))
FROM #n;


COMMIT;
DROP TABLE #n;
GO
