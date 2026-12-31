-- ============================================================================
-- Tarea 6 · Semana 10 · Sistema 25: guía turística (esquema guia)
-- 01 · Roles por función, privilegios mínimos, objetos futuros y cuentas
--
-- Motor:     PostgreSQL 16 o posterior (usa GRANT ... WITH INHERIT / SET)
-- Ejecutar:  como postgres, conectado a la base del sistema. Es re-ejecutable.
-- Requiere:  el rol guia_dba (NO superusuario), dueño del esquema guia.
-- Contraseñas: aquí no hay ninguna. Se asignan después con \password.
-- ============================================================================
BEGIN;

-- ▶ BLOQUE 1 · Un rol por función (NOLOGIN: agrupan privilegios, no se conectan)
DO $$
DECLARE r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['rol_app','rol_consulta','rol_respaldo','rol_admin'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', r);
    END IF;
  END LOOP;
END $$;
COMMENT ON ROLE rol_app      IS 'Función: aplicación web de reservas';
COMMENT ON ROLE rol_consulta IS 'Función: personal que solo consulta reportes';
COMMENT ON ROLE rol_respaldo IS 'Función: respaldo lógico con pg_dump';
COMMENT ON ROLE rol_admin    IS 'Función: administración del esquema, sin superusuario';

-- ▶ BLOQUE 2 · Una cuenta por función (LOGIN, sin contraseña todavía)
DO $$
DECLARE c text;
BEGIN
  FOREACH c IN ARRAY ARRAY['app_guia','con_reportes','res_respaldo','adm_guia'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = c) THEN
      EXECUTE format('CREATE ROLE %I LOGIN', c);
    END IF;
  END LOOP;
END $$;
ALTER ROLE app_guia     NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 20;
ALTER ROLE con_reportes NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 5;
ALTER ROLE res_respaldo NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 2;
ALTER ROLE adm_guia     NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 2;
GRANT rol_app      TO app_guia;
GRANT rol_consulta TO con_reportes;
GRANT rol_respaldo TO res_respaldo;
GRANT rol_admin    TO adm_guia;

-- ▶ BLOQUE 3 · Entrada a la base: se cierra a PUBLIC y se abre rol por rol
DO $$
BEGIN
  EXECUTE format('REVOKE ALL ON DATABASE %I FROM PUBLIC', current_database());
  EXECUTE format('REVOKE ALL ON DATABASE %I FROM app_guia', current_database());
  EXECUTE format('GRANT CONNECT ON DATABASE %I TO rol_app, rol_consulta, rol_respaldo, rol_admin',
                 current_database());
END $$;

-- ▶ BLOQUE 4 · Segmentación: esquema reportes, sin datos personales
CREATE SCHEMA IF NOT EXISTS reportes AUTHORIZATION guia_dba;
SET LOCAL ROLE guia_dba;                    -- lo que sigue lo crea y concede el dueño

CREATE OR REPLACE VIEW reportes.v_reservas_por_ruta AS
SELECT rt.nombre_ruta AS ruta, r.estado_reserva AS estado, count(*) AS reservas,
       sum(r.num_personas_reserva) AS personas,
       sum(r.num_personas_reserva * r.precio_persona_reserva) AS importe
FROM guia.reserva_tour r
JOIN guia.ruta_turistica rt ON rt.id_ruta = r.id_ruta
GROUP BY rt.nombre_ruta, r.estado_reserva;

CREATE OR REPLACE VIEW reportes.v_atractivos_por_canton AS
SELECT c.nombre_canton AS canton, count(*) AS atractivos,
       count(*) FILTER (WHERE a.estado_atractivo = 'ACTIVO') AS activos,
       round(avg(a.costo_entrada_atractivo), 2) AS costo_promedio
FROM guia.atractivo_turistico a
JOIN guia.parroquia p ON p.id_parroquia = a.id_parroquia
JOIN guia.canton c    ON c.id_canton = p.id_canton
GROUP BY c.nombre_canton;

-- ▶ BLOQUE 5 · Rutinas para que la aplicación no toque las tablas sensibles
-- Devuelve la credencial de UNA cuenta activa; la aplicación nunca lista la tabla usuario.
CREATE OR REPLACE FUNCTION guia.fn_credencial(p_correo text)
RETURNS TABLE (id_usuario int, contrasena_hash text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = guia, pg_temp
AS $$
  SELECT u.id_usuario, u.contrasena_hash_usuario::text
  FROM usuario u
  WHERE lower(u.correo_usuario) = lower(p_correo) AND u.estado_usuario
$$;

-- Alta de turistas: el rol queda fijo, así nadie se registra como administrador.
CREATE OR REPLACE PROCEDURE guia.sp_alta_turista(
  p_nombres varchar, p_apellidos varchar, p_correo varchar, p_hash varchar,
  INOUT p_id_usuario int DEFAULT NULL)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = guia, pg_temp
AS $$
BEGIN
  CALL sp_registrar_usuario(p_nombres, p_apellidos, p_correo, p_hash, 'TURISTA',
                            p_id_usuario => p_id_usuario);
END $$;

-- Estas dos ya existían; pasan a ejecutarse con los permisos de su dueño (guia_dba).
ALTER FUNCTION  guia.fn_reservas_de_usuario(int) SECURITY DEFINER;
ALTER PROCEDURE guia.sp_registrar_resena(int, int, text, int, int, int) SECURITY DEFINER;
REVOKE EXECUTE ON FUNCTION  guia.fn_credencial(text) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE guia.sp_alta_turista(varchar, varchar, varchar, varchar, int) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION  guia.fn_reservas_de_usuario(int) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE guia.sp_registrar_resena(int, int, text, int, int, int) FROM PUBLIC;

-- ▶ BLOQUE 6 · Privilegios de rol_app
REVOKE ALL ON SCHEMA guia FROM PUBLIC, app_guia;     -- app_guia deja de tener permisos directos
REVOKE ALL ON PROCEDURE guia.sp_registrar_reserva(int, int, date, time, int, int, numeric) FROM app_guia;
GRANT USAGE ON SCHEMA guia TO rol_app;
GRANT SELECT ON guia.categoria, guia.canton, guia.parroquia, guia.idioma,          -- catálogo público
                guia.tipo_establecimiento, guia.atractivo_turistico, guia.horario_atractivo,
                guia.multimedia, guia.evento, guia.ruta_turistica, guia.ruta_atractivo TO rol_app;
GRANT SELECT (id_establecimiento, id_parroquia, id_tipo_estab, nombre_establecimiento)  -- sin RUC ni contacto
      ON guia.establecimiento TO rol_app;
GRANT SELECT (id_resena, id_atractivo, id_establecimiento, calificacion_resena,         -- sin id_usuario
              comentario_resena, fecha_resena) ON guia.resena TO rol_app;
GRANT EXECUTE ON FUNCTION  guia.fn_credencial(text), guia.fn_reservas_de_usuario(int) TO rol_app;
GRANT EXECUTE ON PROCEDURE guia.sp_alta_turista(varchar, varchar, varchar, varchar, int),
                           guia.sp_registrar_reserva(int, int, date, time, int, int, numeric),
                           guia.sp_registrar_resena(int, int, text, int, int, int) TO rol_app;

-- ▶ BLOQUE 7 · Privilegios de rol_consulta: solo el esquema reportes
GRANT USAGE ON SCHEMA reportes TO rol_consulta;
GRANT SELECT ON ALL TABLES IN SCHEMA reportes TO rol_consulta;        -- "TABLES" incluye las vistas

-- ▶ BLOQUE 8 · Privilegios de rol_respaldo: leer todo el sistema, no escribir nada
GRANT USAGE ON SCHEMA guia, reportes TO rol_respaldo;
GRANT SELECT ON ALL TABLES    IN SCHEMA guia, reportes TO rol_respaldo;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA guia, reportes TO rol_respaldo;

-- ▶ BLOQUE 9 · Objetos futuros: lo que guia_dba cree desde ahora
ALTER DEFAULT PRIVILEGES FOR ROLE guia_dba IN SCHEMA guia, reportes GRANT SELECT ON TABLES    TO rol_respaldo;
ALTER DEFAULT PRIVILEGES FOR ROLE guia_dba IN SCHEMA guia, reportes GRANT SELECT ON SEQUENCES TO rol_respaldo;
ALTER DEFAULT PRIVILEGES FOR ROLE guia_dba IN SCHEMA reportes       GRANT SELECT ON TABLES    TO rol_consulta;
ALTER DEFAULT PRIVILEGES FOR ROLE guia_dba REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
-- A propósito, rol_app y rol_consulta NO reciben nada automático en el esquema guia.
RESET ROLE;

-- ▶ BLOQUE 10 · Privilegios de rol_admin: puede actuar como el dueño, pero debe pedirlo
GRANT guia_dba   TO rol_admin WITH INHERIT FALSE, SET TRUE;   -- exige SET ROLE guia_dba
GRANT pg_monitor TO rol_admin;                                -- ver actividad y estadísticas

COMMIT;

-- ▶ BLOQUE 11 · Contraseñas: en psql, una por una. No se ven ni quedan en el historial.
--   \password app_guia
--   \password con_reportes
--   \password res_respaldo
--   \password adm_guia
