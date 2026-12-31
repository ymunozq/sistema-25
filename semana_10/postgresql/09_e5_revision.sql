-- E5 · Revisión final de privilegios (como postgres; solo lee)
-- ▶ E5.a · Cuentas: atributos y rol. Ninguna debe tener superusuario, creación de bases o de roles
SELECT r.rolname AS cuenta, g.rolname AS rol, r.rolsuper AS super, r.rolcreatedb AS crea_bd,
       r.rolcreaterole AS crea_rol, r.rolconnlimit AS limite,
       m.inherit_option AS hereda, m.set_option AS set_role
FROM pg_auth_members m
JOIN pg_roles r ON r.oid = m.member
JOIN pg_roles g ON g.oid = m.roleid
WHERE r.rolname IN ('app_guia','con_reportes','res_respaldo','adm_guia','rol_admin')
ORDER BY r.rolname, g.rolname;

-- ▶ E5.b · Privilegios de cada rol: tablas y vistas, columnas sueltas y rutinas
SELECT grantee AS rol, table_schema AS esquema, privilege_type AS privilegio, count(*) AS objetos
FROM information_schema.role_table_grants
WHERE grantee LIKE 'rol\_%' AND table_schema IN ('guia','reportes')
GROUP BY 1, 2, 3
UNION ALL
SELECT cp.grantee, cp.table_schema, cp.privilege_type || ' (columnas de ' || cp.table_name || ')', count(*)
FROM information_schema.column_privileges cp
WHERE cp.grantee LIKE 'rol\_%' AND NOT EXISTS (
  SELECT 1 FROM information_schema.role_table_grants t
  WHERE (t.grantee, t.table_schema, t.table_name) = (cp.grantee, cp.table_schema, cp.table_name))
GROUP BY cp.grantee, cp.table_schema, cp.privilege_type, cp.table_name
UNION ALL
SELECT grantee, routine_schema, privilege_type || ' (rutinas)', count(*)
FROM information_schema.role_routine_grants
WHERE grantee LIKE 'rol\_%' AND routine_schema IN ('guia','reportes')
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- ▶ E5.c · ¿Qué cuentas llegan a los datos sensibles? (privilegio efectivo)
SELECT c.cuenta, t.tabla,
       has_table_privilege(c.cuenta, t.tabla, 'SELECT') AS lee,
       has_any_column_privilege(c.cuenta, t.tabla, 'SELECT') AS lee_columnas,
       has_table_privilege(c.cuenta, t.tabla, 'INSERT, UPDATE, DELETE, TRUNCATE') AS escribe
FROM unnest(ARRAY['app_guia','con_reportes','res_respaldo','adm_guia']) AS c(cuenta)
CROSS JOIN unnest(ARRAY['guia.usuario','guia.reserva_tour','guia.auditoria']) AS t(tabla)
ORDER BY 1, 2;

-- ▶ E5.d · Privilegios por defecto para objetos futuros
SELECT pg_get_userbyid(d.defaclrole) AS creador, coalesce(n.nspname, '(todos)') AS esquema,
       CASE d.defaclobjtype WHEN 'r' THEN 'tablas y vistas' WHEN 'S' THEN 'secuencias'
                            WHEN 'f' THEN 'rutinas' END AS objetos, d.defaclacl AS privilegios
FROM pg_default_acl d LEFT JOIN pg_namespace n ON n.oid = d.defaclnamespace
ORDER BY 2, 3;

-- ▶ E5.e · Reglas de acceso por host que está usando el servidor
SELECT rule_number AS n, database AS base, user_name AS cuenta,
       address || CASE netmask WHEN '255.255.255.255' THEN '/32' WHEN '255.255.255.0' THEN '/24'
                               ELSE coalesce(' ' || netmask, '') END AS origen,
       auth_method AS metodo, error
FROM pg_hba_file_rules
WHERE user_name && ARRAY['app_guia','con_reportes','res_respaldo','adm_guia']
ORDER BY rule_number;
