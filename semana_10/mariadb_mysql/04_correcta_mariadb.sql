-- E6 · Versión correcta para MariaDB: un rol concreto y FOR en lugar de TO
SET DEFAULT ROLE rol_ventas FOR 'app_ventas'@'10.0.2.15';
SELECT User, Host, default_role FROM mysql.user WHERE User = 'app_ventas';
