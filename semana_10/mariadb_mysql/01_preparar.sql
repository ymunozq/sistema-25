-- E6 · Preparación, igual en MariaDB 10.11 y MySQL 8.4 (como root).
-- La cuenta nace bloqueada y sin contraseña; se activa con 02_activar_cuenta.sh.
SELECT VERSION() AS motor;
CREATE DATABASE t6_ventas;
CREATE TABLE t6_ventas.pedido (id INT PRIMARY KEY, total DECIMAL(8,2));
INSERT INTO t6_ventas.pedido VALUES (1, 25.00), (2, 40.00);
CREATE ROLE rol_ventas;
GRANT SELECT, INSERT ON t6_ventas.* TO rol_ventas;
CREATE USER 'app_ventas'@'10.0.2.15' ACCOUNT LOCK;
GRANT rol_ventas TO 'app_ventas'@'10.0.2.15';
