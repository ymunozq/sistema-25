-- E2 · app_guia, desde el servidor de la aplicación
SELECT current_user AS cuenta, inet_client_addr() AS origen;
-- PERMITIDO: reservar por el procedimiento (se deshace para no dejar datos)
BEGIN;
CALL guia.sp_registrar_reserva(1, 1, current_date + 45, '10:00', 2, NULL, NULL);
ROLLBACK;
-- RECHAZADO: leer la tabla de usuarios
SELECT correo_usuario, contrasena_hash_usuario FROM guia.usuario;
-- RECHAZADO: cambiar un precio y borrar reservas
UPDATE guia.ruta_turistica SET precio_base_ruta = 1;
DELETE FROM guia.reserva_tour;
