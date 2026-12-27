-- ======================================================================
-- ABD · Tarea 4 · Semana 5 · Sentencias SQL, funciones y triggers
-- Sistema: guía turística (base guia_turistica, esquema guia) · PostgreSQL 18.7
-- ======================================================================
-- CÓMO EJECUTARLO EN TU MV (pgAdmin 4 → Query Tool, conectado como postgres)
--   1. Ejecuta el BLOQUE 0 una vez (si se reconecta la pestaña, repítelo).
--   2. Selecciona cada bloque «▶» completo, pulsa F5 y captura el resultado.
--      Cada bloque termina en el SELECT que debes capturar.
--   3. Orden: 0 → E1 → E2 → E3 → E4 → E5 → Tabla 2 → E6 → Limpieza.
-- Los errores de las pruebas son intencionales: pg_temp.probar() los devuelve
-- como texto para que se vean junto a los casos que sí pasan.
-- ======================================================================

-- ▶ BLOQUE 0 · Preparación
SET timezone = 'America/Guayaquil';
SET ROLE guia_dba;
SET search_path = guia, public;

CREATE OR REPLACE FUNCTION pg_temp.probar(sentencia text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE n bigint;
BEGIN
  EXECUTE sentencia;
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN 'OK (' || n || ' fila/s)';
EXCEPTION WHEN OTHERS THEN
  RETURN 'ERROR ' || SQLSTATE || ': ' || SQLERRM;
END $$;

SELECT current_database() AS base, current_user AS usuario,
       split_part(version(), ',', 1) AS version, now() AS fecha;


-- ======================================================================
-- E1 · OCHO SENTENCIAS SQL (captura cada una)
-- ======================================================================

-- ▶ S1 · JOIN de 3 tablas: reservas activas de la Ruta del Cacao desde 2027
SELECT r.id_reserva, rt.nombre_ruta, u.pais_usuario, r.fecha_tour_reserva,
       r.num_personas_reserva AS personas, r.estado_reserva
FROM guia.reserva_tour r
JOIN guia.ruta_turistica rt ON rt.id_ruta = r.id_ruta
JOIN guia.usuario u         ON u.id_usuario = r.id_usuario
WHERE rt.nombre_ruta = 'Ruta del Cacao'
  AND r.fecha_tour_reserva >= DATE '2027-01-01'
  AND r.estado_reserva IN ('PENDIENTE', 'CONFIRMADA')
ORDER BY r.fecha_tour_reserva, r.id_reserva
LIMIT 5;

-- ▶ S2 · Agregación con GROUP BY: reservas e importe por estado
SELECT estado_reserva, count(*) AS reservas,
       sum(num_personas_reserva) AS personas,
       sum(num_personas_reserva * precio_persona_reserva) AS importe
FROM guia.reserva_tour
GROUP BY estado_reserva
ORDER BY importe DESC;

-- ▶ S3 · GROUP BY + HAVING: cantones con 80 atractivos o más
SELECT c.nombre_canton, count(*) AS atractivos,
       count(*) FILTER (WHERE a.estado_atractivo = 'CERRADO') AS cerrados,
       round(avg(a.costo_entrada_atractivo), 2) AS costo_promedio
FROM guia.atractivo_turistico a
JOIN guia.parroquia p ON p.id_parroquia = a.id_parroquia
JOIN guia.canton c    ON c.id_canton = p.id_canton
GROUP BY c.nombre_canton
HAVING count(*) >= 80
ORDER BY atractivos DESC, c.nombre_canton;

-- ▶ S4 · Subconsulta escalar: rutas más caras que el precio promedio
SELECT nombre_ruta, precio_base_ruta,
       (SELECT round(avg(precio_base_ruta), 2) FROM guia.ruta_turistica) AS promedio
FROM guia.ruta_turistica
WHERE precio_base_ruta > (SELECT avg(precio_base_ruta) FROM guia.ruta_turistica)
ORDER BY precio_base_ruta DESC;

-- ▶ S5 · Subconsulta correlacionada (NOT EXISTS): usuarios activos sin reservas, por país
SELECT u.pais_usuario, count(*) AS usuarios_sin_reservas
FROM guia.usuario u
WHERE u.estado_usuario
  AND NOT EXISTS (SELECT 1 FROM guia.reserva_tour r WHERE r.id_usuario = u.id_usuario)
GROUP BY u.pais_usuario
ORDER BY usuarios_sin_reservas DESC, u.pais_usuario;

-- ▶ S6 · INSERT: tres cupones de prueba
INSERT INTO guia.cupones (codigo, descuento)
VALUES ('T4-A', 10), ('T4-B', 20), ('T4-C', 60)
RETURNING codigo, descuento, usado;

-- ▶ S7 · UPDATE con subconsulta: rebaja los cupones T4 que superan el promedio de los no usados
UPDATE guia.cupones
   SET descuento = descuento - 5
 WHERE codigo LIKE 'T4-%'
   AND descuento > (SELECT avg(descuento) FROM guia.cupones WHERE NOT usado)
RETURNING codigo, descuento AS descuento_nuevo;

-- ▶ S8 · DELETE: retira los cupones de prueba que nadie canjeó
DELETE FROM guia.cupones
 WHERE codigo LIKE 'T4-%' AND NOT usado
RETURNING codigo, descuento;


-- ======================================================================
-- E2 · FUNCIÓN ESCALAR: total de una reserva con cupón (IMMUTABLE)
-- ======================================================================
-- ▶ E2.a · Código
CREATE OR REPLACE FUNCTION guia.fn_total_con_cupon(
  p_personas int, p_precio numeric, p_descuento numeric DEFAULT 0)
RETURNS numeric
LANGUAGE plpgsql IMMUTABLE
SET search_path = guia, pg_temp
AS $$
BEGIN
  IF p_personas IS NULL OR p_personas NOT BETWEEN 1 AND 50 THEN
    RAISE EXCEPTION 'Personas fuera de rango (1 a 50): %', p_personas
      USING ERRCODE = 'check_violation';
  END IF;
  IF p_descuento IS NULL OR p_descuento < 0 OR p_descuento > 100 THEN
    RAISE EXCEPTION 'Descuento fuera de rango (0 a 100): %', p_descuento
      USING ERRCODE = 'check_violation';
  END IF;
  -- Se redondea el precio por persona, igual que sp_reservar_con_cupon
  RETURN p_personas * round(p_precio * (1 - p_descuento / 100), 2);
END $$;

-- ▶ E2.b · Pruebas (captura)
SELECT caso, esperado, obtenido,
       CASE WHEN obtenido LIKE esperado || '%' THEN 'correcto' ELSE 'REVISAR' END AS revision
FROM (VALUES
  (1, 'PASA: 2 personas, 25.00, sin cupón', '50.00',  guia.fn_total_con_cupon(2, 25.00)::text),
  (2, 'PASA: 4 personas, 25.00, cupón 10 %', '90.00', guia.fn_total_con_cupon(4, 25.00, 10)::text),
  (3, 'PASA: 3 personas, 12.00, cupón 15 %', '30.60', guia.fn_total_con_cupon(3, 12.00, 15)::text),
  (4, 'FALLA: descuento de 150 %', 'ERROR 23514', pg_temp.probar('SELECT guia.fn_total_con_cupon(2, 25.00, 150)')),
  (5, 'FALLA: 0 personas', 'ERROR 23514',          pg_temp.probar('SELECT guia.fn_total_con_cupon(0, 25.00)'))
) t(n, caso, esperado, obtenido)
ORDER BY n;


-- ======================================================================
-- E3 · FUNCIÓN QUE DEVUELVE UNA TABLA: ingresos por ruta (STABLE)
-- ======================================================================
-- ▶ E3.a · Código
CREATE OR REPLACE FUNCTION guia.fn_ingresos_por_ruta(p_desde date, p_hasta date)
RETURNS TABLE (ruta text, reservas bigint, personas bigint, ingresos numeric)
LANGUAGE plpgsql STABLE
SET search_path = guia, pg_temp
AS $$
BEGIN
  IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
    RAISE EXCEPTION 'Rango de fechas no válido: % a %', p_desde, p_hasta
      USING ERRCODE = 'invalid_parameter_value';
  END IF;
  RETURN QUERY
  SELECT rt.nombre_ruta::text,
         count(r.id_reserva),
         coalesce(sum(r.num_personas_reserva), 0)::bigint,
         coalesce(sum(r.num_personas_reserva * r.precio_persona_reserva), 0)
  FROM ruta_turistica rt
  LEFT JOIN reserva_tour r           -- LEFT JOIN: una ruta sin reservas sale con 0
         ON r.id_ruta = rt.id_ruta
        AND r.fecha_tour_reserva BETWEEN p_desde AND p_hasta
        AND r.estado_reserva <> 'CANCELADA'
  GROUP BY rt.id_ruta, rt.nombre_ruta
  ORDER BY 4 DESC, 1;
END $$;

-- ▶ E3.b · PASA: primer semestre de 2026 (captura)
SELECT * FROM guia.fn_ingresos_por_ruta('2026-01-01', '2026-06-30');

-- ▶ E3.c · Control con consulta directa, FALLA y volatilidad en el catálogo (captura)
SELECT 'PASA: el total coincide con la consulta directa' AS caso,
       (SELECT sum(ingresos) FROM guia.fn_ingresos_por_ruta('2026-01-01', '2026-06-30')) || ' = ' ||
       (SELECT sum(num_personas_reserva * precio_persona_reserva) FROM guia.reserva_tour
         WHERE fecha_tour_reserva BETWEEN '2026-01-01' AND '2026-06-30'
           AND estado_reserva <> 'CANCELADA') AS resultado
UNION ALL
SELECT 'FALLA: fechas invertidas',
       pg_temp.probar($q$SELECT * FROM guia.fn_ingresos_por_ruta('2026-06-30', '2026-01-01')$q$)
UNION ALL
SELECT 'Volatilidad de ' || proname,
       CASE provolatile WHEN 'i' THEN 'IMMUTABLE' WHEN 's' THEN 'STABLE' ELSE 'VOLATILE' END
FROM pg_proc
WHERE pronamespace = 'guia'::regnamespace
  AND proname IN ('fn_total_con_cupon', 'fn_ingresos_por_ruta');


-- ======================================================================
-- E4 · TRIGGER DE AUDITORÍA SOBRE CUPONES
-- ======================================================================
-- ▶ E4.a · Código. La función tg_auditar ya existe en el sistema y es genérica;
--   recibe el nombre de la columna clave. Lo nuevo es el trigger sobre cupones.
DROP TRIGGER IF EXISTS trg_auditoria_cupon ON guia.cupones;
CREATE TRIGGER trg_auditoria_cupon
AFTER INSERT OR UPDATE OR DELETE ON guia.cupones
FOR EACH ROW EXECUTE FUNCTION guia.tg_auditar('codigo');

SELECT pg_get_functiondef('guia.tg_auditar'::regproc) AS codigo_tg_auditar;

-- ▶ E4.b · Pruebas (captura)
DROP TABLE IF EXISTS pg_temp.e4;
CREATE TEMP TABLE e4 (n int, caso text, resultado text, filas_auditoria bigint);
DO $$
DECLARE
  v_ini bigint;
  v_casos text[] := ARRAY[
    'PASA: INSERT del cupón T4-AUD',        $q$INSERT INTO guia.cupones (codigo, descuento) VALUES ('T4-AUD', 10)$q$,
    'PASA: UPDATE del descuento a 30',      $q$UPDATE guia.cupones SET descuento = 30 WHERE codigo = 'T4-AUD'$q$,
    'NO AUDITA: UPDATE con el mismo valor', $q$UPDATE guia.cupones SET descuento = 30 WHERE codigo = 'T4-AUD'$q$,
    'FALLA: descuento 150 (lo frena el CHECK)', $q$UPDATE guia.cupones SET descuento = 150 WHERE codigo = 'T4-AUD'$q$,
    'PASA: DELETE del cupón',               $q$DELETE FROM guia.cupones WHERE codigo = 'T4-AUD'$q$];
  v_res text;
BEGIN
  SELECT coalesce(max(id_auditoria), 0) INTO v_ini FROM guia.auditoria;
  FOR i IN 1..5 LOOP
    v_res := pg_temp.probar(v_casos[2*i]);
    INSERT INTO e4 SELECT i, v_casos[2*i - 1], v_res, count(*)
      FROM guia.auditoria
     WHERE id_auditoria > v_ini AND tabla = 'cupones' AND id_registro = 'T4-AUD';
  END LOOP;
END $$;
SELECT * FROM e4 ORDER BY n;

-- ▶ E4.c · Lo que quedó registrado (captura)
SELECT operacion, id_registro, antes ->> 'descuento' AS antes,
       despues ->> 'descuento' AS despues, usuario_bd, fecha
FROM guia.auditoria
WHERE tabla = 'cupones' AND id_registro = 'T4-AUD'
ORDER BY id_auditoria DESC LIMIT 3;


-- ======================================================================
-- E5 · TRIGGER DE INTEGRIDAD: canje válido de un cupón
-- ======================================================================
-- Regla: solo canjea un usuario ACTIVO y un cupón ya canjeado no pasa a otro usuario.
-- ▶ E5.a · Código
CREATE OR REPLACE FUNCTION guia.tg_cupon_canje_valido()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = guia, pg_temp
AS $$
BEGIN
  -- 1. Compara la fila anterior con la nueva
  IF TG_OP = 'UPDATE' AND OLD.usado THEN
    IF NEW.id_usuario IS DISTINCT FROM OLD.id_usuario THEN
      RAISE EXCEPTION 'Cupón % ya canjeado por otro usuario', OLD.codigo
        USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
  END IF;
  -- 2. Consulta otra tabla
  IF NOT EXISTS (SELECT 1 FROM usuario
                 WHERE id_usuario = NEW.id_usuario AND estado_usuario) THEN
    RAISE EXCEPTION 'Cupón %: solo canjea un usuario activo', NEW.codigo
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_cupon_canje_valido ON guia.cupones;
CREATE TRIGGER trg_cupon_canje_valido
BEFORE INSERT OR UPDATE ON guia.cupones
FOR EACH ROW WHEN (NEW.usado)
EXECUTE FUNCTION guia.tg_cupon_canje_valido();

-- ▶ E5.b · Pruebas (captura)
DROP TABLE IF EXISTS pg_temp.e5;
CREATE TEMP TABLE e5 (n int, caso text, resultado text, usado boolean, id_usuario int);
DO $$
DECLARE
  v_act1 int; v_act2 int; v_inac int; v_res text;
  v_sql text := $q$UPDATE guia.cupones SET usado = true, id_usuario = %s, fecha_canje = now() WHERE codigo = 'T4-CAN'$q$;
BEGIN
  SELECT min(u.id_usuario) INTO v_act1 FROM guia.usuario u WHERE u.estado_usuario;
  SELECT min(u.id_usuario) INTO v_act2 FROM guia.usuario u WHERE u.estado_usuario AND u.id_usuario > v_act1;
  SELECT min(u.id_usuario) INTO v_inac FROM guia.usuario u WHERE NOT u.estado_usuario;
  DELETE FROM guia.cupones WHERE codigo = 'T4-CAN';
  INSERT INTO guia.cupones (codigo, descuento) VALUES ('T4-CAN', 10);

  v_res := pg_temp.probar(format(v_sql, coalesce(v_inac::text, 'NULL')));
  INSERT INTO e5 SELECT 1, 'FALLA: canje del usuario inactivo ' || coalesce(v_inac::text, '(no hay)'), v_res, c.usado, c.id_usuario
    FROM guia.cupones c WHERE codigo = 'T4-CAN';
  v_res := pg_temp.probar(format(v_sql, v_act1));
  INSERT INTO e5 SELECT 2, 'PASA: canje del usuario activo ' || v_act1, v_res, c.usado, c.id_usuario
    FROM guia.cupones c WHERE codigo = 'T4-CAN';
  v_res := pg_temp.probar(format(v_sql, v_act2));
  INSERT INTO e5 SELECT 3, 'FALLA: segundo canje, usuario activo ' || v_act2, v_res, c.usado, c.id_usuario
    FROM guia.cupones c WHERE codigo = 'T4-CAN';
  DELETE FROM guia.cupones WHERE codigo = 'T4-CAN';
END $$;
SELECT * FROM e5 ORDER BY n;


-- ======================================================================
-- TABLA 2 · COSTO DEL TRIGGER DE AUDITORÍA (10 000 filas, 3 repeticiones)
-- ======================================================================
-- ▶ Tabla 2 · Ejecuta el bloque completo y captura. Necesita E4.a y E5.a.
-- Cada inserción se deshace, así que cupones y auditoria quedan como estaban.
-- La repetición 0 calienta la caché y no se cuenta. Los casos se alternan.
DROP TABLE IF EXISTS pg_temp.tiempos;
CREATE TEMP TABLE tiempos (caso text, rep int, ms numeric, filas_auditoria bigint);
DO $$
DECLARE
  t0 timestamptz; v_ms numeric; v_ini bigint; v_aud bigint; v_caso text;
BEGIN
  FOR i IN 0..3 LOOP
    FOREACH v_caso IN ARRAY ARRAY['Sin trigger', 'Con trigger'] LOOP
      BEGIN
        IF v_caso = 'Sin trigger' THEN
          ALTER TABLE guia.cupones DISABLE TRIGGER trg_auditoria_cupon;
        END IF;
        SELECT coalesce(max(id_auditoria), 0) INTO v_ini FROM guia.auditoria;
        t0 := clock_timestamp();
        INSERT INTO guia.cupones (codigo, descuento)
        SELECT 'BENCH-' || g, 10 FROM generate_series(1, 10000) g;
        v_ms := extract(epoch FROM clock_timestamp() - t0) * 1000;
        SELECT count(*) INTO v_aud FROM guia.auditoria WHERE id_auditoria > v_ini;
        RAISE EXCEPTION 'deshacer' USING ERRCODE = 'P0099';   -- deshace el INSERT y el DISABLE
      EXCEPTION WHEN SQLSTATE 'P0099' THEN NULL;
      END;
      INSERT INTO tiempos VALUES (v_caso, i, round(v_ms, 1), v_aud);
    END LOOP;
  END LOOP;
END $$;
SELECT caso,
       max(ms) FILTER (WHERE rep = 1) AS rep1_ms,
       max(ms) FILTER (WHERE rep = 2) AS rep2_ms,
       max(ms) FILTER (WHERE rep = 3) AS rep3_ms,
       round(avg(ms), 1) AS promedio_ms,
       round(avg(ms) / min(avg(ms)) OVER (), 1) AS veces,
       max(filas_auditoria) AS filas_auditoria
FROM tiempos WHERE rep > 0
GROUP BY caso ORDER BY caso DESC;


-- ======================================================================
-- E6 · CORRIGE A LA IA (esquema aparte: t4_ia)
-- ======================================================================
-- ▶ E6.a · Tabla y trigger propuesto por la IA, sin modificar
DROP SCHEMA IF EXISTS t4_ia CASCADE;
RESET ROLE;
CREATE SCHEMA IF NOT EXISTS t4_ia AUTHORIZATION guia_dba;
SET ROLE guia_dba;
SET search_path = t4_ia;
CREATE TABLE ventas (id int PRIMARY KEY, monto numeric(10,2) NOT NULL);
INSERT INTO ventas VALUES (1, 100), (2, 200);

CREATE OR REPLACE FUNCTION ventas_ins_a_upd() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  UPDATE ventas SET monto = NEW.monto WHERE id = NEW.id;
  RETURN NULL; -- cancela el INSERT original
END $$;

CREATE TRIGGER trg_ventas_ins BEFORE INSERT ON ventas
FOR EACH ROW EXECUTE FUNCTION ventas_ins_a_upd();

-- ▶ E6.b · Reproducción y corrección, con conteo de filas (captura)
SET search_path = t4_ia;
DROP TABLE IF EXISTS pg_temp.e6;
CREATE TEMP TABLE e6 (n int, paso text, respuesta text, total_filas bigint, contenido text);
DO $$
DECLARE
  v_res text;
  v_pasos text[] := ARRAY[
    'Estado inicial',                       'SELECT 1',
    'Trigger IA: INSERT (1, 150), clave existente', 'INSERT INTO ventas VALUES (1, 150)',
    'Trigger IA: INSERT (3, 300), clave NUEVA',     'INSERT INTO ventas VALUES (3, 300)',
    'Se elimina el trigger',                'DROP TRIGGER trg_ventas_ins ON ventas',
    'ON CONFLICT: (1, 175) y (3, 300)',
    'INSERT INTO ventas VALUES (1, 175), (3, 300) ON CONFLICT (id) DO UPDATE SET monto = EXCLUDED.monto'];
BEGIN
  FOR i IN 1..5 LOOP
    v_res := pg_temp.probar(v_pasos[2*i]);
    INSERT INTO e6 SELECT i, v_pasos[2*i - 1],
           CASE WHEN i IN (1, 4) THEN '-' ELSE v_res END,
           count(*), string_agg(id || '=' || monto, ', ' ORDER BY id) FROM ventas;
  END LOOP;
END $$;
SELECT * FROM e6 ORDER BY n;


-- ======================================================================
-- LIMPIEZA (después de tener todas las capturas)
-- ======================================================================
-- ▶ Borra el esquema de prueba. Las funciones y triggers de guia se quedan.
DROP SCHEMA IF EXISTS t4_ia CASCADE;
SET search_path = guia, public;
SELECT count(*) AS cupones_de_prueba_restantes
FROM guia.cupones WHERE codigo LIKE 'T4-%' OR codigo LIKE 'BENCH-%';
RESET ROLE;
