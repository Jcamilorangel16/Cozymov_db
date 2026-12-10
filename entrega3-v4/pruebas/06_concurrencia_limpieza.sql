-- Ejecutar después de cerrar/confirmar ambas sesiones de la prueba.
DO $$
DECLARE
    v_id_viaje bigint;
    v_id_reserva bigint;
BEGIN
    SELECT id_viaje INTO v_id_viaje
    FROM viaje
    WHERE informacion_adicional = 'PRUEBA_CONCURRENCIA_ENTREGA3';

    IF v_id_viaje IS NOT NULL THEN
        SELECT id_reserva INTO v_id_reserva
        FROM reserva_viaje
        WHERE id_viaje = v_id_viaje AND id_pasajero = 3 AND estado = 'activa';

        IF v_id_reserva IS NOT NULL THEN
            CALL sp_cancelar_reserva(v_id_reserva, 3);
        END IF;

        DELETE FROM viaje WHERE id_viaje = v_id_viaje;
    END IF;
END;
$$;
