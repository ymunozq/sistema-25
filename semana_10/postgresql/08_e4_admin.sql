-- E4 · adm_guia, desde el equipo del administrador
SELECT current_user AS cuenta, inet_client_addr() AS origen;
-- PERMITIDO: cambiar el esquema actuando como el dueño (se deshace)
BEGIN;
SET LOCAL ROLE guia_dba;
ALTER TABLE guia.evento ADD COLUMN aforo_t6 int;
ROLLBACK;
-- RECHAZADO: leer usuarios sin pedir antes el rol del dueño
SELECT count(*) FROM guia.usuario;
-- RECHAZADO: tareas de superusuario
CREATE ROLE intruso LOGIN;
SELECT rolname, rolpassword FROM pg_authid;
