-- SESIÓN A: ejecutar BEGIN y CALL; NO ejecutar COMMIT todavía.
BEGIN ISOLATION LEVEL READ COMMITTED;
CALL public.sp_reservar_viaje(
    3,
    (SELECT id_viaje FROM public.viaje
      WHERE informacion_adicional = 'PRUEBA_CONCURRENCIA_ENTREGA3')
);

-- Deje esta sesión abierta. La fila del viaje permanece bloqueada por la transacción.
-- Después de que la sesión B quede esperando, ejecute COMMIT en esta sesión.
