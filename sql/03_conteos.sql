-- 03_conteos.sql · Conteo por tabla (evidencias E5 y E6). Solo lee.
SET client_encoding = 'UTF8';
SELECT current_user AS usuario, current_database() AS base, inet_server_addr() AS servidor, now()::timestamp(0) AS momento;

WITH c(n, tabla, filas) AS (
SELECT 1, 'rol', count(*) FROM guia.rol
UNION ALL SELECT 2, 'idioma', count(*) FROM guia.idioma
UNION ALL SELECT 3, 'canton', count(*) FROM guia.canton
UNION ALL SELECT 4, 'parroquia', count(*) FROM guia.parroquia
UNION ALL SELECT 5, 'categoria', count(*) FROM guia.categoria
UNION ALL SELECT 6, 'tipo_establecimiento', count(*) FROM guia.tipo_establecimiento
UNION ALL SELECT 7, 'usuario', count(*) FROM guia.usuario
UNION ALL SELECT 8, 'atractivo_turistico', count(*) FROM guia.atractivo_turistico
UNION ALL SELECT 9, 'horario_atractivo', count(*) FROM guia.horario_atractivo
UNION ALL SELECT 10, 'multimedia', count(*) FROM guia.multimedia
UNION ALL SELECT 11, 'establecimiento', count(*) FROM guia.establecimiento
UNION ALL SELECT 12, 'ruta_turistica', count(*) FROM guia.ruta_turistica
UNION ALL SELECT 13, 'ruta_atractivo', count(*) FROM guia.ruta_atractivo
UNION ALL SELECT 14, 'guia_turistico', count(*) FROM guia.guia_turistico
UNION ALL SELECT 15, 'guia_idioma', count(*) FROM guia.guia_idioma
UNION ALL SELECT 16, 'reserva_tour', count(*) FROM guia.reserva_tour
UNION ALL SELECT 17, 'resena', count(*) FROM guia.resena
UNION ALL SELECT 18, 'favorito', count(*) FROM guia.favorito
UNION ALL SELECT 19, 'evento', count(*) FROM guia.evento
)
SELECT tabla, filas FROM (
  SELECT n, tabla, filas FROM c
  UNION ALL SELECT 99, 'TOTAL (19 tablas)', sum(filas) FROM c
) AS x ORDER BY n;
