-- SESIÓN B: ejecutar mientras la sesión A mantiene abierta su transacción.
-- Este CALL debe quedar esperando el bloqueo de la fila del viaje.
BEGIN ISOLATION LEVEL READ COMMITTED;
CALL public.sp_reservar_viaje(
    4,
    (SELECT id_viaje FROM public.viaje
      WHERE informacion_adicional = 'PRUEBA_CONCURRENCIA_ENTREGA3')
);

-- Después de que la sesión A haga COMMIT, este CALL debe fallar con el mensaje
-- de que ya no hay cupos. Ejecute ROLLBACK en la sesión B para cerrar la transacción.
