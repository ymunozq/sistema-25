-- E3 · con_reportes, desde la red interna
SELECT current_user AS cuenta, inet_client_addr() AS origen;
-- PERMITIDO: leer un reporte agregado
SELECT * FROM reportes.v_reservas_por_ruta WHERE estado = 'CONFIRMADA' ORDER BY importe DESC LIMIT 3;
-- RECHAZADO: llegar a los datos personales
SELECT nombres_usuario, telefono_usuario FROM guia.usuario;
-- RECHAZADO: guardar una copia de los datos en la base
CREATE TABLE reportes.copia AS SELECT * FROM reportes.v_reservas_por_ruta;
