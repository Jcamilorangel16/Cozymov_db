-- COZYMOV_DB | Entrega 3
-- PRUEBA DE ROLES. Ejecutar como superusuario/propietario o miembro autorizado de los roles.

-- 1. Perfil de análisis: debe consultar únicamente la vista agregada.
SET ROLE cozymov_analista;
SELECT * FROM public.vw_analisis_viajes ORDER BY mes_salida, estado;

-- ERROR ESPERADO: acceso denegado a información personal.
SELECT * FROM public."Usuarios";

RESET ROLE;

-- 2. Perfil de aplicación: lectura permitida y procedimiento privilegiado ejecutable.
SET ROLE cozymov_app;
SELECT id_viaje, estado, cupos_disponibles FROM public.viaje ORDER BY id_viaje;
SELECT public.fn_cupos_disponibles(1);
CALL public.sp_reservar_viaje(4, 1);

-- Cancelar la reserva demostrativa para devolver el cupo y dejar la semilla limpia.
DO $$
DECLARE
    v_id_reserva bigint;
BEGIN
    SELECT rv.id_reserva INTO v_id_reserva
    FROM public.reserva_viaje AS rv
    WHERE rv.id_viaje = 1 AND rv.id_pasajero = 4 AND rv.estado = 'activa';
    IF v_id_reserva IS NOT NULL THEN
        CALL public.sp_cancelar_reserva(v_id_reserva, 4);
    END IF;
END;
$$;

-- Verificar que el rol de aplicación también puede completar una reserva mediante CALL.
-- Todo se revierte para no alterar la semilla.
BEGIN;
CALL public.sp_reservar_viaje(4, 1);
CALL public.sp_completar_reserva(
    (SELECT rv.id_reserva FROM public.reserva_viaje AS rv
     WHERE rv.id_viaje = 1 AND rv.id_pasajero = 4 AND rv.estado = 'activa'),
    1
);
SELECT id_reserva, estado FROM public.reserva_viaje
WHERE id_viaje = 1 AND id_pasajero = 4;
ROLLBACK;

-- ERROR ESPERADO: el rol de aplicación no puede insertar reservas directamente.
INSERT INTO public.reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 4, now()::timestamp without time zone, 'activa');

-- ERROR ESPERADO: el rol de aplicación no puede editar manualmente los cupos.
UPDATE public.viaje SET cupos_disponibles = cupos_disponibles + 1 WHERE id_viaje = 1;

-- ERROR ESPERADO: el rol de aplicación no puede aprobar ni resolver reportes.
UPDATE public.reporte SET estado = 'resuelto' WHERE id_reporte = 1;

-- ERROR ESPERADO: la aplicación no puede asignar privilegios de administrador.
UPDATE public."Usuarios" SET es_administrador = TRUE WHERE "IdPersonas" = 2;

-- ERROR ESPERADO: el tipo determina la tabla especializada y no puede cambiarse
-- con una actualización simple desde la aplicación.
UPDATE public.vehiculo SET tipo = 'moto' WHERE id_vehiculo = 1;
RESET ROLE;

-- 3. Verificar que el rol técnico de las rutinas no permita inicio de sesión.
SELECT rolname, rolcanlogin
FROM pg_catalog.pg_roles
WHERE rolname IN ('cozymov_owner', 'cozymov_app', 'cozymov_analista', 'cozymov_admin', 'cozymov_view_owner');

-- 4. El rol de análisis no debe obtener acceso a secuencias ni tablas base.
SET ROLE cozymov_analista;
SELECT nextval('public.auditoria_reserva_id_auditoria_seq'); -- ERROR ESPERADO
RESET ROLE;


-- 5. Perfil de administración: puede revisar reportes y vehículos mediante vistas
-- limitadas y actualizar exclusivamente las columnas de moderación/verificación.
BEGIN;
SET LOCAL ROLE cozymov_admin;
SELECT id_reporte, nombre_reportador, nombre_reportado, motivo, estado
FROM public.vw_reportes_moderacion
ORDER BY fecha_creacion DESC;
SELECT id_vehiculo, propietario, tipo, modelo, estado_verificacion
FROM public.vw_vehiculos_verificacion
ORDER BY id_vehiculo;
UPDATE public.reporte
   SET estado = 'en_revision', id_revisor = 1,
       nota_revision = 'Prueba temporal de privilegios', fecha_actualizacion = now()
 WHERE id_reporte = 1;
UPDATE public.vehiculo
   SET estado_verificacion = 'aprobado', id_verificador = 1,
       nota_verificacion = 'Prueba temporal de privilegios', fecha_verificacion = now()
 WHERE id_vehiculo = 4;
ROLLBACK;

-- ERROR ESPERADO: el rol de administración no recibe acceso directo a Usuarios.
SET ROLE cozymov_admin;
SELECT * FROM public."Usuarios";

-- ERROR ESPERADO: el moderador tampoco puede alterar el contenido del reporte;
-- solo puede modificar las columnas de revisión autorizadas.
UPDATE public.reporte SET descripcion = 'Cambio no autorizado' WHERE id_reporte = 1;

-- ERROR ESPERADO: el moderador no puede alterar atributos operativos del vehículo.
UPDATE public.vehiculo SET marca = 'Marca no autorizada' WHERE id_vehiculo = 1;
RESET ROLE;

-- 6. ERROR ESPERADO: el rol de aplicación no puede crear objetos en public.
SET ROLE cozymov_app;
CREATE TABLE public.prueba_no_autorizada_cozymov (id integer);
RESET ROLE;
