-- E1 · Se ejecuta como adm_guia. Crea objetos nuevos SIN ningún GRANT.
\conninfo
CREATE TABLE guia.promocion_t6 (id int PRIMARY KEY, detalle text);
SET ROLE guia_dba;
CREATE TABLE guia.promocion_t6 (id int PRIMARY KEY, detalle text);
INSERT INTO guia.promocion_t6 VALUES (1, 'Feriado de Carnaval');
CREATE VIEW reportes.v_promociones_t6 AS SELECT count(*) AS promociones FROM guia.promocion_t6;
