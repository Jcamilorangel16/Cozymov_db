-- COZYMOV_DB | Entrega 3
-- Verifica ON DELETE SET NULL en notificacion.id_viaje e id_actor.
-- Ejecutar como propietario/superusuario en una base de prueba.
-- Todo el escenario se revierte al terminar.

BEGIN;
DO $$
DECLARE
    v_actor integer;
    v_viaje bigint;
    v_notificacion bigint;
    v_id_viaje_despues bigint;
    v_id_actor_despues integer;
BEGIN
    INSERT INTO public."Usuarios"
        ("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido",
         "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro)
    VALUES
        ('DEMO-SETNULL-0001', 'Prueba', '', 'SetNull', 'Temporal', 30,
         'setnull.actor@cozymov.test', 'AA==', 'usuario', 'Prueba', now())
    RETURNING "IdPersonas" INTO v_actor;

    INSERT INTO public.viaje
        ("IdUsuario", id_ruta, origen, destino, fecha_hora_salida, costo, cupos_disponibles, estado)
    VALUES
        (v_actor, NULL, 'ORIGEN_SET_NULL', 'DESTINO_SET_NULL',
         timestamp '2027-02-02 08:00:00', 0, 1, 'activo')
    RETURNING id_viaje INTO v_viaje;

    INSERT INTO public.notificacion (id_usuario, tipo, id_viaje, id_actor, fecha)
    VALUES (1, 'viaje-cancelado', v_viaje, v_actor, now())
    RETURNING id_notificacion INTO v_notificacion;

    DELETE FROM public.viaje WHERE id_viaje = v_viaje;
    DELETE FROM public."Usuarios" WHERE "IdPersonas" = v_actor;

    SELECT n.id_viaje, n.id_actor
      INTO v_id_viaje_despues, v_id_actor_despues
      FROM public.notificacion AS n
     WHERE n.id_notificacion = v_notificacion;

    IF v_id_viaje_despues IS NOT NULL OR v_id_actor_despues IS NOT NULL THEN
        RAISE EXCEPTION 'Fallo ON DELETE SET NULL: id_viaje=%, id_actor=%',
            v_id_viaje_despues, v_id_actor_despues;
    END IF;

    RAISE NOTICE 'OK: al eliminar el viaje y el actor, las referencias quedaron en NULL.';
END;
$$;
ROLLBACK;
