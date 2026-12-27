-- 03_conteos_sqlserver.sql · Conteo por tabla. Solo lee.
SET NOCOUNT ON;
USE guia_turistica;
SELECT CAST(SERVERPROPERTY('ProductVersion') AS varchar(20)) AS version_sql, DB_NAME() AS base, SYSDATETIME() AS momento;
WITH c (n, tabla, filas) AS (
SELECT 1, 'rol', COUNT(*) FROM guia.rol
UNION ALL SELECT 2, 'idioma', COUNT(*) FROM guia.idioma
UNION ALL SELECT 3, 'canton', COUNT(*) FROM guia.canton
UNION ALL SELECT 4, 'parroquia', COUNT(*) FROM guia.parroquia
UNION ALL SELECT 5, 'categoria', COUNT(*) FROM guia.categoria
UNION ALL SELECT 6, 'tipo_establecimiento', COUNT(*) FROM guia.tipo_establecimiento
UNION ALL SELECT 7, 'usuario', COUNT(*) FROM guia.usuario
UNION ALL SELECT 8, 'atractivo_turistico', COUNT(*) FROM guia.atractivo_turistico
UNION ALL SELECT 9, 'horario_atractivo', COUNT(*) FROM guia.horario_atractivo
UNION ALL SELECT 10, 'multimedia', COUNT(*) FROM guia.multimedia
UNION ALL SELECT 11, 'establecimiento', COUNT(*) FROM guia.establecimiento
UNION ALL SELECT 12, 'ruta_turistica', COUNT(*) FROM guia.ruta_turistica
UNION ALL SELECT 13, 'ruta_atractivo', COUNT(*) FROM guia.ruta_atractivo
UNION ALL SELECT 14, 'guia_turistico', COUNT(*) FROM guia.guia_turistico
UNION ALL SELECT 15, 'guia_idioma', COUNT(*) FROM guia.guia_idioma
UNION ALL SELECT 16, 'reserva_tour', COUNT(*) FROM guia.reserva_tour
UNION ALL SELECT 17, 'resena', COUNT(*) FROM guia.resena
UNION ALL SELECT 18, 'favorito', COUNT(*) FROM guia.favorito
UNION ALL SELECT 19, 'evento', COUNT(*) FROM guia.evento
)
SELECT CAST(tabla AS varchar(24)) AS tabla, filas FROM (
  SELECT n, tabla, filas FROM c
  UNION ALL SELECT 99, 'TOTAL (19 tablas)', SUM(filas) FROM c
) AS x ORDER BY n;
