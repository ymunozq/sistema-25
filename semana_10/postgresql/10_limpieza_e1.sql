-- Retira solo los dos objetos de prueba de E1 (como adm_guia)
SET ROLE guia_dba;
DROP VIEW  IF EXISTS reportes.v_promociones_t6;
DROP TABLE IF EXISTS guia.promocion_t6;
