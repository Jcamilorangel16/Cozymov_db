-- COZYMOV_DB | Entrega 3
-- 005 - Vista de análisis y roles de privilegios mínimos.
-- Ejecutar como propietario de la base o administrador autorizado.

BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'cozymov_app') THEN
        EXECUTE 'CREATE ROLE cozymov_app NOLOGIN';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'cozymov_analista') THEN
        EXECUTE 'CREATE ROLE cozymov_analista NOLOGIN';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'cozymov_admin') THEN
        EXECUTE 'CREATE ROLE cozymov_admin NOLOGIN';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'cozymov_view_owner') THEN
        EXECUTE 'CREATE ROLE cozymov_view_owner NOLOGIN';
    END IF;
END;
$$;

ALTER ROLE cozymov_app NOSUPERUSER NOCREATEDB NOCREATEROLE INHERIT NOREPLICATION NOBYPASSRLS NOLOGIN;
ALTER ROLE cozymov_analista NOSUPERUSER NOCREATEDB NOCREATEROLE INHERIT NOREPLICATION NOBYPASSRLS NOLOGIN;
ALTER ROLE cozymov_admin NOSUPERUSER NOCREATEDB NOCREATEROLE INHERIT NOREPLICATION NOBYPASSRLS NOLOGIN;
ALTER ROLE cozymov_view_owner NOSUPERUSER NOCREATEDB NOCREATEROLE INHERIT NOREPLICATION NOBYPASSRLS NOLOGIN;

-- Vista agregada por mes y estado: no expone IDs individuales de viajes,
-- origen/destino precisos, nombres, cédulas, correos, teléfonos, mensajes ni contraseñas.
-- Las reservas se agregan por viaje antes de unirlas para evitar inflar el conteo de viajes.
CREATE OR REPLACE VIEW vw_analisis_viajes
WITH (security_barrier = true)
AS
WITH reservas_por_viaje AS (
    SELECT
        rv.id_viaje,
        COUNT(*) FILTER (WHERE rv.estado = 'activa')::bigint AS reservas_activas
    FROM public.reserva_viaje AS rv
    GROUP BY rv.id_viaje
)
SELECT
    date_trunc('month', v.fecha_hora_salida)::date AS mes_salida,
    v.estado,
    COUNT(*)::bigint AS cantidad_viajes,
    ROUND(AVG(v.costo), 2) AS costo_promedio,
    SUM(v.cupos_disponibles)::bigint AS cupos_disponibles_total,
    COALESCE(SUM(rpv.reservas_activas), 0)::bigint AS reservas_activas
FROM public.viaje AS v
LEFT JOIN reservas_por_viaje AS rpv
       ON rpv.id_viaje = v.id_viaje
GROUP BY date_trunc('month', v.fecha_hora_salida)::date, v.estado;

-- Vista de moderación de reportes: expone contexto funcional sin cédulas,
-- correos, teléfonos, contraseñas ni mensajes privados.
CREATE OR REPLACE VIEW vw_reportes_moderacion
WITH (security_barrier = true)
AS
SELECT
    rp.id_reporte,
    rp.id_viaje,
    rp.id_reportador,
    concat_ws(' ', reportador."PrimerNombre", NULLIF(reportador."SegundoNombre", ''),
              reportador."PrimerApellido", reportador."SegundoApellido") AS nombre_reportador,
    rp.id_reportado,
    concat_ws(' ', reportado."PrimerNombre", NULLIF(reportado."SegundoNombre", ''),
              reportado."PrimerApellido", reportado."SegundoApellido") AS nombre_reportado,
    rp.rol_reportado,
    rp.motivo,
    rp.descripcion,
    rp.estado,
    rp.origen,
    rp.destino,
    rp.fecha_viaje,
    rp.fecha_creacion,
    rp.fecha_actualizacion,
    rp.id_revisor,
    concat_ws(' ', revisor."PrimerNombre", revisor."PrimerApellido") AS nombre_revisor,
    rp.nota_revision
FROM public.reporte AS rp
JOIN public."Usuarios" AS reportador
  ON reportador."IdPersonas" = rp.id_reportador
JOIN public."Usuarios" AS reportado
  ON reportado."IdPersonas" = rp.id_reportado
LEFT JOIN public."Usuarios" AS revisor
  ON revisor."IdPersonas" = rp.id_revisor;

-- Vista de verificación de vehículos: muestra identidad básica del propietario
-- y documentos del vehículo, pero no cédula, correo, teléfono ni hash de contraseña.
CREATE OR REPLACE VIEW vw_vehiculos_verificacion
WITH (security_barrier = true)
AS
SELECT
    vh.id_vehiculo,
    vh.id_usuario,
    concat_ws(' ', u."PrimerNombre", NULLIF(u."SegundoNombre", ''), u."PrimerApellido") AS propietario,
    vh.tipo,
    vh.marca,
    vh.modelo,
    vh.capacidad,
    vh.estado_verificacion,
    vh.nota_verificacion,
    vh.id_verificador,
    vh.fecha_verificacion,
    COALESCE(a.placa, m.placa) AS placa,
    COALESCE(a.foto_placa, m.foto_placa) AS foto_placa,
    COALESCE(a.foto_licencia, m.foto_licencia) AS foto_licencia,
    COALESCE(a.doc_tecnomecanica, m.doc_tecnomecanica) AS doc_tecnomecanica,
    COALESCE(a.doc_soat, m.doc_soat) AS doc_soat,
    b.numero_serie,
    b.velocidad_maxima,
    b.capacidad_peso,
    b.capacidad_vehicular,
    b.casco,
    b.chaleco,
    b.luces
FROM public.vehiculo AS vh
JOIN public."Usuarios" AS u
  ON u."IdPersonas" = vh.id_usuario
LEFT JOIN public.automovil AS a
  ON a.id_vehiculo = vh.id_vehiculo
LEFT JOIN public.moto AS m
  ON m.id_vehiculo = vh.id_vehiculo
LEFT JOIN public.bicicleta_electrica AS b
  ON b.id_vehiculo = vh.id_vehiculo;

GRANT USAGE ON SCHEMA public TO cozymov_app, cozymov_analista, cozymov_admin, cozymov_view_owner;

-- Rol de aplicación: lectura de las entidades requeridas por el backend.
GRANT SELECT ON
    public."Usuarios",
    public.identidad_externa,
    public.ruta,
    public.telefono_usuario,
    public.preferencia,
    public.vehiculo,
    public.automovil,
    public.moto,
    public.bicicleta_electrica,
    public.viaje,
    public.solicitud,
    public.reserva_viaje,
    public.calificacion,
    public."Mensajes",
    public.notificacion,
    public.reporte,
    public.reporte_evidencia
TO cozymov_app;

-- Inserciones necesarias para los flujos habituales de la aplicación.
GRANT INSERT ON
    public.identidad_externa,
    public.telefono_usuario,
    public.preferencia,
    public.automovil,
    public.moto,
    public.bicicleta_electrica,
    public.viaje,
    public.solicitud,
    public.calificacion,
    public."Mensajes",
    public.notificacion,
    public.reporte_evidencia
TO cozymov_app;

-- Inserción de vehículos: el estado de verificación y los campos del revisor
-- quedan con sus valores controlados por la base de datos/flujo de revisión.
GRANT INSERT (marca, tipo, modelo, capacidad, foto_frontal, foto_lateral, id_usuario, fecha_registro)
    ON public.vehiculo TO cozymov_app;

-- Inserción de reportes: se fuerza el estado por defecto y no se permite que
-- el usuario que reporta asigne revisor o nota de revisión al crear el reporte.
GRANT INSERT (id_viaje, id_reportador, id_reportado, rol_reportado, motivo,
              descripcion, origen, destino, fecha_viaje, fecha_creacion, fecha_actualizacion)
    ON public.reporte TO cozymov_app;

-- Inserción de usuarios sin permiso para asignarse el indicador de administrador.
GRANT INSERT (
    "Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido",
    "Edad", "Correo", "Contrasena", rol, ocupacion, foto_perfil, descripcion, fechaderegistro
) ON public."Usuarios" TO cozymov_app;

-- Actualizaciones por columnas: el rol de aplicación no puede cambiar los campos
-- administrativos de Usuarios ni modificar directamente los cupos de un viaje.
GRANT UPDATE (
    "Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido",
    "Edad", "Correo", "Contrasena", ocupacion, foto_perfil, descripcion
) ON public."Usuarios" TO cozymov_app;

GRANT UPDATE (telefono) ON public.telefono_usuario TO cozymov_app;
GRANT UPDATE (prioridad_costo, prioridad_tiempo, preferir_compartir) ON public.preferencia TO cozymov_app;
-- El tipo queda inmutable desde el rol de aplicación porque determina la tabla
-- especializada TPT. Para cambiarlo se necesitaría un procedimiento de negocio
-- que migre el subtipo completo dentro de una transacción.
GRANT UPDATE (marca, modelo, capacidad, foto_frontal, foto_lateral) ON public.vehiculo TO cozymov_app;
GRANT UPDATE (numero_puertas, placa, foto_placa, foto_licencia, doc_tecnomecanica, doc_soat) ON public.automovil TO cozymov_app;
GRANT UPDATE (modalidad, placa, foto_placa, foto_licencia, doc_tecnomecanica, doc_soat) ON public.moto TO cozymov_app;
GRANT UPDATE (numero_serie, velocidad_maxima, capacidad_peso, capacidad_vehicular, casco, chaleco, luces) ON public.bicicleta_electrica TO cozymov_app;
GRANT UPDATE (origen, destino, punto_encuentro, informacion_adicional, fecha_hora_salida, costo, estado)
    ON public.viaje TO cozymov_app;
GRANT UPDATE (fecha_hora, hora_limite, presupuesto, compartir, estado, id_viaje)
    ON public.solicitud TO cozymov_app;
GRANT UPDATE ("Contenido", "Leido") ON public."Mensajes" TO cozymov_app;
GRANT UPDATE (leida) ON public.notificacion TO cozymov_app;
-- La revisión de reportes se reserva al rol separado cozymov_admin.

-- No se concede INSERT/UPDATE/DELETE directo sobre reserva_viaje. Las operaciones
-- deben pasar por los procedimientos que validan y coordinan los cupos.
REVOKE INSERT, UPDATE, DELETE ON public.reserva_viaje FROM cozymov_app;

-- La aplicación puede cancelar o crear reservas mediante estos procedimientos.
REVOKE ALL ON PROCEDURE public.sp_reservar_viaje(integer, bigint) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_cancelar_reserva(bigint, integer) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_completar_reserva(bigint, integer) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE public.sp_reservar_viaje(integer, bigint) TO cozymov_app;
GRANT EXECUTE ON PROCEDURE public.sp_cancelar_reserva(bigint, integer) TO cozymov_app;
GRANT EXECUTE ON PROCEDURE public.sp_completar_reserva(bigint, integer) TO cozymov_app;

REVOKE ALL ON FUNCTION public.fn_cupos_disponibles(bigint) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_reputacion_usuario(integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_trg_reserva_validar_y_actualizar_cupos() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_trg_auditar_reserva() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_trg_validar_participantes_calificacion() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_trg_validar_especializacion_vehiculo() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.fn_cupos_disponibles(bigint) TO cozymov_app;
GRANT EXECUTE ON FUNCTION public.fn_reputacion_usuario(integer) TO cozymov_app;

-- Secuencias para los INSERT autorizados del rol de aplicación.
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO cozymov_app;
-- Las secuencias de reservas y auditoría son internas a los procedimientos/triggers.
REVOKE ALL ON SEQUENCE
    public.reserva_viaje_id_reserva_seq,
    public.auditoria_reserva_id_auditoria_seq
FROM cozymov_app;

-- Propietario técnico de vistas: NOLOGIN y SELECT solo sobre columnas utilizadas.
-- Así las vistas no se ejecutan con el contexto de un superusuario.
GRANT SELECT (id_viaje, estado) ON public.reserva_viaje TO cozymov_view_owner;
GRANT SELECT (id_viaje, fecha_hora_salida, estado, costo, cupos_disponibles)
ON public.viaje TO cozymov_view_owner;
GRANT SELECT (
    "IdPersonas", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido"
) ON public."Usuarios" TO cozymov_view_owner;
GRANT SELECT (
    id_reporte, id_viaje, id_reportador, id_reportado, rol_reportado, motivo,
    descripcion, estado, origen, destino, fecha_viaje, fecha_creacion,
    fecha_actualizacion, id_revisor, nota_revision
) ON public.reporte TO cozymov_view_owner;
GRANT SELECT (
    id_vehiculo, id_usuario, tipo, marca, modelo, capacidad, estado_verificacion,
    nota_verificacion, id_verificador, fecha_verificacion
) ON public.vehiculo TO cozymov_view_owner;
GRANT SELECT (id_vehiculo, placa, foto_placa, foto_licencia, doc_tecnomecanica, doc_soat)
ON public.automovil TO cozymov_view_owner;
GRANT SELECT (id_vehiculo, placa, foto_placa, foto_licencia, doc_tecnomecanica, doc_soat)
ON public.moto TO cozymov_view_owner;
GRANT SELECT (
    id_vehiculo, numero_serie, velocidad_maxima, capacidad_peso,
    capacidad_vehicular, casco, chaleco, luces
) ON public.bicicleta_electrica TO cozymov_view_owner;

-- Transferir vistas al rol técnico después de concederle únicamente las columnas leídas.
GRANT cozymov_view_owner TO CURRENT_USER;
GRANT CREATE ON SCHEMA public TO cozymov_view_owner;
ALTER VIEW public.vw_analisis_viajes OWNER TO cozymov_view_owner;
ALTER VIEW public.vw_reportes_moderacion OWNER TO cozymov_view_owner;
ALTER VIEW public.vw_vehiculos_verificacion OWNER TO cozymov_view_owner;
REVOKE CREATE ON SCHEMA public FROM cozymov_view_owner;
REVOKE cozymov_view_owner FROM CURRENT_USER;

-- Rol de análisis: acceso exclusivamente a la vista agregada.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM cozymov_analista;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public FROM cozymov_analista;
GRANT SELECT ON public.vw_analisis_viajes TO cozymov_analista;

-- Rol de administración/moderación separado. No tiene acceso general a Usuarios;
-- recibe vistas operativas sin credenciales/datos de contacto y UPDATE por columnas.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM cozymov_admin;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public FROM cozymov_admin;
GRANT SELECT ON public.vw_reportes_moderacion, public.vw_vehiculos_verificacion
TO cozymov_admin;
GRANT SELECT (id_reporte, estado) ON public.reporte TO cozymov_admin;
GRANT UPDATE (estado, nota_revision, id_revisor, fecha_actualizacion)
ON public.reporte TO cozymov_admin;
GRANT SELECT (id_vehiculo, estado_verificacion) ON public.vehiculo TO cozymov_admin;
GRANT UPDATE (estado_verificacion, nota_verificacion, id_verificador, fecha_verificacion)
ON public.vehiculo TO cozymov_admin;

COMMIT;
