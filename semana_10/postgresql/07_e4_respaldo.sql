-- E4 · res_respaldo, dentro del servidor (la prueba permitida es pg_dump)
SELECT current_user AS cuenta, inet_client_addr() AS origen;
-- RECHAZADO: escribir en lo que respalda
UPDATE guia.usuario SET estado_usuario = false;
DELETE FROM guia.auditoria;
