-- 01_esquema.sql · Sistema guia_turistica (guía turística de Los Ríos, datos ficticios)
-- 19 tablas relacionadas con sus claves y restricciones, en el esquema guia.
-- Se ejecuta como guia_s4, dueño de la base (nunca como postgres), sobre una base vacía:
--   psql -h 192.168.56.102 -U guia_s4 -d guia_turistica_s4 -v ON_ERROR_STOP=1 -f sql/01_esquema.sql
-- Si el esquema ya existe se detiene con un error y no borra nada.
SET client_encoding = 'UTF8';
BEGIN;

CREATE SCHEMA guia;
SET LOCAL search_path = guia, pg_temp;

CREATE TABLE rol (
    id_rol integer GENERATED ALWAYS AS IDENTITY,
    nombre_rol varchar(30) NOT NULL,
    descripcion_rol varchar(150),
    CONSTRAINT rol_pkey PRIMARY KEY (id_rol),
    CONSTRAINT rol_nombre_rol_key UNIQUE (nombre_rol)
);
COMMENT ON TABLE rol IS 'Roles de los usuarios de la aplicación';

CREATE TABLE idioma (
    id_idioma integer GENERATED ALWAYS AS IDENTITY,
    codigo_idioma character(2) NOT NULL,
    nombre_idioma varchar(40) NOT NULL,
    CONSTRAINT idioma_codigo_idioma_check CHECK (codigo_idioma ~ '^[a-z]{2}$'),
    CONSTRAINT idioma_pkey PRIMARY KEY (id_idioma),
    CONSTRAINT idioma_codigo_idioma_key UNIQUE (codigo_idioma)
);
COMMENT ON TABLE idioma IS 'Idiomas de la aplicación y de los guías: español e inglés';

CREATE TABLE canton (
    id_canton integer GENERATED ALWAYS AS IDENTITY,
    nombre_canton varchar(60) NOT NULL,
    poblacion_canton integer,
    superficie_km2_canton numeric(8,2),
    descripcion_canton text,
    CONSTRAINT canton_poblacion_canton_check CHECK (poblacion_canton >= 0),
    CONSTRAINT canton_superficie_km2_canton_check CHECK (superficie_km2_canton > 0),
    CONSTRAINT canton_pkey PRIMARY KEY (id_canton),
    CONSTRAINT canton_nombre_canton_key UNIQUE (nombre_canton)
);
COMMENT ON TABLE canton IS 'Cantones de la provincia de Los Ríos (población: Censo INEC 2022)';

CREATE TABLE parroquia (
    id_parroquia integer GENERATED ALWAYS AS IDENTITY,
    id_canton integer NOT NULL,
    nombre_parroquia varchar(60) NOT NULL,
    tipo_parroquia varchar(10) NOT NULL,
    CONSTRAINT parroquia_tipo_parroquia_check CHECK (tipo_parroquia IN ('URBANA', 'RURAL')),
    CONSTRAINT parroquia_pkey PRIMARY KEY (id_parroquia),
    CONSTRAINT parroquia_id_canton_nombre_parroquia_key UNIQUE (id_canton, nombre_parroquia),
    CONSTRAINT parroquia_id_canton_fkey FOREIGN KEY (id_canton) REFERENCES canton(id_canton)
);
COMMENT ON TABLE parroquia IS 'Parroquias urbanas y rurales de cada cantón';

CREATE TABLE categoria (
    id_categoria integer GENERATED ALWAYS AS IDENTITY,
    nombre_categoria varchar(50) NOT NULL,
    descripcion_categoria varchar(200),
    icono_categoria varchar(255),
    CONSTRAINT categoria_pkey PRIMARY KEY (id_categoria),
    CONSTRAINT categoria_nombre_categoria_key UNIQUE (nombre_categoria)
);
COMMENT ON TABLE categoria IS 'Clasificación de los atractivos (natural, cultural, gastronómico...)';

CREATE TABLE tipo_establecimiento (
    id_tipo_estab integer GENERATED ALWAYS AS IDENTITY,
    nombre_tipo_estab varchar(40) NOT NULL,
    descripcion_tipo_estab varchar(150),
    CONSTRAINT tipo_establecimiento_pkey PRIMARY KEY (id_tipo_estab),
    CONSTRAINT tipo_establecimiento_nombre_tipo_estab_key UNIQUE (nombre_tipo_estab)
);
COMMENT ON TABLE tipo_establecimiento IS 'Clasificación de los establecimientos (hotel, restaurante...)';

CREATE TABLE usuario (
    id_usuario integer GENERATED ALWAYS AS IDENTITY,
    id_rol integer NOT NULL,
    id_idioma integer NOT NULL,
    nombres_usuario varchar(60) NOT NULL,
    apellidos_usuario varchar(60) NOT NULL,
    correo_usuario varchar(100) NOT NULL,
    contrasena_hash_usuario varchar(255) NOT NULL,
    telefono_usuario varchar(15),
    pais_usuario varchar(50),
    fecha_registro_usuario timestamptz NOT NULL DEFAULT now(),
    estado_usuario boolean DEFAULT true NOT NULL,
    CONSTRAINT usuario_correo_usuario_check CHECK (correo_usuario LIKE '%_@_%._%'),
    CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario),
    CONSTRAINT usuario_correo_usuario_key UNIQUE (correo_usuario),
    CONSTRAINT usuario_id_idioma_fkey FOREIGN KEY (id_idioma) REFERENCES idioma(id_idioma),
    CONSTRAINT usuario_id_rol_fkey FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
);
COMMENT ON TABLE usuario IS 'Personas registradas en la app: turistas, guías y administradores (según id_rol)';

CREATE TABLE atractivo_turistico (
    id_atractivo integer GENERATED ALWAYS AS IDENTITY,
    id_parroquia integer NOT NULL,
    id_categoria integer NOT NULL,
    nombre_atractivo varchar(120) NOT NULL,
    descripcion_atractivo text,
    direccion_atractivo varchar(150),
    latitud_atractivo numeric(9,6),
    longitud_atractivo numeric(9,6),
    costo_entrada_atractivo numeric(6,2) DEFAULT 0 NOT NULL,
    estado_atractivo varchar(15) DEFAULT 'ACTIVO' NOT NULL,
    CONSTRAINT atractivo_turistico_costo_entrada_atractivo_check CHECK (costo_entrada_atractivo >= 0),
    CONSTRAINT atractivo_turistico_estado_atractivo_check CHECK (estado_atractivo IN ('ACTIVO', 'CERRADO')),
    CONSTRAINT atractivo_turistico_latitud_atractivo_check CHECK ((latitud_atractivo >= -90) AND (latitud_atractivo <= 90)),
    CONSTRAINT atractivo_turistico_longitud_atractivo_check CHECK ((longitud_atractivo >= -180) AND (longitud_atractivo <= 180)),
    CONSTRAINT atractivo_turistico_pkey PRIMARY KEY (id_atractivo),
    CONSTRAINT atractivo_turistico_id_categoria_fkey FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria),
    CONSTRAINT atractivo_turistico_id_parroquia_fkey FOREIGN KEY (id_parroquia) REFERENCES parroquia(id_parroquia)
);
COMMENT ON TABLE atractivo_turistico IS 'Lugares turísticos por parroquia y categoría, con costo de entrada y estado';

CREATE TABLE horario_atractivo (
    id_horario integer GENERATED ALWAYS AS IDENTITY,
    id_atractivo integer NOT NULL,
    dia_semana_horario varchar(10) NOT NULL,
    hora_apertura_horario time NOT NULL,
    hora_cierre_horario time NOT NULL,
    CONSTRAINT horario_atractivo_check CHECK (hora_cierre_horario > hora_apertura_horario),
    CONSTRAINT horario_atractivo_dia_semana_horario_check CHECK (dia_semana_horario IN ('LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO', 'FERIADO')),
    CONSTRAINT horario_atractivo_pkey PRIMARY KEY (id_horario),
    CONSTRAINT horario_atractivo_id_atractivo_dia_semana_horario_key UNIQUE (id_atractivo, dia_semana_horario),
    CONSTRAINT horario_atractivo_id_atractivo_fkey FOREIGN KEY (id_atractivo) REFERENCES atractivo_turistico(id_atractivo) ON DELETE CASCADE
);
COMMENT ON TABLE horario_atractivo IS 'Horario de apertura y cierre de cada atractivo por día de la semana';

CREATE TABLE multimedia (
    id_multimedia integer GENERATED ALWAYS AS IDENTITY,
    id_atractivo integer NOT NULL,
    tipo_multimedia varchar(10) NOT NULL,
    url_multimedia varchar(255) NOT NULL,
    descripcion_multimedia varchar(200),
    fecha_subida_multimedia timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT multimedia_tipo_multimedia_check CHECK (tipo_multimedia IN ('IMAGEN', 'VIDEO')),
    CONSTRAINT multimedia_pkey PRIMARY KEY (id_multimedia),
    CONSTRAINT multimedia_id_atractivo_fkey FOREIGN KEY (id_atractivo) REFERENCES atractivo_turistico(id_atractivo) ON DELETE CASCADE
);
COMMENT ON TABLE multimedia IS 'Fotos, videos y audios de los atractivos';

CREATE TABLE establecimiento (
    id_establecimiento integer GENERATED ALWAYS AS IDENTITY,
    id_parroquia integer NOT NULL,
    id_tipo_estab integer NOT NULL,
    nombre_establecimiento varchar(120) NOT NULL,
    ruc_establecimiento character(13) NOT NULL,
    direccion_establecimiento varchar(150),
    telefono_establecimiento varchar(15),
    correo_establecimiento varchar(100),
    sitio_web_establecimiento varchar(150),
    latitud_establecimiento numeric(9,6),
    longitud_establecimiento numeric(9,6),
    rango_precio_establecimiento varchar(10) NOT NULL,
    CONSTRAINT establecimiento_correo_establecimiento_check CHECK (correo_establecimiento LIKE '%_@_%._%'),
    CONSTRAINT establecimiento_latitud_establecimiento_check CHECK ((latitud_establecimiento >= -90) AND (latitud_establecimiento <= 90)),
    CONSTRAINT establecimiento_longitud_establecimiento_check CHECK ((longitud_establecimiento >= -180) AND (longitud_establecimiento <= 180)),
    CONSTRAINT establecimiento_rango_precio_establecimiento_check CHECK (rango_precio_establecimiento IN ('ECONOMICO', 'MEDIO', 'ALTO')),
    CONSTRAINT establecimiento_ruc_establecimiento_check CHECK (ruc_establecimiento ~ '^[0-9]{13}$'),
    CONSTRAINT establecimiento_pkey PRIMARY KEY (id_establecimiento),
    CONSTRAINT establecimiento_ruc_establecimiento_key UNIQUE (ruc_establecimiento),
    CONSTRAINT establecimiento_id_parroquia_fkey FOREIGN KEY (id_parroquia) REFERENCES parroquia(id_parroquia),
    CONSTRAINT establecimiento_id_tipo_estab_fkey FOREIGN KEY (id_tipo_estab) REFERENCES tipo_establecimiento(id_tipo_estab)
);
COMMENT ON TABLE establecimiento IS 'Negocios turísticos: alojamiento, alimentación, transporte...';

CREATE TABLE ruta_turistica (
    id_ruta integer GENERATED ALWAYS AS IDENTITY,
    nombre_ruta varchar(120) NOT NULL,
    descripcion_ruta text,
    duracion_horas_ruta numeric(4,1) NOT NULL,
    distancia_km_ruta numeric(6,2),
    dificultad_ruta varchar(10) NOT NULL,
    precio_base_ruta numeric(8,2) NOT NULL,
    cupos_disponibles integer DEFAULT 20 NOT NULL,
    CONSTRAINT ruta_turistica_cupos_check CHECK (cupos_disponibles >= 0),
    CONSTRAINT ruta_turistica_dificultad_ruta_check CHECK (dificultad_ruta IN ('BAJA', 'MEDIA', 'ALTA')),
    CONSTRAINT ruta_turistica_distancia_km_ruta_check CHECK (distancia_km_ruta >= 0),
    CONSTRAINT ruta_turistica_duracion_horas_ruta_check CHECK (duracion_horas_ruta > 0),
    CONSTRAINT ruta_turistica_precio_base_ruta_check CHECK (precio_base_ruta >= 0),
    CONSTRAINT ruta_turistica_pkey PRIMARY KEY (id_ruta),
    CONSTRAINT ruta_turistica_nombre_ruta_key UNIQUE (nombre_ruta)
);
COMMENT ON TABLE ruta_turistica IS 'Rutas que se venden como tour, con precio base por persona y cupos disponibles';

CREATE TABLE ruta_atractivo (
    id_ruta integer NOT NULL,
    id_atractivo integer NOT NULL,
    orden_ruta_atractivo smallint NOT NULL,
    minutos_ruta_atractivo smallint NOT NULL,
    CONSTRAINT ruta_atractivo_minutos_ruta_atractivo_check CHECK (minutos_ruta_atractivo > 0),
    CONSTRAINT ruta_atractivo_orden_ruta_atractivo_check CHECK (orden_ruta_atractivo > 0),
    CONSTRAINT ruta_atractivo_pkey PRIMARY KEY (id_ruta, id_atractivo),
    CONSTRAINT ruta_atractivo_id_ruta_orden_ruta_atractivo_key UNIQUE (id_ruta, orden_ruta_atractivo),
    CONSTRAINT ruta_atractivo_id_atractivo_fkey FOREIGN KEY (id_atractivo) REFERENCES atractivo_turistico(id_atractivo),
    CONSTRAINT ruta_atractivo_id_ruta_fkey FOREIGN KEY (id_ruta) REFERENCES ruta_turistica(id_ruta) ON DELETE CASCADE
);
COMMENT ON TABLE ruta_atractivo IS 'Atractivos que recorre cada ruta, en orden y con minutos de visita';

CREATE TABLE guia_turistico (
    id_guia integer GENERATED ALWAYS AS IDENTITY,
    id_usuario integer NOT NULL,
    licencia_guia varchar(20) NOT NULL,
    especialidad_guia varchar(80),
    tarifa_hora_guia numeric(6,2) NOT NULL,
    CONSTRAINT guia_turistico_tarifa_hora_guia_check CHECK (tarifa_hora_guia >= 0),
    CONSTRAINT guia_turistico_pkey PRIMARY KEY (id_guia),
    CONSTRAINT guia_turistico_id_usuario_key UNIQUE (id_usuario),
    CONSTRAINT guia_turistico_licencia_guia_key UNIQUE (licencia_guia),
    CONSTRAINT guia_turistico_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);
COMMENT ON TABLE guia_turistico IS 'Guías certificados: licencia, especialidad y tarifa por hora';

CREATE TABLE guia_idioma (
    id_guia integer NOT NULL,
    id_idioma integer NOT NULL,
    nivel_guia_idioma varchar(10) NOT NULL,
    CONSTRAINT guia_idioma_nivel_guia_idioma_check CHECK (nivel_guia_idioma IN ('BASICO', 'INTERMEDIO', 'AVANZADO', 'NATIVO')),
    CONSTRAINT guia_idioma_pkey PRIMARY KEY (id_guia, id_idioma),
    CONSTRAINT guia_idioma_id_guia_fkey FOREIGN KEY (id_guia) REFERENCES guia_turistico(id_guia) ON DELETE CASCADE,
    CONSTRAINT guia_idioma_id_idioma_fkey FOREIGN KEY (id_idioma) REFERENCES idioma(id_idioma)
);
COMMENT ON TABLE guia_idioma IS 'Idiomas que habla cada guía y su nivel';

CREATE TABLE reserva_tour (
    id_reserva integer GENERATED ALWAYS AS IDENTITY,
    id_usuario integer NOT NULL,
    id_ruta integer NOT NULL,
    id_guia integer,
    fecha_tour_reserva date NOT NULL,
    hora_inicio_reserva time NOT NULL,
    num_personas_reserva smallint NOT NULL,
    precio_persona_reserva numeric(8,2) NOT NULL,
    estado_reserva varchar(12) DEFAULT 'PENDIENTE' NOT NULL,
    fecha_registro_reserva timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT reserva_tour_estado_reserva_check CHECK (estado_reserva IN ('PENDIENTE', 'CONFIRMADA', 'CANCELADA', 'COMPLETADA')),
    CONSTRAINT reserva_tour_num_personas_reserva_check CHECK ((num_personas_reserva >= 1) AND (num_personas_reserva <= 50)),
    CONSTRAINT reserva_tour_precio_persona_reserva_check CHECK (precio_persona_reserva >= 0),
    CONSTRAINT reserva_tour_pkey PRIMARY KEY (id_reserva),
    CONSTRAINT reserva_tour_id_guia_fkey FOREIGN KEY (id_guia) REFERENCES guia_turistico(id_guia),
    CONSTRAINT reserva_tour_id_ruta_fkey FOREIGN KEY (id_ruta) REFERENCES ruta_turistica(id_ruta),
    CONSTRAINT reserva_tour_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);
COMMENT ON TABLE reserva_tour IS 'Reservas de tours: usuario, ruta, guía, fecha, personas, precio por persona y estado';

CREATE TABLE resena (
    id_resena integer GENERATED ALWAYS AS IDENTITY,
    id_usuario integer NOT NULL,
    id_atractivo integer,
    id_establecimiento integer,
    calificacion_resena smallint NOT NULL,
    comentario_resena text,
    fecha_resena timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT resena_calificacion_resena_check CHECK ((calificacion_resena >= 1) AND (calificacion_resena <= 5)),
    CONSTRAINT resena_un_solo_destino CHECK (num_nonnulls(id_atractivo, id_establecimiento) = 1),
    CONSTRAINT resena_pkey PRIMARY KEY (id_resena),
    CONSTRAINT resena_id_atractivo_fkey FOREIGN KEY (id_atractivo) REFERENCES atractivo_turistico(id_atractivo),
    CONSTRAINT resena_id_establecimiento_fkey FOREIGN KEY (id_establecimiento) REFERENCES establecimiento(id_establecimiento),
    CONSTRAINT resena_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);
COMMENT ON TABLE resena IS 'Calificación 1-5 de un atractivo o de un establecimiento (uno de los dos)';

CREATE TABLE favorito (
    id_usuario integer NOT NULL,
    id_atractivo integer NOT NULL,
    fecha_favorito timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT favorito_pkey PRIMARY KEY (id_usuario, id_atractivo),
    CONSTRAINT favorito_id_atractivo_fkey FOREIGN KEY (id_atractivo) REFERENCES atractivo_turistico(id_atractivo) ON DELETE CASCADE,
    CONSTRAINT favorito_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);
COMMENT ON TABLE favorito IS 'Atractivos que cada usuario guarda como favoritos';

CREATE TABLE evento (
    id_evento integer GENERATED ALWAYS AS IDENTITY,
    id_canton integer NOT NULL,
    nombre_evento varchar(120) NOT NULL,
    descripcion_evento text,
    tipo_evento varchar(15) NOT NULL,
    fecha_inicio_evento date NOT NULL,
    fecha_fin_evento date,
    lugar_evento varchar(150),
    costo_evento numeric(6,2) DEFAULT 0 NOT NULL,
    CONSTRAINT evento_check CHECK ((fecha_fin_evento IS NULL) OR (fecha_fin_evento >= fecha_inicio_evento)),
    CONSTRAINT evento_costo_evento_check CHECK (costo_evento >= 0),
    CONSTRAINT evento_tipo_evento_check CHECK (tipo_evento IN ('CULTURAL', 'GASTRONOMICO', 'RELIGIOSO', 'MUSICAL', 'DEPORTIVO', 'FERIA')),
    CONSTRAINT evento_pkey PRIMARY KEY (id_evento),
    CONSTRAINT evento_id_canton_fkey FOREIGN KEY (id_canton) REFERENCES canton(id_canton)
);
COMMENT ON TABLE evento IS 'Eventos y fiestas que se realizan en un cantón';

-- Un guía no puede tener dos tours activos a la misma fecha y hora
CREATE UNIQUE INDEX reserva_tour_guia_activa_uq
    ON reserva_tour (id_guia, fecha_tour_reserva, hora_inicio_reserva)
    WHERE id_guia IS NOT NULL AND estado_reserva IN ('PENDIENTE', 'CONFIRMADA');

COMMIT;
