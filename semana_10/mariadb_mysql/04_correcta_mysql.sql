-- E6 · Versión correcta para MySQL 8: ALL (o una lista de roles) y TO
SET DEFAULT ROLE ALL TO 'app_ventas'@'10.0.2.15';
SELECT USER, HOST, DEFAULT_ROLE_USER FROM mysql.default_roles WHERE USER = 'app_ventas';
